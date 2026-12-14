-- 1022: Configurable report-format sheets for every laboratory/diagnostic test.
-- Clinical parameters, units, reference intervals, calculations and interpretations are not inferred.
CREATE TABLE IF NOT EXISTS lab_report_templates (
 id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 test_id INT UNSIGNED NOT NULL,
 layout_type ENUM('PARAMETER_TABLE','URINE','CULTURE','COAGULATION','HORMONE','SEROLOGY','MICROSCOPY','NARRATIVE','IMAGING','ECG') NOT NULL DEFAULT 'PARAMETER_TABLE',
 report_title VARCHAR(180) NULL,
 section_heading VARCHAR(180) NULL,
 section_note TEXT NULL,
 sections_json JSON NULL,
 approval_status ENUM('DRAFT','PENDING_REVIEW','APPROVED') NOT NULL DEFAULT 'DRAFT',
 approved_by INT UNSIGNED NULL,
 approved_at DATETIME NULL,
 created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
 CONSTRAINT fk_lab_report_template_test FOREIGN KEY (test_id) REFERENCES lab_tests(id) ON DELETE CASCADE,
 CONSTRAINT fk_lab_report_template_approver FOREIGN KEY (approved_by) REFERENCES users(id) ON DELETE SET NULL,
 UNIQUE KEY uk_lab_report_template_test (test_id),
 INDEX idx_lab_report_template_status (approval_status)
) ENGINE=InnoDB;

INSERT INTO lab_report_templates (test_id,layout_type,report_title,approval_status)
SELECT t.id, CASE
 WHEN t.test_type='ECG' THEN 'ECG'
 WHEN t.test_type IN ('USG','RADIOLOGY','CARDIOLOGY') THEN 'IMAGING'
 WHEN LOWER(t.name) REGEXP 'urine|urinalysis' THEN 'URINE'
 WHEN LOWER(t.name) REGEXP 'culture|sensitivity|c/s' THEN 'CULTURE'
 WHEN LOWER(t.name) REGEXP 'coag|aptt|pt[ /-]|inr|clotting|bleeding|prothrombin|d.?dimer' THEN 'COAGULATION'
 WHEN LOWER(t.name) REGEXP 't3|t4|tsh|thyroid|hormone|prolactin|testosterone|estradiol|fsh|lh|amh|hcg|cortisol|insulin' THEN 'HORMONE'
 WHEN LOWER(t.name) REGEXP 'ana|antibody|antigen|serology|hbs|hcv|hiv|vdrl|widal|dengue|typhi|torch|toxoplasma' THEN 'SEROLOGY'
 WHEN LOWER(t.name) REGEXP 'stain|smear|microscopy|afb|fungal|gram|fluid examination|morphology|fnac|biopsy' THEN 'MICROSCOPY'
 WHEN t.test_type IN ('RADIOLOGY','USG','OTHER') THEN 'NARRATIVE'
 ELSE 'PARAMETER_TABLE' END,
 t.name,'PENDING_REVIEW'
FROM lab_tests t WHERE t.deleted_at IS NULL
AND NOT EXISTS (SELECT 1 FROM lab_report_templates rt WHERE rt.test_id=t.id);
