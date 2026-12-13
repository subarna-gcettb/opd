const importer = require('../services/pharmacyStockImportService');
const fs = require('fs');
const path = require('path');
const { pool } = require('../config/database');
const AppError = require('../utils/AppError');

async function page(req, res, next) {
  try {
    const [imports] = await pool.execute(
      'SELECT id,source_name,report_date,row_count,created_count,updated_count,created_at FROM pharmacy_stock_imports WHERE branch_id=:branch ORDER BY id DESC LIMIT 20',
      { branch: req.user.branch_id }
    );
    const defaultCsvPath = path.join(__dirname, '../public/downloads/near-expiry-stock-2026-11-26.csv');
    const csv = fs.existsSync(defaultCsvPath) ? fs.readFileSync(defaultCsvPath, 'utf8') : '';
    res.render('pharmacy/stock-import', { title: 'Opening Stock Import', imports, csv, preview: null, sourceName: 'M/S CHHAYABITHI PHARMACY — Near Expiry Stock 26/11/2026', reportDate: '2026-11-26' });
  } catch (err) { next(err); }
}

async function preview(req, res, next) {
  try {
    const csv = String(req.body.csvData || '');
    const result = await importer.preview(csv, req.user.id);
    const [imports] = await pool.execute(
      'SELECT id,source_name,report_date,row_count,created_count,updated_count,created_at FROM pharmacy_stock_imports WHERE branch_id=:branch ORDER BY id DESC LIMIT 20',
      { branch: req.user.branch_id }
    );
    res.render('pharmacy/stock-import', { title: 'Opening Stock Import', imports, csv, preview: result, sourceName: req.body.sourceName || 'Stock report', reportDate: req.body.reportDate || '' });
  } catch (err) {
    if (err instanceof AppError) {
      req.flash('errors', [{ message: err.message }]);
      return res.redirect('/pharmacy/stock-import');
    }
    next(err);
  }
}

async function commit(req, res, next) {
  try {
    const result = await importer.commit(String(req.body.csvData || ''), req.body.sourceName, req.body.reportDate, req.user.id);
    req.flash('success', result.duplicate ? 'This exact stock file was already imported. No stock was changed.' : 'Opening stock imported: ' + result.imported + ' batches (' + result.created + ' new, ' + result.updated + ' updated).');
    res.redirect('/pharmacy/stock-import');
  } catch (err) {
    if (err instanceof AppError) {
      req.flash('errors', [{ message: err.message }]);
      return res.redirect('/pharmacy/stock-import');
    }
    next(err);
  }
}

module.exports = { page, preview, commit };