-- Pharmacy workflow expansion: pack/loose selling, traceable returns and medicine metadata.
ALTER TABLE pharmacy_medicines
  ADD COLUMN composition VARCHAR(500) NULL AFTER generic_name,
  ADD COLUMN units_per_pack DECIMAL(12,3) NOT NULL DEFAULT 1 AFTER pack_size,
  ADD COLUMN loose_unit_name VARCHAR(30) NOT NULL DEFAULT 'Unit' AFTER units_per_pack,
  ADD COLUMN pack_unit_name VARCHAR(30) NOT NULL DEFAULT 'Pack' AFTER loose_unit_name,
  ADD COLUMN company_scheme_buy_qty DECIMAL(12,3) NOT NULL DEFAULT 0 AFTER prescription_required,
  ADD COLUMN company_scheme_free_qty DECIMAL(12,3) NOT NULL DEFAULT 0 AFTER company_scheme_buy_qty,
  ADD COLUMN company_discount_percent DECIMAL(5,2) NOT NULL DEFAULT 0 AFTER company_scheme_free_qty;

ALTER TABLE pharmacy_sales ADD COLUMN doctor_name_snapshot VARCHAR(180) NULL AFTER customer_mobile;
ALTER TABLE pharmacy_sale_items
  ADD COLUMN unit_type ENUM('LOOSE','PACK') NOT NULL DEFAULT 'LOOSE' AFTER quantity,
  ADD COLUMN units_per_sale DECIMAL(12,3) NOT NULL DEFAULT 1 AFTER unit_type,
  ADD COLUMN quantity_base_units DECIMAL(12,3) NOT NULL DEFAULT 0 AFTER units_per_sale,
  ADD COLUMN composition_snapshot VARCHAR(500) NULL AFTER medicine_name_snapshot,
  ADD COLUMN dosage_form_snapshot VARCHAR(60) NULL AFTER composition_snapshot,
  ADD COLUMN hsn_code_snapshot VARCHAR(20) NULL AFTER dosage_form_snapshot;
ALTER TABLE pharmacy_purchase_items
  ADD COLUMN company_discount_percent_snapshot DECIMAL(5,2) NOT NULL DEFAULT 0 AFTER free_quantity,
  ADD COLUMN company_discount_amount DECIMAL(12,2) NOT NULL DEFAULT 0 AFTER company_discount_percent_snapshot,
  ADD COLUMN quantity_base_units DECIMAL(12,3) NOT NULL DEFAULT 0 AFTER quantity,
  ADD COLUMN units_per_pack_snapshot DECIMAL(12,3) NOT NULL DEFAULT 1 AFTER quantity_base_units;

CREATE TABLE IF NOT EXISTS pharmacy_sale_returns (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  branch_id INT UNSIGNED NOT NULL,
  return_number VARCHAR(30) NOT NULL UNIQUE,
  sale_id BIGINT UNSIGNED NOT NULL,
  return_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  reason VARCHAR(255) NOT NULL,
  refund_amount DECIMAL(12,2) NOT NULL DEFAULT 0,
  refund_method ENUM('CASH','UPI','CARD','CREDIT_NOTE') NOT NULL DEFAULT 'CREDIT_NOTE',
  status ENUM('POSTED','CANCELLED') NOT NULL DEFAULT 'POSTED',
  created_by INT UNSIGNED NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_pharmacy_sale_return_branch FOREIGN KEY(branch_id) REFERENCES branches(id),
  CONSTRAINT fk_pharmacy_sale_return_sale FOREIGN KEY(sale_id) REFERENCES pharmacy_sales(id),
  CONSTRAINT fk_pharmacy_sale_return_user FOREIGN KEY(created_by) REFERENCES users(id),
  INDEX idx_pharmacy_sale_return_sale(sale_id, status)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS pharmacy_sale_return_items (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  return_id BIGINT UNSIGNED NOT NULL,
  sale_item_id BIGINT UNSIGNED NOT NULL,
  medicine_id INT UNSIGNED NOT NULL,
  batch_id INT UNSIGNED NOT NULL,
  quantity DECIMAL(12,3) NOT NULL,
  quantity_base_units DECIMAL(12,3) NOT NULL,
  unit_price DECIMAL(12,2) NOT NULL,
  refund_amount DECIMAL(12,2) NOT NULL,
  restock TINYINT(1) NOT NULL DEFAULT 1,
  CONSTRAINT fk_pharmacy_sale_return_item_return FOREIGN KEY(return_id) REFERENCES pharmacy_sale_returns(id),
  CONSTRAINT fk_pharmacy_sale_return_item_sale_item FOREIGN KEY(sale_item_id) REFERENCES pharmacy_sale_items(id),
  CONSTRAINT fk_pharmacy_sale_return_item_medicine FOREIGN KEY(medicine_id) REFERENCES pharmacy_medicines(id),
  CONSTRAINT fk_pharmacy_sale_return_item_batch FOREIGN KEY(batch_id) REFERENCES pharmacy_batches(id),
  INDEX idx_pharmacy_sale_return_item_sale(sale_item_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS pharmacy_purchase_returns (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  branch_id INT UNSIGNED NOT NULL,
  return_number VARCHAR(30) NOT NULL UNIQUE,
  purchase_id BIGINT UNSIGNED NOT NULL,
  supplier_id INT UNSIGNED NOT NULL,
  return_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  reason VARCHAR(255) NOT NULL,
  amount DECIMAL(12,2) NOT NULL DEFAULT 0,
  status ENUM('POSTED','CANCELLED') NOT NULL DEFAULT 'POSTED',
  created_by INT UNSIGNED NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_pharmacy_purchase_return_branch FOREIGN KEY(branch_id) REFERENCES branches(id),
  CONSTRAINT fk_pharmacy_purchase_return_purchase FOREIGN KEY(purchase_id) REFERENCES pharmacy_purchases(id),
  CONSTRAINT fk_pharmacy_purchase_return_supplier FOREIGN KEY(supplier_id) REFERENCES pharmacy_suppliers(id),
  CONSTRAINT fk_pharmacy_purchase_return_user FOREIGN KEY(created_by) REFERENCES users(id),
  INDEX idx_pharmacy_purchase_return_purchase(purchase_id, status)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS pharmacy_purchase_return_items (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  return_id BIGINT UNSIGNED NOT NULL,
  purchase_item_id BIGINT UNSIGNED NOT NULL,
  medicine_id INT UNSIGNED NOT NULL,
  batch_id INT UNSIGNED NOT NULL,
  quantity DECIMAL(12,3) NOT NULL,
  quantity_base_units DECIMAL(12,3) NOT NULL,
  purchase_rate DECIMAL(12,2) NOT NULL,
  amount DECIMAL(12,2) NOT NULL,
  CONSTRAINT fk_pharmacy_purchase_return_item_return FOREIGN KEY(return_id) REFERENCES pharmacy_purchase_returns(id),
  CONSTRAINT fk_pharmacy_purchase_return_item_purchase_item FOREIGN KEY(purchase_item_id) REFERENCES pharmacy_purchase_items(id),
  CONSTRAINT fk_pharmacy_purchase_return_item_medicine FOREIGN KEY(medicine_id) REFERENCES pharmacy_medicines(id),
  CONSTRAINT fk_pharmacy_purchase_return_item_batch FOREIGN KEY(batch_id) REFERENCES pharmacy_batches(id),
  INDEX idx_pharmacy_purchase_return_item_purchase(purchase_item_id)
) ENGINE=InnoDB;
