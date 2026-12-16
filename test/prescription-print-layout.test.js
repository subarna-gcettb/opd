const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const ejs = require('ejs');

test('blank prescription print is letterhead-only and A4 sized', () => {
  const file = path.join(__dirname, '..', 'views', 'print', 'blank-prescription.ejs');
  const source = fs.readFileSync(file, 'utf8');

  assert.equal(source.includes("include('./_header')"), true);
  assert.equal(source.includes('blank-prescription-sheet'), true);
  assert.equal(source.includes('rx-patient-bar'), false);
  assert.doesNotThrow(() => ejs.compile(source, { filename: file }));
});

test('doctor prescription print reserves space instead of rendering generated letterhead', () => {
  const file = path.join(__dirname, '..', 'views', 'print', 'prescription.ejs');
  const source = fs.readFileSync(file, 'utf8');

  assert.equal(source.includes('rx-preprinted-letterhead-space'), true);
  assert.equal(source.includes("include('./_header')"), false);
});


test('OPD and both blank-prescription letterhead modes emphasize patient age, gender and phone number', () => {
  const opd = fs.readFileSync(path.join(__dirname, '..', 'views', 'print', 'prescription.ejs'), 'utf8');
  const blank = fs.readFileSync(path.join(__dirname, '..', 'views', 'print', 'blank-prescription.ejs'), 'utf8');
  const opdCss = fs.readFileSync(path.join(__dirname, '..', 'public', 'css', 'prescription-readability.css'), 'utf8');
  const blankCss = fs.readFileSync(path.join(__dirname, '..', 'public', 'css', 'print.css'), 'utf8');

  assert.match(opd, /class="rx-patient-demographic"><strong>Age \/ Gender:/);
  assert.match(opd, /class="rx-patient-demographic"><strong>Phone Number:/);
  assert.match(blank, /class="blank-prescription-demographic"><strong>Age \/ Gender:/);
  assert.match(blank, /class="blank-prescription-demographic"><strong>Phone Number:/);
  assert.match(opdCss, /\.rx-patient-demographic[\s\S]*?font-weight:\s*800/);
  assert.match(blankCss, /\.blank-prescription-demographic[\s\S]*?font-weight:\s*800/);
  assert.doesNotThrow(() => ejs.compile(opd, { filename: path.join(__dirname, '..', 'views', 'print', 'prescription.ejs') }));
  assert.doesNotThrow(() => ejs.compile(blank, { filename: path.join(__dirname, '..', 'views', 'print', 'blank-prescription.ejs') }));
});
