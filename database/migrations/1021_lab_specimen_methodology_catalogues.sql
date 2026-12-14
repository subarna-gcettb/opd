-- 1021: Configurable laboratory specimen and methodology catalogues.
-- Additive and idempotent. Existing test values remain intact.
CREATE TABLE IF NOT EXISTS lab_specimen_types (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  laboratory_id INT UNSIGNED NOT NULL,
  name VARCHAR(100) NOT NULL,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_lab_specimen_type_lab FOREIGN KEY (laboratory_id) REFERENCES laboratories(id) ON DELETE CASCADE,
  UNIQUE KEY uk_lab_specimen_type_name (laboratory_id, name)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS lab_methodologies (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  laboratory_id INT UNSIGNED NOT NULL,
  name VARCHAR(180) NOT NULL,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_lab_methodology_lab FOREIGN KEY (laboratory_id) REFERENCES laboratories(id) ON DELETE CASCADE,
  UNIQUE KEY uk_lab_methodology_name (laboratory_id, name)
) ENGINE=InnoDB;

ALTER TABLE lab_tests MODIFY specimen_type VARCHAR(500) NULL;

INSERT INTO lab_specimen_types (laboratory_id, name, is_active)
SELECT l.id, x.name, 1
FROM laboratories l
JOIN (
  SELECT 'Serum' AS name
  UNION ALL SELECT 'EDTA Blood'
  UNION ALL SELECT 'Urine'
) x
WHERE l.is_active = 1 AND l.deleted_at IS NULL
  AND NOT EXISTS (
    SELECT 1 FROM lab_specimen_types s
    WHERE s.laboratory_id = l.id AND LOWER(s.name) = LOWER(x.name)
  );

INSERT INTO lab_methodologies (laboratory_id, name, is_active)
SELECT DISTINCT t.laboratory_id, TRIM(t.methodology), 1
FROM lab_tests t
JOIN laboratories l ON l.id = t.laboratory_id AND l.is_active = 1 AND l.deleted_at IS NULL
WHERE t.methodology IS NOT NULL AND TRIM(t.methodology) <> ''
  AND NOT EXISTS (
    SELECT 1 FROM lab_methodologies m
    WHERE m.laboratory_id = t.laboratory_id AND LOWER(m.name) = LOWER(TRIM(t.methodology))
  );
