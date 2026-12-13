const crypto = require('crypto');
const { pool, withTransaction } = require('../config/database');
const AppError = require('../utils/AppError');

function parseCsv(input) {
  const text = String(input || '').replace(/^\uFEFF/, '');
  const rows = [];
  let row = [], cell = '', quoted = false;
  for (let i = 0; i < text.length; i += 1) {
    const ch = text[i];
    if (ch === '"' && quoted && text[i + 1] === '"') { cell += '"'; i += 1; }
    else if (ch === '"') quoted = !quoted;
    else if (ch === ',' && !quoted) { row.push(cell.trim()); cell = ''; }
    else if ((ch === '\n' || ch === '\r') && !quoted) {
      if (ch === '\r' && text[i + 1] === '\n') i += 1;
      row.push(cell.trim()); cell = '';
      if (row.some(Boolean)) rows.push(row);
      row = [];
    } else cell += ch;
  }
  row.push(cell.trim());
  if (row.some(Boolean)) rows.push(row);
  if (rows.length < 2) throw new AppError('CSV must contain a header and at least one stock row.', 422);
  const headers = rows.shift().map(x => x.toLowerCase().replace(/[\s-]+/g, '_'));
  const index = name => headers.indexOf(name);
  const required = ['medicine_name', 'batch_number', 'expiry_date', 'mrp', 'quantity'];
  const missing = required.filter(name => index(name) < 0);
  if (missing.length) throw new AppError('Missing CSV columns: ' + missing.join(', '), 422);
  const seen = new Set();
  return rows.map((cells, i) => {
    const get = name => cells[index(name)] || '';
    const medicineName = get('medicine_name').trim();
    const batchNumber = get('batch_number').trim();
    const expiryDate = get('expiry_date').trim();
    const mrpText = get('mrp').trim();
    const quantityText = get('quantity').trim();
    const key = medicineName.toUpperCase() + '|' + batchNumber.toUpperCase();
    if (!medicineName || !batchNumber) throw new AppError('Row ' + (i + 2) + ': medicine name and batch number are required.', 422);
    if (seen.has(key)) throw new AppError('Duplicate medicine/batch on CSV row ' + (i + 2) + '.', 422);
    seen.add(key);
    if (!/^\d{4}-\d{2}-\d{2}$/.test(expiryDate) || Number.isNaN(Date.parse(expiryDate))) {
      throw new AppError('Row ' + (i + 2) + ': expiry_date must use YYYY-MM-DD.', 422);
    }
    if (!/^\d+(\.\d{1,2})?$/.test(mrpText) || !/^-?\d+(\.\d{1,3})?$/.test(quantityText)) {
      throw new AppError('Row ' + (i + 2) + ': invalid MRP or quantity. Quantities may be negative and may have up to 3 decimals.', 422);
    }
    const mrp = Number(mrpText), quantity = Number(quantityText);
    if (!Number.isFinite(mrp) || mrp < 0 || !Number.isFinite(quantity)) throw new AppError('Row ' + (i + 2) + ': invalid numeric value.', 422);
    return { rowNumber: i + 2, medicineName, batchNumber, expiryDate, mrp, quantity };
  });
}

async function getBranch(userId) {
  const [[user]] = await pool.execute('SELECT branch_id FROM users WHERE id=:id', { id: userId });
  if (!user || !user.branch_id) throw new AppError('Your account is not assigned to a branch.', 403);
  return user.branch_id;
}

async function matchMedicine(db, branchId, name) {
  const [exact] = await db.execute(
    'SELECT id,name,purchase_rate,sale_rate,units_per_pack FROM pharmacy_medicines WHERE branch_id=:branch AND UPPER(TRIM(name))=UPPER(TRIM(:name))',
    { branch: branchId, name }
  );
  if (exact.length === 1) return { medicine: exact[0], matchType: 'EXACT' };
  if (exact.length > 1) return { medicine: null, ambiguous: true };
  const [prefix] = await db.execute(
    'SELECT id,name,purchase_rate,sale_rate,units_per_pack FROM pharmacy_medicines WHERE branch_id=:branch AND LEFT(UPPER(TRIM(name)),CHAR_LENGTH(TRIM(:name)))=UPPER(TRIM(:name)) ORDER BY name LIMIT 2',
    { branch: branchId, name }
  );
  if (prefix.length === 1) return { medicine: prefix[0], matchType: 'UNIQUE_PREFIX' };
  return { medicine: null, ambiguous: prefix.length > 1 };
}

