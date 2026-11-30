const consultationService = require('../services/consultationService');
const opdService = require('../services/opdService');
const { pool } = require('../config/database');
const AppError = require('../utils/AppError');
const prescriptionService = require('../services/prescriptionService');
const pharmacyRxService = require('../services/pharmacyRxService');

function todayStr() {
  return new Date().toISOString().slice(0, 10);
}

/** Resolves the doctor context for the logged-in user. */
function requireDoctorContext(req) {
  if (!req.user.doctorId && !req.user.roles.includes('SUPER_ADMIN')) {
    throw new AppError('This area is only available to doctors', 403);
  }
  return req.user.doctorId;
}

async function dashboard(req, res, next) {
  try {
    const doctorId = requireDoctorContext(req);
    const date = req.query.date || todayStr();

    const stats = doctorId
      ? await consultationService.getDoctorDashboard(doctorId, date)
      : { totalToday: 0, waiting: 0, called: 0, inConsultation: 0, completed: 0, upcoming: 0 };

    const queue = await opdService.getQueue({ date, doctorId });

    const [upcoming] = await pool.execute(
      `SELECT a.id, a.appointment_date, a.slot_time, a.token_number,
              p.health_id, p.name AS patient_name, p.age_years, p.gender,
              a.referral_code, rp.provider_name AS referral_provider_name
       FROM appointments a
       JOIN patients p ON p.id = a.patient_id
       LEFT JOIN referral_providers rp ON rp.id = a.referral_provider_id
       WHERE a.doctor_id = :doctorId AND a.appointment_date > :date
         AND a.status IN ('BOOKED','RESCHEDULED')
       ORDER BY a.appointment_date, a.slot_time LIMIT 15`,
      { doctorId, date }
    );

    res.render('doctors/portal-dashboard', {
      title: 'Doctor Portal',
      stats,
      queue,
      upcoming,
      date
    });
  } catch (err) {
    next(err);
  }
}

async function queue(req, res, next) {
  try {
    const doctorId = requireDoctorContext(req);
    const date = req.query.date || todayStr();
    const rows = await opdService.getQueue({ date, doctorId });
    const stats = doctorId
      ? await consultationService.getDoctorDashboard(doctorId, date)
      : { totalToday: 0, waiting: 0, called: 0, inConsultation: 0, completed: 0, upcoming: 0 };
    res.render('doctors/portal-queue', { title: 'My Patients Today', rows, date, stats });
  } catch (err) {
    next(err);
  }
}

/** Calls the next waiting patient in token order. */
async function callNext(req, res, next) {
  try {
    const doctorId = requireDoctorContext(req);
    const date = todayStr();
    const rows = await opdService.getQueue({ date, doctorId });
    const nextPatient = rows.find((r) => r.visit_status === 'WAITING');
    if (!nextPatient) {
      req.flash('errors', [{ message: 'No patients are waiting.' }]);
      return res.redirect('/doctor/queue');
    }
    await opdService.updateVisitStatus(nextPatient.visit_id, 'CALLED', req.user.id);
    req.flash('success', `Called token ${String(nextPatient.token_number).padStart(3, '0')} — ${nextPatient.patient_name}.`);
    res.redirect('/doctor/queue');
  } catch (err) {
    next(err);
  }
}

