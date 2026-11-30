const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const vm = require('node:vm');

const view = fs.readFileSync(require.resolve('../views/patients/new.ejs'), 'utf8');
const scriptMatch = view.match(/<script>([\s\S]*?)<\/script>/);
assert.ok(scriptMatch, 'patient registration view should contain the age calculator');

function runAgeCalculator(dobValue) {
  const elements = {
    patientDob: { value: dobValue, listeners: {}, addEventListener(name, callback) { this.listeners[name] = callback; } },
    patientAgeDisplay: { value: '' },
    patientAgeYears: { value: '' }
  };
  class FixedDate extends Date {
    constructor(...args) {
      super(...(args.length ? args : ['2026-11-30T12:00:00']));
    }
  }
  vm.runInNewContext(scriptMatch[1], {
    document: { getElementById: (id) => elements[id] || null },
    Date: FixedDate,
    Math
  });
  return { display: elements.patientAgeDisplay.value, years: elements.patientAgeYears.value };
}

test('patient registration displays age in years, months and days', () => {
  assert.deepEqual(runAgeCalculator('1990-04-15'), {
    display: '36 years, 7 months, 15 days',
    years: 36
  });
});

test('patient registration calculates age under one year', () => {
  assert.deepEqual(runAgeCalculator('2026-11-29'), {
    display: '0 years, 0 months, 1 days',
    years: 0
  });
});

test('patient registration clears age for a future DOB', () => {
  assert.deepEqual(runAgeCalculator('2026-12-01'), { display: '', years: '' });
});
