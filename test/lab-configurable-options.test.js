'use strict';
const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const { evaluateFormula } = require('../utils/labFormula');

test('laboratory formulas support parameter codes, arithmetic and parentheses', () => {
  assert.equal(evaluateFormula('(TC-HDL)-TG/5', { TC: 220, HDL: 50, TG: 150 }), 140);
  assert.equal(evaluateFormula('HB * 3 + 2', { HB: 14 }), 44);
});

test('laboratory formula parser rejects missing values and division by zero', () => {
  assert.throws(() => evaluateFormula('A+B', { A: 1 }), /Missing numeric value/);
  assert.throws(() => evaluateFormula('A/0', { A: 5 }), /Division by zero/);
  assert.throws(() => evaluateFormula('process.exit(1)', {}), /Unsupported character/);
});

test('LIS configuration provides branch-scoped specimen, methodology and category creation', () => {
  const root = path.join(__dirname, '..');
  const migration = fs.readFileSync(path.join(root, 'database/migrations/1021_lab_specimen_methodology_catalogues.sql'), 'utf8');
  const routes = fs.readFileSync(path.join(root, 'routes/labRoutes.js'), 'utf8');
  const controller = fs.readFileSync(path.join(root, 'controllers/labController.js'), 'utf8');
  const form = fs.readFileSync(path.join(root, 'views/lab/test-form.ejs'), 'utf8');

  assert.match(migration, /CREATE TABLE IF NOT EXISTS lab_specimen_types/);
  assert.match(migration, /CREATE TABLE IF NOT EXISTS lab_methodologies/);
  assert.match(migration, /'Serum'[\s\S]*'EDTA Blood'[\s\S]*'Urine'/);
  assert.match(routes, /router\.post\('\/tests\/options\/:kind',requirePermission\('lab\.manage'\)/);
  assert.match(controller, /function createTestOption/);
  assert.match(controller, /WHERE branch_id=:branchId/);
  assert.match(form, /specimenDropZone/);
  assert.match(form, /addCategory/);
  assert.match(form, /addMethod/);
});

test('formula-based result fields are calculated by the server rather than manually overwritten', () => {
  const root = path.join(__dirname, '..');
  const service = fs.readFileSync(path.join(root, 'services/labService.js'), 'utf8');
  const form = fs.readFileSync(path.join(root, 'views/lab/result-form.ejs'), 'utf8');
  assert.match(service, /evaluateFormula\(p\.formula_expression,byCode\)/);
  assert.match(form, /Auto-calculated/);
  assert.match(form, /p\.formula_expression/);
});