async function consultation(req, res, next, forcedQuery = null) {
  try {
    requireDoctorContext(req);
    await consultationService.assertDoctorCanAccessVisit(req.params.visitId, req.user);

    const context = await consultationService.getConsultationContext(req.params.visitId);
    if (!context) throw new AppError('Visit not found', 404);

    const branchId = context.visit.branch_id || req.user.branch_id || null;
    // Stock is branch-scoped and excludes expired and reserved quantities.
    // A missing pharmacy catalogue link is treated as zero available stock.
    const [medicines] = await pool.execute(
      `SELECT m.id, m.name, m.strength, m.composition, m.form,
              COALESCE(SUM(
                CASE WHEN pb.expiry_date >= CURDATE()
                  THEN GREATEST(pb.quantity - COALESCE(pb.reserved_quantity, 0), 0)
                  ELSE 0 END
              ), 0) AS available_stock,
              COALESCE(MAX(pm.reorder_level), 0) AS reorder_level,
              MAX(previous_regimen.previous_medicine_form) AS previous_medicine_form,
              MAX(previous_regimen.previous_dosage) AS previous_dosage,
              MAX(previous_regimen.previous_frequency) AS previous_frequency,
              MAX(previous_regimen.previous_duration) AS previous_duration,
              MAX(previous_regimen.previous_route) AS previous_route,
              MAX(previous_regimen.previous_quantity) AS previous_quantity,
              MAX(previous_regimen.previous_instructions) AS previous_instructions
       FROM medicines m
       LEFT JOIN pharmacy_medicines pm
         ON pm.medicine_id = m.id AND pm.branch_id = :branchId AND pm.is_active = 1
       LEFT JOIN pharmacy_batches pb ON pb.medicine_id = pm.id
       LEFT JOIN (
         SELECT latest.*
         FROM (
           SELECT pi.medicine_id,
                  pi.medicine_form AS previous_medicine_form,
                  pi.dosage AS previous_dosage,
                  pi.frequency AS previous_frequency,
                  pi.duration AS previous_duration,
                  pi.route AS previous_route,
                  pi.quantity AS previous_quantity,
                  pi.instructions AS previous_instructions,
                  pr.created_at AS previous_prescribed_at,
                  ROW_NUMBER() OVER (
                    PARTITION BY pi.medicine_id
                    ORDER BY pr.created_at DESC, pr.id DESC, pi.id DESC
                  ) AS regimen_rank
           FROM prescription_items pi
           INNER JOIN prescriptions pr ON pr.id = pi.prescription_id
           WHERE pi.medicine_id IS NOT NULL AND pr.is_current = 1
         ) latest
         WHERE latest.regimen_rank = 1
       ) previous_regimen ON previous_regimen.medicine_id = m.id
       WHERE m.is_active = 1
       GROUP BY m.id, m.name, m.strength, m.composition, m.form
       ORDER BY m.name LIMIT 500`,
      { branchId }
    );
    const [formOptions] = await pool.execute(
      "SELECT value FROM prescription_option_values WHERE option_type = 'FORM' ORDER BY value"
    );
    const [routeOptions] = await pool.execute(
      "SELECT value FROM prescription_option_values WHERE option_type = 'ROUTE' ORDER BY value"
    );

    const editMode = String((forcedQuery || req.query).edit || '') === '1';
    res.render('doctors/consultation', {
      title: `Consultation — ${context.visit.patient_name}`,
      ...context,
      medicines,
      formOptions: formOptions.map(x => x.value),
      routeOptions: routeOptions.map(x => x.value),
      editMode
    });
  } catch (err) {
    next(err);
  }
}

async function editConsultation(req, res, next) {
  // Pass a plain object because consultation() reads the edit flag as a
  // property. URLSearchParams exposes get(), not .edit, which previously
  // caused the Edit Consultation route to render the page as read-only.
  return consultation(req, res, next, { edit: '1' });
}

async function saveConsultation(req, res, next) {
  try {
    requireDoctorContext(req);
    await consultationService.assertDoctorCanAccessVisit(req.params.visitId, req.user);
    const items = prescriptionService.itemsFromBody(req.body);
    if (!items.length) throw new AppError('Add at least one medicine to save the consultation and prescription.', 422);
    const result = await consultationService.saveConsultation(req.params.visitId, { ...req.body, allowFinalizedEdit: req.body._editMode === '1' }, req.user.id, items);
    req.flash('success', `Consultation and prescription ${result.prescription.code} (v${result.prescription.version}) saved together.`);
    res.redirect(`/doctor/consultation/${req.params.visitId}`);
  } catch (err) {
    if (err instanceof AppError) {
      req.flash('errors', [{ message: err.message }]);
      return res.redirect(`/doctor/consultation/${req.params.visitId}`);
    }
    next(err);
  }
}

