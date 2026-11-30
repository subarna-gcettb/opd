-- Pharmacy prescription billing, dispense linkage and doctor-to-pharmacy stock alerts.
ALTER TABLE pharmacy_sale_items
  ADD COLUMN prescription_item_id INT UNSIGNED NULL AFTER medicine_id,
  ADD CONSTRAINT fk_pharmacy_sale_item_prescription_item
    FOREIGN KEY (prescription_item_id) REFERENCES prescription_items(id) ON DELETE SET NULL,
  ADD INDEX idx_pharmacy_sale_item_prescription (prescription_item_id);

ALTER TABLE pharmacy_sales ADD INDEX idx_pharmacy_sales_prescription (prescription_id);

CREATE TABLE IF NOT EXISTS pharmacy_stock_requests (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  branch_id INT UNSIGNED NOT NULL,
  prescription_id INT UNSIGNED NOT NULL,
  prescription_item_id INT UNSIGNED NOT NULL,
  patient_id INT UNSIGNED NOT NULL,
  medicine_id INT UNSIGNED NOT NULL,
  medicine_name_snapshot VARCHAR(180) NOT NULL,
  composition_snapshot VARCHAR(500) NULL,
  requested_quantity VARCHAR(30) NULL,
  available_quantity DECIMAL(12,3) NOT NULL DEFAULT 0,
  status ENUM('OPEN','ACKNOWLEDGED','FULFILLED') NOT NULL DEFAULT 'OPEN',
  created_by INT UNSIGNED NOT NULL,
  acknowledged_by INT UNSIGNED NULL,
  acknowledged_at DATETIME NULL,
  fulfilled_at DATETIME NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_pharmacy_stock_req_branch FOREIGN KEY (branch_id) REFERENCES branches(id),
  CONSTRAINT fk_pharmacy_stock_req_prescription FOREIGN KEY (prescription_id) REFERENCES prescriptions(id),
  CONSTRAINT fk_pharmacy_stock_req_item FOREIGN KEY (prescription_item_id) REFERENCES prescription_items(id),
  CONSTRAINT fk_pharmacy_stock_req_patient FOREIGN KEY (patient_id) REFERENCES patients(id),
  CONSTRAINT fk_pharmacy_stock_req_medicine FOREIGN KEY (medicine_id) REFERENCES medicines(id),
  CONSTRAINT fk_pharmacy_stock_req_creator FOREIGN KEY (created_by) REFERENCES users(id),
  CONSTRAINT fk_pharmacy_stock_req_ack FOREIGN KEY (acknowledged_by) REFERENCES users(id),
  UNIQUE KEY uk_pharmacy_stock_req_item (prescription_item_id),
  INDEX idx_pharmacy_stock_req_branch_status (branch_id, status, created_at)
) ENGINE=InnoDB;