async function preview(csv, userId) {
  const branchId = await getBranch(userId);
  const rows = parseCsv(csv);
  const result = [];
  for (const row of rows) {
    const match = await matchMedicine(pool, branchId, row.medicineName);
    if (!match.medicine) {
      result.push({ ...row, status: match.ambiguous ? 'AMBIGUOUS_MEDICINE' : 'MEDICINE_NOT_FOUND', medicineId: null });
      continue;
    }
    const medicine = match.medicine;
    const [[batch]] = await pool.execute(
      'SELECT id,quantity,reserved_quantity,expiry_date,mrp FROM pharmacy_batches WHERE medicine_id=:medicine AND UPPER(TRIM(batch_number))=UPPER(TRIM(:batch))',
      { medicine: medicine.id, batch: row.batchNumber }
    );
    result.push({
      ...row, medicineId: medicine.id, medicineNameMatched: medicine.name, matchType: match.matchType,
      unitsPerPack: Number(medicine.units_per_pack || 1),
      targetBaseQuantity: Number((row.quantity * Number(medicine.units_per_pack || 1)).toFixed(3)),
      status: batch ? (String(batch.expiry_date).slice(0, 10) === row.expiryDate ? 'UPDATE' : 'EXPIRY_MISMATCH') : 'CREATE',
      batchId: batch ? batch.id : null, oldQuantity: batch ? Number(batch.quantity) : 0,
      reservedQuantity: batch ? Number(batch.reserved_quantity || 0) : 0,
      oldExpiry: batch ? String(batch.expiry_date).slice(0, 10) : null
    });
  }
  const counts = result.reduce((acc, row) => { acc[row.status] = (acc[row.status] || 0) + 1; return acc; }, {});
  return { rows: result, counts, branchId };
}

