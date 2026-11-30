const { pool, withTransaction } = require('../config/database');
const AppError = require('../utils/AppError');

function requestedQuantity(value) {
  const match = String(value || '').trim().match(/^(\d+(?:\.\d+)?)/);
  const parsed = match ? Number(match[1]) : 1;
  return { quantity: Number.isFinite(parsed) && parsed > 0 ? parsed : 1, needsReview: !match };
}

async function branchForUser(userId) {
  const [[user]] = await pool.execute('SELECT branch_id FROM users WHERE id = :id', { id: userId });
  if (!user || !user.branch_id) throw new AppError('Your account is not assigned to a pharmacy branch.', 403);
  return user.branch_id;
}

async function findCatalogueMedicine(conn, branchId, item) {
  const [[medicine]] = await conn.execute(
    `SELECT id, medicine_id, name, generic_name, composition, strength, dosage_form, hsn_code, units_per_pack, mrp, sale_rate, gst_rate
     FROM pharmacy_medicines
     WHERE branch_id = :branchId AND is_active = 1
       AND ((:medicineId IS NOT NULL AND medicine_id = :medicineId)
         OR (LOWER(name) = LOWER(:name) AND (generic_name <=> :composition OR composition <=> :composition)))
     ORDER BY (medicine_id = :medicineId) DESC, id
     LIMIT 1`,
    {
      branchId,
      medicineId: item.medicine_id || null,
      name: item.medicine_name_freetext,
      composition: item.composition || null
    }
  );
  return medicine || null;
}

async function getPrescriptionForBilling(code, userId) {
  const branchId = await branchForUser(userId);
  const normalized = String(code || '').trim().toUpperCase();
  if (!/^RX[A-Z0-9-]{5,25}$/.test(normalized)) throw new AppError('Enter a valid RX number.', 422);

  const [[prescription]] = await pool.execute(
    `SELECT pr.id, pr.prescription_code, pr.version, pr.patient_id, p.health_id,
            p.name AS patient_name, p.mobile, v.branch_id, v.status AS visit_status,
            du.name AS doctor_name
     FROM prescriptions pr
     JOIN patients p ON p.id = pr.patient_id
     JOIN opd_visits v ON v.id = pr.visit_id
     LEFT JOIN doctors d ON d.id = pr.doctor_id
     LEFT JOIN users du ON du.id = d.user_id
     WHERE pr.prescription_code = :code AND pr.is_current = 1
       AND v.branch_id = :branchId
     ORDER BY pr.version DESC LIMIT 1`,
    { code: normalized, branchId }
  );
  if (!prescription) throw new AppError('No current prescription found for this RX number in your branch.', 404);

  const [items] = await pool.execute(
    `SELECT id AS prescription_item_id, medicine_id, medicine_name_freetext,
            composition, medicine_form, dosage, frequency, duration, route,
            quantity AS prescribed_quantity, instructions
     FROM prescription_items WHERE prescription_id = :id ORDER BY sort_order, id`,
    { id: prescription.id }
  );

  const billItems = [];
  const unavailable = [];
  for (const item of items) {
    const requested = requestedQuantity(item.prescribed_quantity);
    const medicine = await findCatalogueMedicine(pool, branchId, item);
    if (!medicine) {
      unavailable.push({
        prescriptionItemId: item.prescription_item_id,
        medicineName: item.medicine_name_freetext,
        reason: 'Medicine is not linked to this branch pharmacy catalogue.',
        requestedQuantity: requested.quantity
      });
      continue;
    }

    const [batches] = await pool.execute(
      `SELECT id, batch_number, expiry_date, quantity, reserved_quantity,
              mrp, sale_rate
       FROM pharmacy_batches
       WHERE medicine_id = :medicineId
         AND expiry_date >= CURDATE()
         AND (quantity - COALESCE(reserved_quantity, 0)) > 0
       ORDER BY expiry_date ASC, id ASC`,
      { medicineId: medicine.id }
    );

    const available = batches.reduce((sum, batch) =>
      sum + Math.max(0, Number(batch.quantity) - Number(batch.reserved_quantity || 0)), 0);
    if (available < requested.quantity) {
      unavailable.push({
        prescriptionItemId: item.prescription_item_id,
        medicineName: item.medicine_name_freetext,
        reason: available > 0 ? 'Insufficient stock for the prescribed quantity.' : 'Out of stock.',
        requestedQuantity: requested.quantity,
        availableQuantity: available
      });
      continue;
    }

    let remaining = requested.quantity;
    for (const batch of batches) {
      if (remaining <= 0) break;
      const batchAvailable = Math.max(0, Number(batch.quantity) - Number(batch.reserved_quantity || 0));
      const quantity = Math.min(remaining, batchAvailable);
      if (!quantity) continue;
      billItems.push({
        prescriptionItemId: item.prescription_item_id,
        medicineId: medicine.id,
        composition: medicine.composition || medicine.generic_name || '',
        dosageForm: medicine.dosage_form || item.medicine_form || '',
        batchId: batch.id,
        batchNumber: batch.batch_number,
        expiryDate: batch.expiry_date,
        medicineName: item.medicine_name_freetext,
        dosage: item.dosage,
        frequency: item.frequency,
        duration: item.duration,
        prescribedQuantity: item.prescribed_quantity,
        quantity,
        quantityNeedsReview: requested.needsReview,
        unitPrice: Number(batch.sale_rate || batch.mrp || medicine.sale_rate || medicine.mrp || 0),
        discount: 0
      });
      remaining -= quantity;
    }
  }

  return {
    prescription,
    items: billItems,
    unavailable,
    prescribedItemCount: items.length
  };
}

