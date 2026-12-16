const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const ejs = require('ejs');

test('doctor consultation and prescription templates compile', () => {
  const files = [
    path.join(__dirname, '..', 'views', 'doctors', 'consultation.ejs'),
    path.join(__dirname, '..', 'views', 'print', 'prescription.ejs')
  ];

  for (const file of files) {
    assert.doesNotThrow(() => {
      ejs.compile(fs.readFileSync(file, 'utf8'), { filename: file });
    }, file);
  }
});

test('unified doctor consultation form contains one save action and no Symptoms field', () => {
  const file = path.join(__dirname, '..', 'views', 'doctors', 'consultation.ejs');
  const source = fs.readFileSync(file, 'utf8');

  assert.equal(source.includes('name="symptoms"'), false);
  assert.equal(source.includes('Clinical Findings'), true);
  assert.equal(source.includes('Save Consultation &amp; Prescription'), true);
  assert.equal(source.includes('Is this consultation complementary?'), true);
});


test('Edit Consultation route forces edit mode instead of rendering finalized visits read-only', () => {
  const source = fs.readFileSync(path.join(__dirname, '..', 'controllers', 'doctorPortalController.js'), 'utf8');
  assert.match(source, /async function editConsultation[\s\S]*?consultation\(req, res, next, \{ edit: '1' \}\)/);
  assert.doesNotMatch(source, /new URLSearchParams\(\{ edit: '1' \}\)/);
  const view = fs.readFileSync(path.join(__dirname, '..', 'views', 'doctors', 'consultation.ejs'), 'utf8');
  assert.match(view, /name="_editMode" value="<%= editMode \? '1' : '0' %>"/);
  assert.match(view, /href="\/doctor\/consultation\/<%= visit\.id %>\/edit"/);
});


test('pregnancy calculator supports USG and ultrasound EDD dating', () => {
  const calc = require('../utils/pregnancyCalculator');
  const usg = calc.calculatePregnancyFromUltrasound('2026-10-08', 12, 3, new Date(2026, 9, 8));
  assert.ok(usg);
  assert.equal(usg.referenceMode, 'USG');
  assert.equal(usg.gestationalAgeWeeks, 12);
  assert.equal(usg.gestationalAgeDays, 3);
  assert.equal(usg.estimatedDueDate, '2027-04-19');

  const usgEdd = calc.calculatePregnancyFromUltrasoundEdd('2027-04-19', new Date(2026, 9, 8));
  assert.ok(usgEdd);
  assert.equal(usgEdd.referenceMode, 'USG_EDD');
  assert.equal(usgEdd.estimatedDueDate, '2027-04-19');
});