async function commit(csv, sourceName, reportDate, userId) {
  const rows = parseCsv(csv);
  const branchId = await getBranch(userId);
  const canonical = rows.map(r => [r.medicineName.toUpperCase(), r.batchNumber.toUpperCase(), r.expiryDate, r.mrp.toFixed(2), r.quantity.toFixed(3)].join('|')).join('\n');
  const sourceHash = crypto.createHash('sha256').update(canonical).digest('hex');
  return withTransaction(async conn => {
    const [[existingImport]] = await conn.execute(
      'SELECT id FROM pharmacy_stock_imports WHERE branch_id=:branch AND source_hash=:hash FOR UPDATE',
      { branch: branchId, hash: sourceHash }
    );
    if (existingImport) return { duplicate: true, importId: existingImport.id, imported: 0 };
    const prepared = [];
    for (const row of rows) {
      const match = await matchMedicine(conn, branchId, row.medicineName);
      if (!match.medicine) throw new AppError('Cannot import row ' + row.rowNumber + ': medicine match is missing or ambiguous (' + row.medicineName + ').', 422);
      const medicine = match.medicine;
      const [[batch]] = await conn.execute(
        'SELECT id,quantity,reserved_quantity,expiry_date FROM pharmacy_batches WHERE medicine_id=:medicine AND UPPER(TRIM(batch_number))=UPPER(TRIM(:batch)) FOR UPDATE',
        { medicine: medicine.id, batch: row.batchNumber }
      );
      if (batch && String(batch.expiry_date).slice(0, 10) !== row.expiryDate) throw new AppError('Expiry mismatch for ' + row.medicineName + ' / ' + row.batchNumber + '. Resolve it before importing.', 422);
      if (batch && Number(batch.reserved_quantity || 0) > Math.max(0, Number((row.quantity * Number(medicine.units_per_pack || 1)).toFixed(3)))) {
        throw new AppError('Existing reservations exceed the imported stock for ' + row.medicineName + ' / ' + row.batchNumber + '. Clear or reconcile reservations first.', 409);
      }
      prepared.push({ row, medicine, batch });
    }
    const [job] = await conn.execute(
      'INSERT INTO pharmacy_stock_imports(branch_id,source_name,source_hash,report_date,row_count,created_by) VALUES(:branch,:source,:hash,:date,:count,:user)',
      { branch: branchId, source: String(sourceName || 'Stock CSV').slice(0, 180), hash: sourceHash, date: reportDate || null, count: rows.length, user: userId }
    );
    let createdCount = 0, updatedCount = 0;
    for (const item of prepared) {
      const { row, medicine, batch } = item;
      const unitsPerPack = Number(medicine.units_per_pack || 1);
      const targetBaseQuantity = Number((row.quantity * unitsPerPack).toFixed(3));
      let batchId, oldQuantity = 0;
      if (batch) {
        batchId = batch.id; oldQuantity = Number(batch.quantity);
        await conn.execute('UPDATE pharmacy_batches SET quantity=:quantity,mrp=:mrp WHERE id=:id', { quantity: targetBaseQuantity, mrp: row.mrp, id: batchId });
        updatedCount += 1;
      } else {
        const [created] = await conn.execute(
          'INSERT INTO pharmacy_batches(medicine_id,batch_number,expiry_date,purchase_rate,mrp,sale_rate,quantity) VALUES(:medicine,:batch,:expiry,:purchaseRate,:mrp,:saleRate,:quantity)',
          { medicine: medicine.id, batch: row.batchNumber, expiry: row.expiryDate, purchaseRate: Number(medicine.purchase_rate || 0), mrp: row.mrp, saleRate: Number(medicine.sale_rate || row.mrp), quantity: targetBaseQuantity }
        );
        batchId = created.insertId; createdCount += 1;
      }
      const delta = Number((targetBaseQuantity - oldQuantity).toFixed(3));
      const [[ledger]] = await conn.execute(
        'SELECT COALESCE(SUM(quantity),0) balance FROM pharmacy_stock_ledger WHERE branch_id=:branch AND medicine_id=:medicine',
        { branch: branchId, medicine: medicine.id }
      );
      await conn.execute(
        "INSERT INTO pharmacy_stock_ledger(branch_id,medicine_id,batch_id,movement_type,reference_type,reference_id,quantity,balance_after,unit_cost,reason,created_by) VALUES(:branch,:medicine,:batch,'OPENING','STOCK_IMPORT',:reference,:delta,:balance,0,:reason,:user)",
        { branch: branchId, medicine: medicine.id, batch: batchId, reference: job.insertId, delta, balance: Number(ledger.balance) + delta, reason: 'Opening balance imported from ' + String(sourceName || 'stock report').slice(0, 170), user: userId }
      );
      await conn.execute(
        'INSERT INTO pharmacy_stock_import_items(import_id,medicine_id,batch_id,medicine_name_snapshot,batch_number_snapshot,expiry_date_snapshot,old_quantity,imported_quantity,report_quantity,units_per_pack_snapshot,quantity_delta,mrp_snapshot) VALUES(:import,:medicine,:batch,:name,:batchNumber,:expiry,:old,:quantity,:reportQuantity,:unitsPerPack,:delta,:mrp)',
        { import: job.insertId, medicine: medicine.id, batch: batchId, name: row.medicineName, batchNumber: row.batchNumber, expiry: row.expiryDate, old: oldQuantity, quantity: targetBaseQuantity, reportQuantity: row.quantity, unitsPerPack, delta, mrp: row.mrp }
      );
    }
    await conn.execute('UPDATE pharmacy_stock_imports SET created_count=:created,updated_count=:updated WHERE id=:id', { created: createdCount, updated: updatedCount, id: job.insertId });
    return { duplicate: false, importId: job.insertId, imported: rows.length, created: createdCount, updated: updatedCount };
  });
}

module.exports = { parseCsv, preview, commit };