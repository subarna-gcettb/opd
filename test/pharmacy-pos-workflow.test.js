const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');
const ejs = require('ejs');

const root = path.join(__dirname, '..');
function read(file) { return fs.readFileSync(path.join(root, file), 'utf8'); }

test('pharmacy pack and loose unit schema stores HSN, composition and scheme metadata', () => {
  const sql = read('database/migrations/1016_pharmacy_pos_units_returns.sql');
  for (const token of ['composition VARCHAR(500)', 'units_per_pack', 'loose_unit_name', 'pack_unit_name',
    'company_scheme_buy_qty', 'company_scheme_free_qty', 'company_discount_percent',
    'doctor_name_snapshot', 'quantity_base_units', 'pharmacy_sale_returns', 'pharmacy_purchase_returns']) {
    assert.ok(sql.includes(token), 'missing migration field/table: ' + token);
  }
});

test('pharmacy POS supports patient lookup, medicine-first batch lookup and counter billing', () => {
  const view = read('views/pharmacy/new-sale.ejs');
  const routes = read('routes/pharmacyRoutes.js');
  const service = read('services/pharmacyService.js');
  assert.match(view, /patientSearch/);
  assert.match(view, /lookup\/medicines/);
  assert.match(view, /Select batch/);
  assert.match(view, /unitType/);
  assert.match(view, /doctorName/);
  assert.match(routes, /lookup\/patients/);
  assert.match(routes, /lookup\/medicines/);
  assert.match(service, /doctor_name_snapshot/);
  assert.match(service, /quantity_base_units/);
  assert.match(service, /units_per_pack/);
});

test('medicine master exposes composition, HSN, editable identifiers and activation controls', () => {
  const view = read('views/pharmacy/inventory.ejs');
  const service = read('services/pharmacyWorkflowService.js');
  assert.match(view, /name="composition"/);
  assert.match(view, /name="hsnCode"/);
  assert.match(view, /name="sku"/);
  assert.match(view, /deactivate/);
  assert.match(view, /activate/);
  assert.match(service, /UPDATE pharmacy_medicines/);
  assert.match(service, /setMedicineActive/);
});

test('return workflows are branch-scoped and enforce unreturned quantities', () => {
  const service = read('services/pharmacyWorkflowService.js');
  assert.match(service, /Return quantity exceeds the unreturned sold quantity/);
  assert.match(service, /Cannot return stock that is sold, reserved or otherwise unavailable in this batch/);
  assert.match(service, /SALE_RETURN/);
  assert.match(service, /PURCHASE_RETURN/);
  assert.match(service, /WHERE id=:id AND branch_id=:b/);
});

test('changed pharmacy EJS templates compile and inline scripts parse', () => {
  for (const file of ['views/pharmacy/new-sale.ejs', 'views/pharmacy/inventory.ejs',
    'views/pharmacy/sale-detail.ejs', 'views/pharmacy/purchase.ejs',
    'views/pharmacy/purchases.ejs', 'views/pharmacy/purchase-detail.ejs']) {
    const source = read(file);
    assert.doesNotThrow(() => ejs.compile(source), file + ' EJS compile');
    if (file !== 'views/pharmacy/purchase.ejs') {
      for (const match of source.matchAll(/<script>([\s\S]*?)<\/script>/g)) {
        assert.doesNotThrow(() => new vm.Script(match[1]), file + ' inline JS parse');
      }
    }
  }
});
