-- 1023: Allow a doctor to be assigned to multiple departments.
-- Preserve the existing single department assignment by copying it into the junction table.
CREATE TABLE IF NOT EXISTS doctor_departments (
  doctor_id INT UNSIGNED NOT NULL,
  department_id INT UNSIGNED NOT NULL,
  assigned_by INT UNSIGNED NULL,
  assigned_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (doctor_id, department_id),
  INDEX idx_doctor_departments_department (department_id, doctor_id),
  CONSTRAINT fk_doctor_departments_doctor FOREIGN KEY (doctor_id) REFERENCES doctors(id) ON DELETE CASCADE,
  CONSTRAINT fk_doctor_departments_department FOREIGN KEY (department_id) REFERENCES departments(id) ON DELETE CASCADE,
  CONSTRAINT fk_doctor_departments_assigned_by FOREIGN KEY (assigned_by) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB;

INSERT INTO doctor_departments (doctor_id, department_id)
SELECT d.id, d.department_id
FROM doctors d
JOIN departments dept ON dept.id = d.department_id AND dept.is_active = 1
WHERE d.department_id IS NOT NULL
ON DUPLICATE KEY UPDATE doctor_id = VALUES(doctor_id);
