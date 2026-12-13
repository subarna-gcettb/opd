CREATE TABLE IF NOT EXISTS pharmacy_stock_imports (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  branch_id INT UNSIGNED NOT NULL,
  source_name VARCHAR(180) NOT NULL,
  source_hash CHAR(64) NOT NULL,
  report_date DATE NULL,
  row_count INT UNSIGNED NOT NULL DEFAULT 0,
  created_count INT UNSIGNED NOT NULL DEFAULT 0,
  updated_count INT UNSIGNED NOT NULL DEFAULT 0,
  created_by INT UNSIGNED NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_pharmacy_stock_import_hash (branch_id, source_hash),
  CONSTRAINT fk_pharmacy_stock_import_branch FOREIGN KEY (branch_id) REFERENCES branches(id),
  CONSTRAINT fk_pharmacy_stock_import_user FOREIGN KEY (created_by) REFERENCES users(id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS pharmacy_stock_import_items (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  import_id BIGINT UNSIGNED NOT NULL,
  medicine_id INT UNSIGNED NOT NULL,
  batch_id INT UNSIGNED NOT NULL,
  medicine_name_snapshot VARCHAR(180) NOT NULL,
  batch_number_snapshot VARCHAR(80) NOT NULL,
  expiry_date_snapshot DATE NOT NULL,
  old_quantity DECIMAL(12,3) NOT NULL,
  imported_quantity DECIMAL(12,3) NOT NULL,
  report_quantity DECIMAL(12,3) NOT NULL,
  units_per_pack_snapshot DECIMAL(12,3) NOT NULL DEFAULT 1,
  quantity_delta DECIMAL(12,3) NOT NULL,
  mrp_snapshot DECIMAL(12,2) NOT NULL DEFAULT 0,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_pharmacy_stock_import_item_import FOREIGN KEY (import_id) REFERENCES pharmacy_stock_imports(id) ON DELETE CASCADE,
  CONSTRAINT fk_pharmacy_stock_import_item_medicine FOREIGN KEY (medicine_id) REFERENCES pharmacy_medicines(id),
  CONSTRAINT fk_pharmacy_stock_import_item_batch FOREIGN KEY (batch_id) REFERENCES pharmacy_batches(id),
  INDEX idx_pharmacy_stock_import_item_batch (batch_id)
) ENGINE=InnoDB;