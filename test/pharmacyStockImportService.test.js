const test = require('node:test');
const assert = require('node:assert/strict');
const { parseCsv } = require('../services/pharmacyStockImportService');

test('parses signed and fractional pharmacy quantities and ignores extra report columns', () => {
  const csv = '\uFEFFmedicine_name,packing_shelf,batch_number,mrp,quantity,expiry_date,report_value\n"MEDICINE, PLUS",10 TAB,B-001,125.50,-1.005,2027-01-31,-50.00\n';
  const rows = parseCsv(csv);
  assert.equal(rows.length, 1);
  assert.equal(rows[0].medicineName, 'MEDICINE, PLUS');
  assert.equal(rows[0].batchNumber, 'B-001');
  assert.equal(rows[0].quantity, -1.005);
  assert.equal(rows[0].expiryDate, '2027-01-31');
});

test('rejects duplicate medicine and batch rows', () => {
  const csv = 'medicine_name,batch_number,expiry_date,mrp,quantity\nMED A,B-1,2027-01-31,10,1\nMED A,B-1,2027-01-31,10,2\n';
  assert.throws(() => parseCsv(csv), /Duplicate medicine\/batch/);
});

test('rejects quantities with more than three decimal places', () => {
  const csv = 'medicine_name,batch_number,expiry_date,mrp,quantity\nMED A,B-1,2027-01-31,10,1.0001\n';
  assert.throws(() => parseCsv(csv), /invalid MRP or quantity/);
});