test('OTP signup verification accepts mysql2 JSON objects without JSON.parse errors', () => {
  const source = fs.readFileSync(path.join(__dirname, '..', 'controllers', 'authController.js'), 'utf8');
  assert.match(source, /typeof record\.payload === 'string'/);
  assert.match(source, /\? JSON\.parse\(record\.payload \|\| '\{\}'\)/);
  assert.match(source, /:\s*\(record\.payload \|\| \{\}\)/);
  assert.doesNotMatch(source, /const payload = JSON\.parse\(record\.payload/);
});

test('login page does not offer Google sign-in', () => {
  const source = fs.readFileSync(path.join(__dirname, '..', 'views', 'auth', 'login.ejs'), 'utf8');
  assert.doesNotMatch(source, /Continue with Google/i);
  assert.doesNotMatch(source, /href=["']\/auth\/google["']/i);
  assert.match(source, /name=["']identifier["']/);
  assert.match(source, /name=["']password["']/);
});

test('all rendered dates use dd-mm-yyyy formatters', () => {
  const { formatDate, formatDateTime } = require('../utils/dateFormat');
  assert.equal(formatDate('2026-10-08'), '08-10-2026');
  assert.match(formatDateTime('2026-10-08T14:35:00'), /^08-10-2026 14:35$/);

  const views = [
    'views/patients/list.ejs',
    'views/patients/profile.ejs',
    'views/opd/appointments.ejs',
    'views/opd/appointment-detail.ejs',
    'views/doctors/consultation.ejs',
    'views/billing/invoices.ejs',
    'views/patient-portal/dashboard.ejs',
    'views/patient-portal/prescription.ejs',
    'views/lab/orders.ejs',
    'views/pharmacy/batches.ejs',
    'views/print/token.ejs',
    'views/print/invoice.ejs',
    'views/print/prescription.ejs',
    'views/print/registration-slip.ejs'
  ];

  for (const relative of views) {
    const source = fs.readFileSync(path.join(__dirname, '..', relative), 'utf8');
    assert.doesNotMatch(source, /\.toLocaleDateString\s*\(/, relative);
    assert.doesNotMatch(source, /\.toLocaleString\s*\(/, relative);
  }
});

test('doctor Rx editor uses the requested default form, dose, and instructions for new medicines', () => {
  const source = fs.readFileSync(path.join(__dirname, '..', 'views', 'doctors', 'consultation.ejs'), 'utf8');
  assert.match(source, /const medicineForm = item\.medicine_form \|\| 'Tablet';/);
  assert.match(source, /const dosage = item\.dosage \|\| '1';/);
  assert.match(source, /const instructions = item\.instructions \|\| 'After food';/);
  assert.ok(source.includes(String.raw`value="'+esc(dosage)+'"`));
  assert.ok(source.includes(String.raw`value="'+esc(instructions)+'"`));
});

test('OPD booking loads doctors after branch and department selection', () => {
  const source = fs.readFileSync(path.join(__dirname, '..', 'views', 'opd', 'book.ejs'), 'utf8');
  assert.match(source, /fetch\('\/doctors\/api\/list\?branchId=/);
  assert.match(source, /departmentId=/);
  assert.match(source, /doctorSel\.addEventListener\('change', loadDoctorDates\)/);
  assert.match(source, /available-dates/);
  assert.ok(source.includes("'/slots?date='"), 'booking requests slots for the selected doctor and date');
});

test('USG dating migration and Bengali prescription rows are present', () => {
  const migration = fs.readFileSync(path.join(__dirname, '..', 'database', 'migrations', '1007_ultrasound_pregnancy_dating.sql'), 'utf8');
  for (const field of ['pregnancy_dating_method', 'usg_date', 'usg_gestational_age_weeks', 'usg_gestational_age_days', 'usg_edd']) {
    assert.match(migration, new RegExp(field, 'i'));
  }
  const prescription = fs.readFileSync(path.join(__dirname, '..', 'views', 'print', 'prescription.ejs'), 'utf8');
  assert.match(prescription, /rx-bengali-row/);
  assert.match(prescription, /<td colspan="6">[\s\S]*?বাংলা নির্দেশনা:/);
  const adviceIndex = prescription.indexOf('<% if (prescription.advice)');
  const rightColumnIndex = prescription.indexOf('<div class="rx-right">');
  const leftColumnEndIndex = prescription.indexOf('</div>\n\n    <div class="rx-right">');
  assert.ok(adviceIndex > rightColumnIndex, 'Advice must be rendered in the right column');
  assert.ok(leftColumnEndIndex > 0 && adviceIndex > leftColumnEndIndex, 'Advice must not remain in the left column');
  const printCss = fs.readFileSync(path.join(__dirname, '..', 'public', 'css', 'print.css'), 'utf8');
  assert.match(printCss, /grid-template-columns:39% 61%/);
  assert.match(printCss, /\.rx-compact-table th,.rx-compact-table td\{[^}]*font-size:9\.2px/);
  assert.match(printCss, /\.rx-med-name\{display:block;font-size:9\.8px/);
  assert.match(prescription, /class="rx-bengali-row"[\s\S]*?<td colspan="6">/);
  assert.doesNotMatch(prescription, /rx-bengali-row[\\s\\S]{0,800}medicine_name_freetext/);
  const textUtil = require('../utils/prescriptionText');
  const result = textUtil.describeItem({ medicine_form: 'tablet', dosage: '1', frequency: 'BD', route: 'P/O', duration: '5', instructions: 'After food' });
  assert.match(result.bengali, /দিনে 02 বার/);
  assert.doesNotMatch(result.bengali, /tablet|ট্যাবলেট.*[A-Z][A-Z]/i);
  assert.doesNotMatch(result.bengali, /medicine_name_freetext/i);
  assert.match(result.bengali, /খাবারের পরে/);
});


test('Agent OPD booking uses dynamic department, doctor, date and slot cascade', () => {
  const source = fs.readFileSync(path.join(__dirname, '..', 'views', 'agent', 'opd-book.ejs'), 'utf8');
  assert.match(source, /\/doctors\/api\/list\?branchId=/);
  assert.match(source, /departmentId=/);
  assert.match(source, /agentDepartmentId/);
  assert.match(source, /agentDoctorId/);
  assert.match(source, /available-dates/);
  assert.match(source, /\/doctors\/.*\/slots/);
  assert.match(source, /agentSlotTime/);
  // flatpickr may call disable before picker is assigned; this must not abort startup.
  assert.ok(source.includes("disable:[d=>!availableDates.has(picker ? picker.formatDate(d,'Y-m-d') : '')]"));
  assert.ok(source.includes('<button type="submit" class="btn btn-primary btn-lg">Book OPD Appointment</button>'));
});


test('Receptionist Today Queue exposes vitals save flow and controller normalizes empty vitals', () => {
  const queue = fs.readFileSync(path.join(__dirname, '..', 'views', 'opd', 'queue.ejs'), 'utf8');
  const controller = fs.readFileSync(path.join(__dirname, '..', 'controllers', 'opdController.js'), 'utf8');
  const migration = fs.readFileSync(path.join(__dirname, '..', 'database', 'migrations', '1001_receptionist_vitals_hardening.sql'), 'utf8');
  assert.match(queue, /\/opd\/visits\/<%= r\.visit_id %>\/vitals/);
  assert.match(controller, /respiratoryRate: String\(req\.body\.respiratoryRate \|\| ''\)\.trim\(\) \|\| null/);
  assert.match(controller, /INSERT INTO appointment_vitals/);
  assert.match(migration, /CREATE TABLE IF NOT EXISTS appointment_vitals/);
  assert.match(migration, /respiratory_rate/);
  assert.match(migration, /queue\.manage/);
});


test('vitals pregnancy assessment renders without an undefined canEdit error', () => {
  const vitalsView = path.join(__dirname, '..', 'views', 'opd', 'vitals.ejs');
  const partial = fs.readFileSync(path.join(__dirname, '..', 'views', 'partials', 'pregnancy-assessment.ejs'), 'utf8');
  assert.match(partial, /typeof canEdit === 'undefined' \|\| canEdit !== false/);

  assert.doesNotThrow(() => {
    ejs.render(fs.readFileSync(vitalsView, 'utf8'), {
      csrfToken: 'test-token',
      visit: {
        id: 1,
        patient_name: 'Test Patient',
        health_id: '1234567890',
        token_number: 1,
        gender: 'female'
      },
      vitals: {},
      pregnancy: {},
      pregnancyCalculation: null
    }, { filename: vitalsView });
  });
});


test('doctor consultation persists Clinical Findings and defaults Rx duration to 7 days', () => {
  const view = fs.readFileSync(path.join(__dirname, '..', 'views', 'doctors', 'consultation.ejs'), 'utf8');
  const service = fs.readFileSync(path.join(__dirname, '..', 'services', 'consultationService.js'), 'utf8');
  const prescriptionService = fs.readFileSync(path.join(__dirname, '..', 'services', 'prescriptionService.js'), 'utf8');
  assert.match(view, /name="clinicalNotes"/);
  assert.match(view, /addFinding\(clinicalInput\.value, false\)/);
  assert.match(view, /const duration = item\.duration \|\| '7 days';/);
  assert.match(prescriptionService, /duration: durations\[i\] \|\| '7 days'/);
  assert.match(service, /clinical_notes = :notes/);
  assert.match(service, /notes: payload\.clinicalNotes \|\| null/);
});

test('doctor diagnostic selector renders checkbox list and custom add-test control', () => {
  const source = fs.readFileSync(path.join(__dirname, '..', 'public', 'js', 'doctor-diagnostic-tests.js'), 'utf8');
  assert.match(source, /advice\.closest\('\.col-md-6'\)/);
  assert.match(source, /diagnostic-test-check/);
  assert.match(source, /Add Test/);
  assert.match(source, /CBC \(Complete Blood Count\)/);
});


test('receptionist patient registration offers active referral providers with both name and code', () => {
  const controller = fs.readFileSync(path.join(__dirname, '..', 'controllers', 'patientController.js'), 'utf8');
  const view = fs.readFileSync(path.join(__dirname, '..', 'views', 'patients', 'new.ejs'), 'utf8');
  assert.match(controller, /SELECT id, provider_name, referral_code FROM referral_providers WHERE is_active = 1 ORDER BY provider_name/);
  assert.match(controller, /referralProviders/);
  assert.match(view, /name="referralProviderId"/);
  assert.match(view, /<%= r\.provider_name %> — <%= r\.referral_code %>/);
});


test('Agent OPD booking marks full slots red and prevents selecting them', () => {
  const view = fs.readFileSync(path.join(__dirname, '..', 'views', 'agent', 'opd-book.ejs'), 'utf8');
  assert.match(view, /s\.available!=null\?s\.available:\(Number\(s\.capacity\|\|1\)-Number\(s\.booked\|\|0\)\)/);
  assert.match(view, /full\?'btn-danger':'btn-outline-primary'/);
  assert.match(view, /full\?' disabled aria-disabled="true" title="Already booked"':''/);
  assert.match(view, /full\?' · Booked':''/);
  // Native disabled buttons cannot be activated; the disabled attribute is the guard.
});

test('OPD booking marks full slots red and prevents selecting them', () => {
  const view = fs.readFileSync(path.join(__dirname, '..', 'views', 'opd', 'book.ejs'), 'utf8');
  assert.match(view, /slot\.available != null/);
  assert.match(view, /btn-danger/);
  assert.match(view, /disabled aria-disabled="true" title="Already booked"/);
  assert.match(view, /if \(button\.disabled\) return/);
  const schedule = fs.readFileSync(path.join(__dirname, '..', 'services', 'scheduleService.js'), 'utf8');
  assert.match(schedule, /available: Math\.max\(0, capacity - bookedCount\)/);
});


test('doctor Rx editor uses readable frequencies and responsive medicine cards without horizontal table scrolling', () => {
  const view = fs.readFileSync(path.join(__dirname, '..', 'views', 'doctors', 'consultation.ejs'), 'utf8');
  assert.match(view, /\['1 time daily','1 time daily'\]/);
  assert.match(view, /\['2 times daily','2 times daily'\]/);
  assert.match(view, /\['3 times daily','3 times daily'\]/);
  assert.match(view, /\['4 times daily','4 times daily'\]/);
  assert.match(view, /\['As needed','As needed'\]/);
  assert.match(view, /rx-medication-card/);
  assert.match(view, /grid-template-columns:repeat\(4,minmax\(0,1fr\)\)/);
  assert.match(view, /min-height:44px;font-size:1rem/);
  assert.doesNotMatch(view, /table-responsive rx-editor-scroll/);
  assert.doesNotMatch(view, /const freq = \['OD','BD','TDS','QDS','SOS'\]/);
});

test('plain-language frequency prints correctly in English and Bengali', () => {
  const textUtil = require('../utils/prescriptionText');
  const twice = textUtil.describeItem({ medicine_form: 'Tablet', dosage: '1', frequency: '2 times daily', route: 'P/O', duration: '7 days', instructions: 'After food' });
  assert.match(twice.english, /twice daily/);
  assert.match(twice.bengali, /দিনে 02 বার/);
  const asNeeded = textUtil.describeItem({ medicine_form: 'Tablet', dosage: '1', frequency: 'As needed', route: 'P/O', duration: '7 days', instructions: 'After food' });
  assert.match(asNeeded.english, /as needed/);
  assert.match(asNeeded.bengali, /প্রয়োজনে/);
});

test('prescription save auto-registers medicine name and composition in medicine and pharmacy catalogues', () => {
  const service = fs.readFileSync(path.join(__dirname, '..', 'services', 'prescriptionService.js'), 'utf8');
  assert.match(service, /INSERT INTO medicines \(name, strength, composition, form, is_active\)/);
  assert.match(service, /WHERE name = :name AND \(composition <=> :composition\)/);
  assert.match(service, /INSERT INTO pharmacy_medicines/);
  assert.match(service, /branch_id, medicine_id, sku, name, generic_name, strength, dosage_form/);
  assert.match(service, /VALUES\s*\n\s*\(:branchId, :medicineId, :sku, :name, :composition, NULL, :form,\s*0, 0, 0, 0, 1, :createdBy\)/);
  assert.match(service, /0, 0, 0, 0, 1, :createdBy/);
  assert.match(service, /medicineId,\s*name,\s*composition,\s*medicineForm: form/);
});


test('only completing a doctor consultation prompts to print the latest prescription', () => {
  const controller = fs.readFileSync(path.join(__dirname, '..', 'controllers', 'doctorPortalController.js'), 'utf8');
  const view = fs.readFileSync(path.join(__dirname, '..', 'views', 'doctors', 'consultation.ejs'), 'utf8');
  assert.match(controller, /res\.redirect\(`\/doctor\/consultation\/\$\{req\.params\.visitId\}`\);/);
  assert.doesNotMatch(controller, /printPrescriptionId=\$\{encodeURIComponent\(result\.prescription\.id\)\}/);
  assert.match(controller, /SELECT id FROM prescriptions WHERE visit_id = :visitId AND is_current = 1/);
  assert.match(controller, /afterComplete=\$\{encodeURIComponent\(destination\)\}/);
  assert.match(view, /params\.get\('printPrescriptionId'\)/);
  assert.match(view, /Consultation completed successfully\. Would you like to print the latest prescription now\?/);
  assert.match(view, /const afterComplete = params\.get\('afterComplete'\)/);
  assert.match(view, /'\/prescriptions\/' \+ encodeURIComponent\(prescriptionId\) \+ '\/print'/);
  assert.match(view, /params\.delete\('printPrescriptionId'\)/);
});


test('doctor prescription print table and text use the larger readable A4 typography overrides', () => {
  const view = fs.readFileSync(path.join(__dirname, '..', 'views', 'print', 'prescription.ejs'), 'utf8');
  const css = fs.readFileSync(path.join(__dirname, '..', 'public', 'css', 'prescription-readability.css'), 'utf8');
  assert.match(view, /href="\/css\/prescription-readability\.css"/);
  assert.match(css, /\.prescription-one-page\s*\{[^}]*font-size:\s*14px/s);
  assert.match(css, /\.rx-compact-table th,[\s\S]*?\.rx-compact-table td\s*\{[^}]*font-size:\s*14px/s);
  assert.match(css, /\.rx-bengali-row td\s*\{[^}]*font-size:\s*14px/s);
  assert.match(css, /@media print/);
});


test('doctor prescription medicine suggestions show branch stock count and color-coded availability', () => {
  const controller = fs.readFileSync(path.join(__dirname, '..', 'controllers', 'doctorPortalController.js'), 'utf8');
  const view = fs.readFileSync(path.join(__dirname, '..', 'views', 'doctors', 'consultation.ejs'), 'utf8');
  assert.match(controller, /pharmacy_medicines pm/);
  assert.match(controller, /pb\.expiry_date >= CURDATE\(\)/);
  assert.match(controller, /pb\.quantity - COALESCE\(pb\.reserved_quantity, 0\)/);
  assert.match(controller, /pm\.branch_id = :branchId/);
  assert.match(controller, /AS available_stock/);
  assert.match(controller, /AS reorder_level/);
  assert.match(view, /rx-medicine-suggestions/);
  assert.match(view, /rx-medicine-option-composition/);
  assert.match(view, /available_stock/);
  assert.match(view, /Out of stock/);
  assert.match(view, /Low stock/);
  assert.match(view, /In stock/);
  assert.match(view, /rx-stock-out/);
  assert.match(view, /rx-stock-low/);
  assert.match(view, /rx-stock-good/);
  assert.match(view, /rx-stock-name-out/);
  assert.match(view, /rx-stock-name-low/);
  assert.match(view, /rx-stock-name-good/);
  assert.match(view, /applyMedicine\(row,medicine\)/);
  assert.match(view, /available/);
});


test('doctor medicine picker reuses the latest saved regimen and updates it as the doctor edits fields', () => {
  const controller = fs.readFileSync(path.join(__dirname, '..', 'controllers', 'doctorPortalController.js'), 'utf8');
  const view = fs.readFileSync(path.join(__dirname, '..', 'views', 'doctors', 'consultation.ejs'), 'utf8');
  assert.match(controller, /ROW_NUMBER\(\) OVER/);
  assert.match(controller, /PARTITION BY pi\.medicine_id/);
  assert.match(controller, /ORDER BY pr\.created_at DESC, pr\.id DESC, pi\.id DESC/);
  assert.match(controller, /previous_dosage/);
  assert.match(controller, /previous_frequency/);
  assert.match(controller, /previous_duration/);
  assert.match(controller, /previous_route/);
  assert.match(controller, /previous_quantity/);
  assert.match(controller, /previous_instructions/);
  assert.match(view, /regimenOverrides/);
  assert.match(view, /regimenForMedicine/);
  assert.match(view, /applyRegimen/);
  assert.match(view, /captureRegimen/);
  assert.match(view, /Updated in this prescription/);
  assert.match(view, /Previous prescription/);
  assert.match(view, /review before saving/);
});


test('printed Rx table shows branch stock indicators and larger Bengali instructions', () => {
  const service = fs.readFileSync(path.join(__dirname, '..', 'services', 'prescriptionService.js'), 'utf8');
  const view = fs.readFileSync(path.join(__dirname, '..', 'views', 'print', 'prescription.ejs'), 'utf8');
  const printCss = fs.readFileSync(path.join(__dirname, '..', 'public', 'css', 'print.css'), 'utf8');
  const readabilityCss = fs.readFileSync(path.join(__dirname, '..', 'public', 'css', 'prescription-readability.css'), 'utf8');
  assert.match(service, /COALESCE\(stock\.available_stock, 0\) AS available_stock/);
  assert.match(service, /pm\.branch_id = :branchId AND pm\.is_active = 1/);
  assert.match(service, /pb\.expiry_date >= CURDATE\(\)/);
  assert.match(view, /rx-med-stock-<%= stockStatus %>/);
  assert.doesNotMatch(view, /Out of stock|Low stock|In stock/);
  assert.doesNotMatch(view, /rx-print-stock/);
  assert.match(printCss, /\.rx-med-stock-out/);
  assert.match(printCss, /\.rx-med-stock-low/);
  assert.match(printCss, /\.rx-med-stock-good/);
  assert.doesNotMatch(printCss, /\.rx-print-stock/);
  assert.match(readabilityCss, /\.rx-bengali-row td\s*\{[^}]*font-size:\s*14px/s);
  assert.match(readabilityCss, /\.rx-bengali-row td\s*\{[^}]*font-size:\s*13\.5px/s);
});


test('printed prescription header includes patient address, referral attribution, BP, weight and date', () => {
  const service = fs.readFileSync(path.join(__dirname, '..', 'services', 'prescriptionService.js'), 'utf8');
  const view = fs.readFileSync(path.join(__dirname, '..', 'views', 'print', 'prescription.ejs'), 'utf8');
  assert.ok(service.includes("CONCAT_WS(', ', NULLIF(pa.address, '')"));
  assert.match(service, /COALESCE\(NULLIF\(a\.referral_code, ''\), NULLIF\(p\.referral_code, ''\)\) AS referral_code/);
  assert.match(service, /rp\.provider_name AS referral_provider_name/);
  assert.match(service, /LEFT JOIN referral_providers rp ON rp\.id = COALESCE\(a\.referral_provider_id, p\.referral_provider_id\)/);
  assert.match(view, /class="rx-patient-address"/);
  assert.match(view, /prescription\.referral_code/);
  assert.match(view, /prescription\.referral_provider_name/);
  assert.match(view, /prescription\.weight_kg/);
  assert.match(view, /prescription\.bp/);
  assert.match(view, /formatDateTime\(prescription\.created_at\)/);
});


test('suggested investigations render in the left prescription column', () => {
  const view = fs.readFileSync(path.join(__dirname, '..', 'views', 'print', 'prescription.ejs'), 'utf8');
  const leftStart = view.indexOf('<div class="rx-left">');
  const rightStart = view.indexOf('<div class="rx-right">');
  const investigations = view.indexOf('Suggested Investigations');
  assert.ok(leftStart >= 0 && rightStart > leftStart && investigations > leftStart && investigations < rightStart);
  assert.doesNotMatch(view.slice(rightStart), /Suggested Investigations/);
});

test('prescription patient header uses larger readable demographic typography', () => {
  const css = fs.readFileSync(path.join(__dirname, '..', 'public', 'css', 'prescription-readability.css'), 'utf8');
  assert.match(css, /\.rx-patient-bar\s*>\s*div\s*\{[^}]*font-size:\s*11\.5px/s);
  assert.match(css, /\.rx-patient-identity\s*>\s*strong\s*\{[^}]*font-size:\s*14px/s);
  const view = fs.readFileSync(path.join(__dirname, '..', 'views', 'print', 'prescription.ejs'), 'utf8');
  assert.match(view, /Age \/ Gender:<\/b> <%= patientAge %>/);
  assert.match(view, /replace\(\/\\byears\?\\b\/gi, 'Y'\)/);
  assert.match(view, /replace\(\/\\bmonths\?\\b\/gi, 'M'\)/);
  assert.match(view, /replace\(\/\\bdays\?\\b\/gi, 'D'\)/);
});

test('pharmacy bill prints in compact half-A4 A5 landscape format', () => {
  const view = fs.readFileSync(path.join(__dirname, '..', 'views', 'pharmacy', 'sale-detail.ejs'), 'utf8');
  assert.match(view, /@page\{size:A5 landscape;margin:6mm\}/);
  assert.match(view, /grid-template-columns:repeat\(4,minmax\(0,1fr\)\)/);
  assert.match(view, /\.pharmacy-bill-table th,.pharmacy-bill-table td\{font-size:6\.5px;padding:1\.5px 2px\}/);
  assert.match(view, /\.pharmacy-bill-signatures\{margin-top:10px/);
});


test('blank prescription letterhead modes use the same complete age, vitals and date sources as OPD prescriptions', () => {
  const service = fs.readFileSync(path.join(__dirname, '..', 'services', 'opdService.js'), 'utf8');
  const view = fs.readFileSync(path.join(__dirname, '..', 'views', 'print', 'blank-prescription.ejs'), 'utf8');
  const css = fs.readFileSync(path.join(__dirname, '..', 'public', 'css', 'print.css'), 'utf8');
  assert.match(service, /DATE_FORMAT\(p\.dob, '%Y-%m-%d'\) AS patient_dob/);
  assert.match(service, /formatPatientAge\([\s\S]*?appt\.patient_dob,[\s\S]*?appt\.appointment_date/);
  assert.match(service, /COALESCE\(av\.bp, vt\.bp\) AS bp/);
  assert.match(service, /COALESCE\(av\.weight_kg, vt\.weight_kg\) AS weight_kg/);
  assert.match(service, /LEFT JOIN appointment_vitals av ON av\.visit_id = v\.id/);
  assert.match(service, /LEFT JOIN opd_consultations c ON c\.visit_id = v\.id/);
  assert.match(service, /LEFT JOIN vitals vt ON vt\.consultation_id = c\.id/);
  assert.match(service, /COALESCE\(NULLIF\(a\.referral_code, ''\), NULLIF\(p\.referral_code, ''\),[\s\S]*?rp\.referral_code[\s\S]*?patient_rp\.referral_code/);
  assert.match(view, /appointment\.patient_address/);
  assert.match(view, /appointment\.referral_code/);
  assert.match(view, /appointment\.referral_provider_name/);
  assert.match(view, /appointment\.weight_kg/);
  assert.match(view, /appointment\.bp/);
  assert.match(view, /formatDate\(appointment\.appointment_date\)/);
  assert.match(view, /appointment\.slot_time/);
  assert.match(view, /patientAge/);
  assert.match(view, /replace\(\/\\byears\?\\b\/gi, 'Y'\)/);
  assert.match(view, /replace\(\/\\bmonths\?\\b\/gi, 'M'\)/);
  assert.match(view, /replace\(\/\\bdays\?\\b\/gi, 'D'\)/);
  assert.match(view, /mode === 'full'/);
  assert.match(view, /blank-prescription-preprinted-space/);
  assert.match(css, /\.blank-prescription-visit-meta/);
});


test('doctors can be assigned to multiple departments and booking enforces the selected assignment', () => {
  const migration = fs.readFileSync(path.join(__dirname, '..', 'database', 'migrations', '1023_doctor_multiple_departments.sql'), 'utf8');
  const service = fs.readFileSync(path.join(__dirname, '..', 'services', 'doctorService.js'), 'utf8');
  const opd = fs.readFileSync(path.join(__dirname, '..', 'services', 'opdService.js'), 'utf8');
  const createView = fs.readFileSync(path.join(__dirname, '..', 'views', 'doctors', 'new.ejs'), 'utf8');
  const profileView = fs.readFileSync(path.join(__dirname, '..', 'views', 'doctors', 'view.ejs'), 'utf8');
  assert.match(migration, /CREATE TABLE IF NOT EXISTS doctor_departments/);
  assert.match(migration, /INSERT INTO doctor_departments[\s\S]*?SELECT d\.id, d\.department_id/);
  assert.match(service, /normalizeAndValidateDepartmentIds/);
  assert.match(service, /replaceDoctorDepartments/);
  assert.match(service, /EXISTS \([\s\S]*?doctor_departments/);
  assert.match(createView, /type="checkbox" name="departmentIds"/);
  assert.match(profileView, /type="checkbox" name="departmentIds"/);
  assert.match(createView, /Tick every department/);
  assert.match(profileView, /Untick a department to remove the assignment/);
  assert.match(createView, /type="hidden" name="departmentIds" value=""/);
  assert.match(profileView, /type="hidden" name="departmentIds" value=""/);
  assert.match(opd, /SELECT doctor_id FROM doctor_departments WHERE doctor_id=:doctorId AND department_id=:departmentId/);
});

test('doctor templates compile with multi-department selectors', () => {
  for (const relative of ['views/doctors/new.ejs', 'views/doctors/view.ejs']) {
    const file = path.join(__dirname, '..', relative);
    assert.doesNotThrow(() => ejs.compile(fs.readFileSync(file, 'utf8'), { filename: file }), relative);
  }
});