async function listPrescriptionSuggestions(userId) {
  const branchId = await branchForUser(userId);
  const [rows] = await pool.execute(
    `SELECT pr.id, pr.prescription_code, pr.version, pr.created_at,
            p.id AS patient_id, p.health_id, p.name AS patient_name, p.mobile,
            u.name AS doctor_name,
            (SELECT COUNT(*) FROM prescription_items pi WHERE pi.prescription_id = pr.id) AS item_count
     FROM prescriptions pr
     JOIN opd_visits v ON v.id = pr.visit_id
     JOIN patients p ON p.id = pr.patient_id
     LEFT JOIN doctors d ON d.id = pr.doctor_id
     LEFT JOIN users u ON u.id = d.user_id
     WHERE pr.is_current = 1 AND v.status = 'COMPLETED'
       AND v.branch_id = :branchId
       AND NOT EXISTS (
         SELECT 1 FROM pharmacy_sales s
         WHERE s.prescription_id = pr.id AND s.status NOT IN ('CANCELLED','RETURNED')
       )
     ORDER BY pr.created_at DESC LIMIT 50`,
    { branchId }
  );
  return rows;
}

async function createOutOfStockAlertsForPrescription(prescriptionId, actorUserId) {
  return withTransaction(async (conn) => {
    const [[prescription]] = await conn.execute(
      `SELECT pr.id, pr.patient_id, pr.prescription_code, v.branch_id
       FROM prescriptions pr JOIN opd_visits v ON v.id = pr.visit_id
       WHERE pr.id = :id AND pr.is_current = 1`,
      { id: prescriptionId }
    );
    if (!prescription) return { created: 0 };

    const [items] = await conn.execute(
      `SELECT id AS prescription_item_id, medicine_id, medicine_name_freetext,
              composition, quantity
       FROM prescription_items WHERE prescription_id = :id ORDER BY sort_order, id`,
      { id: prescriptionId }
    );

    let created = 0;
    for (const item of items) {
      const medicine = await findCatalogueMedicine(conn, prescription.branch_id, item);
      let available = 0;
      if (medicine) {
        const [[stock]] = await conn.execute(
          `SELECT COALESCE(SUM(GREATEST(pb.quantity - COALESCE(pb.reserved_quantity, 0), 0)), 0) AS available
           FROM pharmacy_batches pb
           WHERE pb.medicine_id = :medicineId AND pb.expiry_date >= CURDATE()`,
          { medicineId: medicine.id }
        );
        available = Number(stock.available || 0);
      }

      if (available > 0) continue;
      const masterMedicineId = item.medicine_id || (medicine && medicine.medicine_id);
      await conn.execute(
        `INSERT INTO pharmacy_stock_requests
          (branch_id, prescription_id, prescription_item_id, patient_id, medicine_id,
           medicine_name_snapshot, composition_snapshot, requested_quantity,
           available_quantity, status, created_by)
         VALUES (:branchId, :prescriptionId, :itemId, :patientId, :medicineId,
                 :name, :composition, :quantity, 0, 'OPEN', :createdBy)
         ON DUPLICATE KEY UPDATE
           available_quantity = 0,
           status = IF(status = 'FULFILLED', 'OPEN', status),
           updated_at = NOW()`,
        {
          branchId: prescription.branch_id,
          prescriptionId,
          itemId: item.prescription_item_id,
          patientId: prescription.patient_id,
          medicineId: masterMedicineId || null,
          name: item.medicine_name_freetext,
          composition: item.composition || null,
          quantity: item.quantity || null,
          createdBy: actorUserId
        }
      );
      created++;
    }
    return { created };
  });
}

async function listOpenStockRequests(userId) {
  const branchId = await branchForUser(userId);
  const [rows] = await pool.execute(
    `SELECT sr.*, pr.prescription_code, p.health_id, p.name AS patient_name,
            u.name AS prescribed_by
     FROM pharmacy_stock_requests sr
     JOIN prescriptions pr ON pr.id = sr.prescription_id
     JOIN patients p ON p.id = sr.patient_id
     JOIN users u ON u.id = sr.created_by
     WHERE sr.branch_id = :branchId AND sr.status <> 'FULFILLED'
     ORDER BY FIELD(sr.status, 'OPEN','ACKNOWLEDGED'), sr.created_at DESC
     LIMIT 100`,
    { branchId }
  );
  return rows;
}

async function acknowledgeStockRequest(requestId, userId) {
  const branchId = await branchForUser(userId);
  const [result] = await pool.execute(
    `UPDATE pharmacy_stock_requests
     SET status = 'ACKNOWLEDGED', acknowledged_by = :userId,
         acknowledged_at = NOW(), updated_at = NOW()
     WHERE id = :id AND branch_id = :branchId AND status = 'OPEN'`,
    { id: requestId, branchId, userId }
  );
  if (!result.affectedRows) throw new AppError('Open pharmacy stock alert not found.', 404);
}

module.exports = {
  getPrescriptionForBilling,
  listPrescriptionSuggestions,
  createOutOfStockAlertsForPrescription,
  listOpenStockRequests,
  acknowledgeStockRequest
};
