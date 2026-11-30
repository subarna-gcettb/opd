const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');

function read(file) {
  return fs.readFileSync(path.join(__dirname, '..', file), 'utf8');
}

test('pharmacy POS exposes current-branch RX lookup and stock alert actions', () => {
  const routes = read('routes/pharmacyRoutes.js');
  assert.match(routes, /\/prescriptions\/lookup/);
  assert.match(routes, /stock-requests\/\:id\/acknowledge/);
});

test('RX lookup only resolves current prescriptions from the signed-in branch', () => {
  const service = read('services/pharmacyRxService.js');
  assert.match(service, /pr\.is_current = 1/);
  assert.match(service, /v\.branch_id = :branchId/);
  assert.match(service, /reserved_quantity/);
  assert.match(service, /expiry_date >= CURDATE\(\)/);
  assert.match(service, /ORDER BY expiry_date ASC, id ASC/);
});

test('completed prescription suggestions have a dedicated page separate from POS billing', () => {
  const service = read('services/pharmacyRxService.js');
  const routes = read('routes/pharmacyRoutes.js');
  const controller = read('controllers/pharmacyController.js');
  const sidebar = read('views/partials/sidebar.ejs');
  const pos = read('views/pharmacy/new-sale.ejs');
  const page = read('views/pharmacy/prescription-suggestions.ejs');
  assert.match(service, /v\.status = 'COMPLETED'/);
  assert.match(service, /s\.prescription_id = pr\.id/);
  assert.match(routes, /prescriptions\/suggestions/);
  assert.match(controller, /prescriptionSuggestions/);
  assert.match(sidebar, /Prescription Suggestions/);
  assert.doesNotMatch(pos, /Ready for Pharmacy Billing|rx-suggestion/);
  assert.match(pos, /new URLSearchParams\(window\.location\.search\)/);
  assert.match(page, /Create Bill/);
});

test('completing a consultation creates pharmacy stock alerts for unavailable prescribed medicines', () => {
  const controller = read('controllers/doctorPortalController.js');
  const service = read('services/pharmacyRxService.js');
  assert.match(controller, /createOutOfStockAlertsForPrescription/);
  assert.match(service, /INSERT INTO pharmacy_stock_requests/);
  assert.match(service, /if \(available > 0\) continue/);
  assert.match(read('views/pharmacy/dashboard.ejs'), /Doctor Prescription — Stock Required/);
});

test('pharmacy sale validates prescription ownership and prevents duplicate Rx billing', () => {
  const service = read('services/pharmacyService.js');
  assert.match(service, /A pharmacy bill has already been generated for this prescription/);
  assert.match(service, /prescription_item_id/);
  assert.match(service, /reserved_quantity/);
});

test('pharmacy POS can load RX medicines and review unavailable items before payment', () => {
  const view = read('views/pharmacy/new-sale.ejs');
  assert.match(view, /Scan \/ Enter RX Number/);
  assert.match(view, /\/pharmacy\/prescriptions\/lookup/);
  assert.match(view, /Medicines requiring pharmacy attention/);
  assert.match(view, /Generate Bill & Update Stock/);
  assert.match(view, /quantityNeedsReview/);
});

test('pharmacy Rx billing migration adds stock alerts and prescription item linkage', () => {
  const migration = read('database/migrations/1015_pharmacy_rx_billing_and_stock_alerts.sql');
  assert.match(migration, /CREATE TABLE IF NOT EXISTS pharmacy_stock_requests/);
  assert.match(migration, /prescription_item_id/);
  assert.match(migration, /FOREIGN KEY \(prescription_item_id\) REFERENCES prescription_items/);
});
