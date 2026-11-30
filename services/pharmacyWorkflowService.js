const { pool, withTransaction } = require('../config/database');
const sequence = require('./sequenceService');
const AppError = require('../utils/AppError');
const money = (v) => Number(Number(v || 0).toFixed(2));

async function branch(userId) {
  const [[row]] = await pool.execute('SELECT branch_id FROM users WHERE id = :id', { id: userId });
  if (!row || !row.branch_id) throw new AppError('Account has no branch', 403);
  return row.branch_id;
}
async function nextNumber(conn, key, prefix) {
  const date = new Date().toISOString().slice(0, 10);
  const n = await sequence.nextValue(conn, key + ':' + date);
  return prefix + date.replace(/-/g, '').slice(2) + sequence.pad(n, 5);
}
async function searchPatients(userId, q) {
  const b = await branch(userId); const term = '%' + String(q || '').trim() + '%';
  if (String(q || '').trim().length < 2) return [];
  const [rows] = await pool.query(
    "SELECT id, health_id, name, mobile FROM patients WHERE deleted_at IS NULL AND (health_id LIKE ? OR name LIKE ? OR mobile LIKE ?) ORDER BY name LIMIT 20",
    [term, term, term]
  );
  return rows;
}
async function searchMedicines(userId, q) {
  const b = await branch(userId); const term = '%' + String(q || '').trim() + '%';
  if (String(q || '').trim().length < 2) return [];
  const [rows] = await pool.query(
    `SELECT pm.id,pm.sku,pm.name,pm.generic_name,pm.composition,pm.strength,pm.dosage_form,
      pm.hsn_code,pm.gst_rate,pm.mrp,pm.sale_rate,pm.units_per_pack,pm.loose_unit_name,
      pm.pack_unit_name,pm.company_scheme_buy_qty,pm.company_scheme_free_qty,
      pm.company_discount_percent,
      COALESCE(SUM(CASE WHEN pb.expiry_date>=CURDATE() THEN pb.quantity-COALESCE(pb.reserved_quantity,0) ELSE 0 END),0) stock_base_units
     FROM pharmacy_medicines pm LEFT JOIN pharmacy_batches pb ON pb.medicine_id=pm.id
     WHERE pm.branch_id=? AND pm.is_active=1 AND
       (pm.name LIKE ? OR pm.generic_name LIKE ? OR pm.composition LIKE ? OR pm.sku LIKE ? OR pm.barcode LIKE ?)
     GROUP BY pm.id ORDER BY pm.name LIMIT 30`,
    [b, term, term, term, term, term]
  );
  return rows;
}
async function medicineBatches(userId, medicineId) {
  const b = await branch(userId);
  const [rows] = await pool.execute(
    `SELECT pb.id,pb.batch_number,pb.expiry_date,pb.quantity,pb.reserved_quantity,
      pb.mrp,pb.sale_rate,pb.purchase_rate,pm.hsn_code,pm.gst_rate,pm.units_per_pack,
      pm.loose_unit_name,pm.pack_unit_name,pm.composition,pm.dosage_form,pm.strength,
      GREATEST(0,pb.quantity-COALESCE(pb.reserved_quantity,0)) available_base_units
     FROM pharmacy_batches pb JOIN pharmacy_medicines pm ON pm.id=pb.medicine_id
     WHERE pm.id=:id AND pm.branch_id=:b AND pm.is_active=1 AND pb.expiry_date>=CURDATE()
       AND pb.quantity>COALESCE(pb.reserved_quantity,0)
     ORDER BY pb.expiry_date,pb.id`,
    { id: Number(medicineId), b }
  );
  return rows;
}
async function updateMedicine(userId, id, p) {
  const b = await branch(userId);
  const [result] = await pool.execute(
    `UPDATE pharmacy_medicines SET sku=:sku,barcode=:barcode,name=:name,generic_name=:generic,composition=:composition,
      strength=:strength,dosage_form=:form,hsn_code=:hsn,gst_rate=:gst,mrp=:mrp,
      purchase_rate=:purchase,sale_rate=:sale,units_per_pack=:units,loose_unit_name=:loose,
      pack_unit_name=:pack,company_scheme_buy_qty=:buy,company_scheme_free_qty=:free,
      company_discount_percent=:discount,reorder_level=:reorder
     WHERE id=:id AND branch_id=:b`,
    { id:Number(id), b, sku:p.sku, barcode:p.barcode||null, name:p.name, generic:p.genericName||null, composition:p.composition||null,
      strength:p.strength||null, form:p.dosageForm||null, hsn:p.hsnCode||null,
      gst:Number(p.gstRate||0), mrp:Number(p.mrp||0), purchase:Number(p.purchaseRate||0),
      sale:Number(p.saleRate||p.mrp||0), units:Number(p.unitsPerPack||1),
      loose:p.looseUnitName||'Unit', pack:p.packUnitName||'Pack',
      buy:Number(p.companySchemeBuyQty||0), free:Number(p.companySchemeFreeQty||0),
      discount:Number(p.companyDiscountPercent||0), reorder:Number(p.reorderLevel||0) }
  );
  if (!result.affectedRows) throw new AppError('Medicine not found', 404);
}
async function setMedicineActive(userId, id, active) {
  const b = await branch(userId);
  const [result] = await pool.execute('UPDATE pharmacy_medicines SET is_active=:active WHERE id=:id AND branch_id=:b',
    { active:active?1:0, id:Number(id), b });
  if (!result.affectedRows) throw new AppError('Medicine not found', 404);
}
async function listPurchases(userId) {
  const b=await branch(userId);
  const [rows]=await pool.query(`SELECT p.id,p.purchase_number,p.purchase_date,p.supplier_invoice_no,p.net_amount,p.status,s.name supplier_name
    FROM pharmacy_purchases p JOIN pharmacy_suppliers s ON s.id=p.supplier_id
    WHERE p.branch_id=? ORDER BY p.purchase_date DESC,p.id DESC LIMIT 200`,[b]);
  return rows;
}
async function getPurchase(userId,purchaseId) {
  const b=await branch(userId);
  const [[purchase]]=await pool.execute(`SELECT p.*,s.name supplier_name FROM pharmacy_purchases p
    JOIN pharmacy_suppliers s ON s.id=p.supplier_id WHERE p.id=:id AND p.branch_id=:b`,{id:Number(purchaseId),b});
  if(!purchase)return null;
  const [items]=await pool.execute(`SELECT pi.*,pm.name medicine_name,pm.composition,pm.dosage_form,pb.batch_number,pb.expiry_date,
    COALESCE((SELECT SUM(ri.quantity) FROM pharmacy_purchase_return_items ri JOIN pharmacy_purchase_returns rr ON rr.id=ri.return_id WHERE ri.purchase_item_id=pi.id AND rr.status='POSTED'),0) returned_quantity
    FROM pharmacy_purchase_items pi JOIN pharmacy_medicines pm ON pm.id=pi.medicine_id
    JOIN pharmacy_batches pb ON pb.id=pi.batch_id WHERE pi.purchase_id=:id ORDER BY pi.id`,{id:Number(purchaseId)});
  return {purchase,items};
}
async function saleReturn(userId, saleId, p) {
  const b = await branch(userId); const items = Array.isArray(p.items) ? p.items : [];
  if (!items.length || !p.reason) throw new AppError('Select at least one return item and provide a reason', 422);
  return withTransaction(async (conn) => {
    const [[sale]] = await conn.execute("SELECT * FROM pharmacy_sales WHERE id=:id AND branch_id=:b AND status IN ('PAID','PARTIAL','CREDIT','RETURNED') FOR UPDATE",
      { id:Number(saleId), b });
    if (!sale) throw new AppError('Sale not found or not returnable', 404);
    const no = await nextNumber(conn, 'pharmacy-sale-return', 'SRN');
    const checked=[]; let total=0;
    for (const x of items) {
      const qty=Number(x.quantity);
      const [[line]]=await conn.execute('SELECT * FROM pharmacy_sale_items WHERE id=:id AND sale_id=:saleId FOR UPDATE',
        { id:Number(x.saleItemId), saleId:sale.id });
      if (!line || qty<=0) throw new AppError('Invalid return line or quantity', 422);
      const [[returned]]=await conn.execute("SELECT COALESCE(SUM(ri.quantity),0) qty FROM pharmacy_sale_return_items ri JOIN pharmacy_sale_returns rr ON rr.id=ri.return_id WHERE ri.sale_item_id=:id AND rr.status='POSTED'",{id:line.id});
      if (qty>Number(line.quantity)-Number(returned.qty)) throw new AppError('Return quantity exceeds the unreturned sold quantity', 409);
      const baseUnits=Number(line.quantity_base_units||line.quantity);
      const baseQty=money(qty*baseUnits/Number(line.quantity));
      const amount=money(qty*Number(line.line_total)/Number(line.quantity));
      checked.push({line,qty,baseQty,amount}); total+=amount;
    }
    const [r]=await conn.execute("INSERT INTO pharmacy_sale_returns(branch_id,return_number,sale_id,reason,refund_amount,refund_method,created_by) VALUES(:b,:no,:sale,:reason,:amount,:method,:u)",
      {b,no,sale:sale.id,reason:p.reason,amount:money(total),method:p.refundMethod||'CREDIT_NOTE',u:userId});
    for(const x of checked){
      await conn.execute('INSERT INTO pharmacy_sale_return_items(return_id,sale_item_id,medicine_id,batch_id,quantity,quantity_base_units,unit_price,refund_amount,restock) VALUES(:r,:si,:m,:ba,:q,:base,:price,:amount,:restock)',
        {r:r.insertId,si:x.line.id,m:x.line.medicine_id,ba:x.line.batch_id,q:x.qty,base:x.baseQty,price:x.line.unit_price,amount:x.amount,restock:p.restock===false?0:1});
      if(p.restock!==false){
        await conn.execute('UPDATE pharmacy_batches SET quantity=quantity+:q WHERE id=:id',{q:x.baseQty,id:x.line.batch_id});
        const [[bal]]=await conn.execute('SELECT COALESCE(SUM(quantity),0) q FROM pharmacy_stock_ledger WHERE branch_id=:b AND medicine_id=:m',{b,m:x.line.medicine_id});
        await conn.execute("INSERT INTO pharmacy_stock_ledger(branch_id,medicine_id,batch_id,movement_type,reference_type,reference_id,quantity,balance_after,unit_cost,reason,created_by) VALUES(:b,:m,:batch,'SALE_RETURN','SALE_RETURN',:ref,:q,:bal,:cost,:reason,:u)",
          {b,m:x.line.medicine_id,batch:x.line.batch_id,ref:r.insertId,q:x.baseQty,bal:Number(bal.q)+x.baseQty,cost:0,reason:p.reason,u:userId});
      }
    }
    const [[remainingSaleItems]]=await conn.execute(`SELECT COUNT(*) AS remaining FROM pharmacy_sale_items si WHERE si.sale_id=:saleId AND si.quantity > COALESCE((SELECT SUM(ri.quantity) FROM pharmacy_sale_return_items ri JOIN pharmacy_sale_returns rr ON rr.id=ri.return_id WHERE ri.sale_item_id=si.id AND rr.status='POSTED'),0)`,{saleId:sale.id});
    if(Number(remainingSaleItems.remaining)===0) await conn.execute("UPDATE pharmacy_sales SET status='RETURNED' WHERE id=:id",{id:sale.id});
    return {id:r.insertId,returnNumber:no,amount:money(total)};
  });
}
async function purchaseReturn(userId, purchaseId, p) {
  const b=await branch(userId); const items=Array.isArray(p.items)?p.items:[];
  if(!items.length||!p.reason) throw new AppError('Select at least one purchase item and provide a reason',422);
  return withTransaction(async(conn)=>{
    const [[purchase]]=await conn.execute("SELECT * FROM pharmacy_purchases WHERE id=:id AND branch_id=:b AND status='POSTED' FOR UPDATE",{id:Number(purchaseId),b});
    if(!purchase) throw new AppError('Purchase not found or not returnable',404);
    const no=await nextNumber(conn,'pharmacy-purchase-return','PRN'); const checked=[]; let total=0;
    for(const x of items){
      const qty=Number(x.quantity);
      const [[line]]=await conn.execute('SELECT pi.*,pb.quantity batch_quantity,pb.reserved_quantity batch_reserved_quantity,pm.units_per_pack FROM pharmacy_purchase_items pi JOIN pharmacy_batches pb ON pb.id=pi.batch_id JOIN pharmacy_medicines pm ON pm.id=pi.medicine_id WHERE pi.id=:id AND pi.purchase_id=:purchase FOR UPDATE',{id:Number(x.purchaseItemId),purchase:purchase.id});
      if(!line||qty<=0) throw new AppError('Invalid purchase return line or quantity',422);
      const [[returned]]=await conn.execute("SELECT COALESCE(SUM(ri.quantity),0) qty FROM pharmacy_purchase_return_items ri JOIN pharmacy_purchase_returns rr ON rr.id=ri.return_id WHERE ri.purchase_item_id=:id AND rr.status='POSTED'",{id:line.id});
      if(qty>Number(line.quantity)+Number(line.free_quantity||0)-Number(returned.qty)) throw new AppError('Return quantity exceeds purchased and free scheme quantity',409);
      const units=Number(line.units_per_pack_snapshot||line.units_per_pack||1);
      const baseQty=money(qty*units);
      if(baseQty>Number(line.batch_quantity)-Number(line.batch_reserved_quantity||0)) throw new AppError('Cannot return stock that is sold, reserved or otherwise unavailable in this batch',409);
      const refundablePaidQty=Math.min(qty,Math.max(0,Number(line.quantity)-Number(returned.qty)));
      const amount=money(refundablePaidQty*Number(line.purchase_rate)); checked.push({line,qty,baseQty,amount}); total+=amount;
    }
    const [r]=await conn.execute('INSERT INTO pharmacy_purchase_returns(branch_id,return_number,purchase_id,supplier_id,reason,amount,created_by) VALUES(:b,:no,:purchase,:supplier,:reason,:amount,:u)',
      {b,no,purchase:purchase.id,supplier:purchase.supplier_id,reason:p.reason,amount:money(total),u:userId});
    for(const x of checked){
      await conn.execute('INSERT INTO pharmacy_purchase_return_items(return_id,purchase_item_id,medicine_id,batch_id,quantity,quantity_base_units,purchase_rate,amount) VALUES(:r,:pi,:m,:ba,:q,:base,:rate,:amount)',
        {r:r.insertId,pi:x.line.id,m:x.line.medicine_id,ba:x.line.batch_id,q:x.qty,base:x.baseQty,rate:x.line.purchase_rate,amount:x.amount});
      await conn.execute('UPDATE pharmacy_batches SET quantity=quantity-:q WHERE id=:id',{q:x.baseQty,id:x.line.batch_id});
      const [[bal]]=await conn.execute('SELECT COALESCE(SUM(quantity),0) q FROM pharmacy_stock_ledger WHERE branch_id=:b AND medicine_id=:m',{b,m:x.line.medicine_id});
      await conn.execute("INSERT INTO pharmacy_stock_ledger(branch_id,medicine_id,batch_id,movement_type,reference_type,reference_id,quantity,balance_after,unit_cost,reason,created_by) VALUES(:b,:m,:batch,'PURCHASE_RETURN','PURCHASE_RETURN',:ref,:q,:bal,:cost,:reason,:u)",
        {b,m:x.line.medicine_id,batch:x.line.batch_id,ref:r.insertId,q:-x.baseQty,bal:Number(bal.q)-x.baseQty,cost:money(Number(x.line.purchase_rate)/Number(x.line.units_per_pack_snapshot||1)),reason:p.reason,u:userId});
    }
    return {id:r.insertId,returnNumber:no,amount:money(total)};
  });
}
module.exports={searchPatients,searchMedicines,medicineBatches,updateMedicine,setMedicineActive,listPurchases,getPurchase,saleReturn,purchaseReturn};