async function completeVisit(req, res, next) {
  try {
    requireDoctorContext(req);
    await consultationService.assertDoctorCanAccessVisit(req.params.visitId, req.user);
    await opdService.updateVisitStatus(req.params.visitId, 'COMPLETED', req.user.id);
    req.flash('success', 'Consultation completed. The clinical record is now finalized.');
    const [[invoice]] = await pool.execute('SELECT id, status FROM invoices WHERE visit_id = :visitId ORDER BY created_at DESC LIMIT 1', { visitId: req.params.visitId });
    const [[latestPrescription]] = await pool.execute(
      'SELECT id FROM prescriptions WHERE visit_id = :visitId AND is_current = 1 ORDER BY created_at DESC LIMIT 1',
      { visitId: req.params.visitId }
    );
    if (latestPrescription) {
      try {
        await pharmacyRxService.createOutOfStockAlertsForPrescription(latestPrescription.id, req.user.id);
      } catch (notificationError) {
        // A pharmacy notification failure must never undo or block a finalized clinical visit.
        console.error('[pharmacy] Failed to create prescription stock alerts:', notificationError.message);
      }
    }
    const destination = invoice && invoice.status !== 'PAID'
      ? '/billing/invoices/' + invoice.id
      : '/doctor/queue';
    if (latestPrescription) {
      return res.redirect(
        `/doctor/consultation/${req.params.visitId}?printPrescriptionId=${encodeURIComponent(latestPrescription.id)}&afterComplete=${encodeURIComponent(destination)}`
      );
    }
    res.redirect(destination);
  } catch (err) {
    if (err instanceof AppError) {
      req.flash('errors', [{ message: err.message }]);
      return res.redirect(`/doctor/consultation/${req.params.visitId}`);
    }
    next(err);
  }
}

async function profile(req, res, next) {
  try {
    const doctorId = requireDoctorContext(req);
    const doctorService = require('../services/doctorService');
    const doctor = await doctorService.getOwnProfile(doctorId);
    if (!doctor) throw new AppError('Doctor profile not found', 404);
    res.render('doctors/portal-profile', { title: 'My Profile', doctor });
  } catch (err) { next(err); }
}

async function updateProfile(req, res, next) {
  try {
    const doctorId = requireDoctorContext(req);
    const doctorService = require('../services/doctorService');
    await doctorService.updateOwnProfile(doctorId, req.user.id, req.body);
    req.flash('success', 'Your doctor profile has been updated.');
    res.redirect('/doctor/profile');
  } catch (err) {
    if (err instanceof AppError) {
      req.flash('errors', [{ message: err.message }]);
      return res.redirect('/doctor/profile');
    }
    next(err);
  }
}


async function saveClinicalFindingSuggestion(req, res, next) {
  try {
    const doctorId = requireDoctorContext(req);
    const finding = String(req.body.finding || '').trim().replace(/\s+/g, ' ');
    if (!doctorId) throw new AppError('A doctor account is required', 403);
    if (!finding || finding.length < 2) return res.status(422).json({ ok: false, message: 'Clinical finding is too short.' });
    if (finding.length > 255) return res.status(422).json({ ok: false, message: 'Clinical finding is too long.' });

    await pool.execute(
      `INSERT INTO doctor_clinical_finding_suggestions (doctor_id, finding, normalized)
       VALUES (:doctorId, :finding, :normalized)
       ON DUPLICATE KEY UPDATE finding = VALUES(finding), updated_at = NOW()`,
      { doctorId, finding, normalized: finding.toLowerCase() }
    );
    res.json({ ok: true, finding });
  } catch (err) {
    next(err);
  }
}

async function saveComplaintSuggestion(req, res, next) {
  try {
    const doctorId = requireDoctorContext(req);
    const complaint = String(req.body.complaint || '').trim().replace(/\s+/g, ' ');
    if (!doctorId) throw new AppError('A doctor account is required', 403);
    if (!complaint || complaint.length < 2) return res.status(422).json({ ok: false, message: 'Complaint is too short.' });
    if (complaint.length > 255) return res.status(422).json({ ok: false, message: 'Complaint is too long.' });

    await pool.execute(
      `INSERT INTO doctor_complaint_suggestions (doctor_id, complaint, normalized)
       VALUES (:doctorId, :complaint, :normalized)
       ON DUPLICATE KEY UPDATE complaint = VALUES(complaint), updated_at = NOW()`,
      { doctorId, complaint, normalized: complaint.toLowerCase() }
    );
    res.json({ ok: true, complaint });
  } catch (err) {
    next(err);
  }
}

module.exports = { dashboard, queue, callNext, consultation, editConsultation, saveConsultation, completeVisit, profile, updateProfile, saveComplaintSuggestion, saveClinicalFindingSuggestion };
