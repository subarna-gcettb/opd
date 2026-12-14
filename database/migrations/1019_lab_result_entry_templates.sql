-- 1019: Result-entry templates for the complete Chhayabithi Medipoint catalogue.
-- Every imported investigation receives at least one editable result field.
-- Common panels receive structured analyte fields; no clinical reference ranges
-- are fabricated. Lab administrators must verify/configure units and ranges.
-- Additive and idempotent: existing parameter definitions are preserved.

-- Complete blood count / haemogram panels.
INSERT INTO lab_test_parameters
  (test_id,code,name,data_type,unit,reference_range_text,sort_order,is_active)
SELECT t.id,x.code,x.name,x.data_type,x.unit,NULL,x.sort_order,1
FROM (
  SELECT 'MEDIPOINT-0059' test_code,'HB' code,'Haemoglobin' name,'NUMERIC' data_type,'g/dL' unit,1 sort_order
  UNION ALL SELECT 'MEDIPOINT-0059','RBC','RBC Count','NUMERIC','million/µL',2
  UNION ALL SELECT 'MEDIPOINT-0059','TLC','Total Leucocyte Count','NUMERIC','cells/µL',3
  UNION ALL SELECT 'MEDIPOINT-0059','NEUT','Neutrophils','NUMERIC','%',4
  UNION ALL SELECT 'MEDIPOINT-0059','LYMPH','Lymphocytes','NUMERIC','%',5
  UNION ALL SELECT 'MEDIPOINT-0059','MONO','Monocytes','NUMERIC','%',6
  UNION ALL SELECT 'MEDIPOINT-0059','EOS','Eosinophils','NUMERIC','%',7
  UNION ALL SELECT 'MEDIPOINT-0059','BASO','Basophils','NUMERIC','%',8
  UNION ALL SELECT 'MEDIPOINT-0059','PLT','Platelet Count','NUMERIC','/µL',9
  UNION ALL SELECT 'MEDIPOINT-0059','PCV','Haematocrit / PCV','NUMERIC','%',10
  UNION ALL SELECT 'MEDIPOINT-0059','MCV','MCV','NUMERIC','fL',11
  UNION ALL SELECT 'MEDIPOINT-0059','MCH','MCH','NUMERIC','pg',12
  UNION ALL SELECT 'MEDIPOINT-0059','MCHC','MCHC','NUMERIC','g/dL',13
  UNION ALL SELECT 'MEDIPOINT-0059','ESR','ESR','NUMERIC','mm/hr',14
  UNION ALL SELECT 'MEDIPOINT-0060','HB','Haemoglobin','NUMERIC','g/dL',1
  UNION ALL SELECT 'MEDIPOINT-0060','RBC','RBC Count','NUMERIC','million/µL',2
  UNION ALL SELECT 'MEDIPOINT-0060','TLC','Total Leucocyte Count','NUMERIC','cells/µL',3
  UNION ALL SELECT 'MEDIPOINT-0060','DLC','Differential Leucocyte Count','TEXT',NULL,4
  UNION ALL SELECT 'MEDIPOINT-0060','PLT','Platelet Count','NUMERIC','/µL',5
  UNION ALL SELECT 'MEDIPOINT-0060','PBS','Peripheral Blood Smear Findings','TEXT',NULL,6
  UNION ALL SELECT 'MEDIPOINT-0061','HB','Haemoglobin','NUMERIC','g/dL',1
  UNION ALL SELECT 'MEDIPOINT-0061','RBC','RBC Count','NUMERIC','million/µL',2
  UNION ALL SELECT 'MEDIPOINT-0061','TLC','Total Leucocyte Count','NUMERIC','cells/µL',3
  UNION ALL SELECT 'MEDIPOINT-0061','DLC','Differential Leucocyte Count','TEXT',NULL,4
  UNION ALL SELECT 'MEDIPOINT-0061','PLT','Platelet Count','NUMERIC','/µL',5
  UNION ALL SELECT 'MEDIPOINT-0061','PS','Peripheral Smear Findings','TEXT',NULL,6
  UNION ALL SELECT 'MEDIPOINT-0042','HB','Haemoglobin','NUMERIC','g/dL',1
  UNION ALL SELECT 'MEDIPOINT-0042','TC','Total Count','NUMERIC','cells/µL',2
  UNION ALL SELECT 'MEDIPOINT-0042','DC','Differential Count','TEXT',NULL,3
  UNION ALL SELECT 'MEDIPOINT-0042','ESR','ESR','NUMERIC','mm/hr',4
  UNION ALL SELECT 'MEDIPOINT-0145','TBIL','Total Bilirubin','NUMERIC','mg/dL',1
  UNION ALL SELECT 'MEDIPOINT-0145','DBIL','Direct Bilirubin','NUMERIC','mg/dL',2
  UNION ALL SELECT 'MEDIPOINT-0145','IBIL','Indirect Bilirubin','NUMERIC','mg/dL',3
  UNION ALL SELECT 'MEDIPOINT-0145','SGOT','SGOT / AST','NUMERIC','U/L',4
  UNION ALL SELECT 'MEDIPOINT-0145','SGPT','SGPT / ALT','NUMERIC','U/L',5
  UNION ALL SELECT 'MEDIPOINT-0145','ALP','Alkaline Phosphatase','NUMERIC','U/L',6
  UNION ALL SELECT 'MEDIPOINT-0145','TP','Total Protein','NUMERIC','g/dL',7
  UNION ALL SELECT 'MEDIPOINT-0145','ALB','Albumin','NUMERIC','g/dL',8
  UNION ALL SELECT 'MEDIPOINT-0145','GLOB','Globulin','NUMERIC','g/dL',9
  UNION ALL SELECT 'MEDIPOINT-0145','AGR','A/G Ratio','NUMERIC',NULL,10
  UNION ALL SELECT 'MEDIPOINT-0141','UREA','Blood Urea','NUMERIC','mg/dL',1
  UNION ALL SELECT 'MEDIPOINT-0141','BUN','Blood Urea Nitrogen','NUMERIC','mg/dL',2
  UNION ALL SELECT 'MEDIPOINT-0141','CREAT','Creatinine','NUMERIC','mg/dL',3
  UNION ALL SELECT 'MEDIPOINT-0141','URIC','Uric Acid','NUMERIC','mg/dL',4
  UNION ALL SELECT 'MEDIPOINT-0141','EGFR','eGFR','NUMERIC','mL/min/1.73m²',5
  UNION ALL SELECT 'MEDIPOINT-0193','UREA','Blood Urea','NUMERIC','mg/dL',1
  UNION ALL SELECT 'MEDIPOINT-0193','CREAT','Creatinine','NUMERIC','mg/dL',2
  UNION ALL SELECT 'MEDIPOINT-0193','URIC','Uric Acid','NUMERIC','mg/dL',3
  UNION ALL SELECT 'MEDIPOINT-0148','CHOL','Total Cholesterol','NUMERIC','mg/dL',1
  UNION ALL SELECT 'MEDIPOINT-0148','TG','Triglycerides','NUMERIC','mg/dL',2
  UNION ALL SELECT 'MEDIPOINT-0148','HDL','HDL Cholesterol','NUMERIC','mg/dL',3
  UNION ALL SELECT 'MEDIPOINT-0148','LDL','LDL Cholesterol','NUMERIC','mg/dL',4
  UNION ALL SELECT 'MEDIPOINT-0148','VLDL','VLDL Cholesterol','NUMERIC','mg/dL',5
  UNION ALL SELECT 'MEDIPOINT-0249','T3','Triiodothyronine (T3)','NUMERIC','ng/mL',1
  UNION ALL SELECT 'MEDIPOINT-0249','T4','Thyroxine (T4)','NUMERIC','µg/dL',2
  UNION ALL SELECT 'MEDIPOINT-0249','TSH','Thyroid Stimulating Hormone','NUMERIC','µIU/mL',3
  UNION ALL SELECT 'MEDIPOINT-0090','NA','Sodium','NUMERIC','mmol/L',1
  UNION ALL SELECT 'MEDIPOINT-0090','K','Potassium','NUMERIC','mmol/L',2
  UNION ALL SELECT 'MEDIPOINT-0090','CL','Chloride','NUMERIC','mmol/L',3
  UNION ALL SELECT 'MEDIPOINT-0088','NA','Sodium','NUMERIC','mmol/L',1
  UNION ALL SELECT 'MEDIPOINT-0088','K','Potassium','NUMERIC','mmol/L',2
  UNION ALL SELECT 'MEDIPOINT-0089','NA','Sodium','NUMERIC','mmol/L',1
  UNION ALL SELECT 'MEDIPOINT-0089','K','Potassium','NUMERIC','mmol/L',2
  UNION ALL SELECT 'MEDIPOINT-0089','CL','Chloride','NUMERIC','mmol/L',3
  UNION ALL SELECT 'MEDIPOINT-0284','COLOUR','Colour','TEXT',NULL,1
  UNION ALL SELECT 'MEDIPOINT-0284','APPEAR','Appearance','TEXT',NULL,2
  UNION ALL SELECT 'MEDIPOINT-0284','SG','Specific Gravity','NUMERIC',NULL,3
  UNION ALL SELECT 'MEDIPOINT-0284','PH','pH','NUMERIC',NULL,4
  UNION ALL SELECT 'MEDIPOINT-0284','PROT','Protein','TEXT',NULL,5
  UNION ALL SELECT 'MEDIPOINT-0284','GLU','Glucose / Sugar','TEXT',NULL,6
  UNION ALL SELECT 'MEDIPOINT-0284','KET','Ketone','TEXT',NULL,7
  UNION ALL SELECT 'MEDIPOINT-0284','RBC','RBC / Pus cells / Microscopy','TEXT',NULL,8
  UNION ALL SELECT 'MEDIPOINT-0114','HBA1C','HbA1c','NUMERIC','%',1
  UNION ALL SELECT 'MEDIPOINT-0094','GLUCOSE','Fasting Blood Glucose','NUMERIC','mg/dL',1
  UNION ALL SELECT 'MEDIPOINT-0192','GLUCOSE','Random Blood Glucose','NUMERIC','mg/dL',1
  UNION ALL SELECT 'MEDIPOINT-0188','PT','Prothrombin Time','NUMERIC','seconds',1
  UNION ALL SELECT 'MEDIPOINT-0188','INR','INR','NUMERIC',NULL,2
  UNION ALL SELECT 'MEDIPOINT-0029','APTT','Activated Partial Thromboplastin Time','NUMERIC','seconds',1
  UNION ALL SELECT 'MEDIPOINT-0048','BT','Bleeding Time','NUMERIC','minutes',1
  UNION ALL SELECT 'MEDIPOINT-0048','CT','Clotting Time','NUMERIC','minutes',2
) x
JOIN lab_tests t ON t.code=x.test_code AND t.deleted_at IS NULL
WHERE NOT EXISTS (
  SELECT 1 FROM lab_test_parameters p
  WHERE p.test_id=t.id AND p.code=x.code
);

-- Culture / sensitivity templates: structured organism and susceptibility notes.
INSERT INTO lab_test_parameters
  (test_id,code,name,data_type,unit,reference_range_text,sort_order,is_active)
SELECT t.id,x.code,x.name,'TEXT',NULL,NULL,x.sort_order,1
FROM (
  SELECT 'MEDIPOINT-0040' test_code,'GROWTH' code,'Culture growth / observation' name,1 sort_order
  UNION ALL SELECT 'MEDIPOINT-0075','ORGANISM','Organism isolated',2
  UNION ALL SELECT 'MEDIPOINT-0075','COLONY','Colony count',3
  UNION ALL SELECT 'MEDIPOINT-0075','SENSITIVITY','Antibiotic sensitivity / resistance findings',4
  UNION ALL SELECT 'MEDIPOINT-0278','GROWTH','Culture growth / observation',1
  UNION ALL SELECT 'MEDIPOINT-0278','ORGANISM','Organism isolated',2
  UNION ALL SELECT 'MEDIPOINT-0278','COLONY','Colony count',3
  UNION ALL SELECT 'MEDIPOINT-0278','SENSITIVITY','Antibiotic sensitivity / resistance findings',4
  UNION ALL SELECT 'MEDIPOINT-0235','GROWTH','Culture growth / observation',1
  UNION ALL SELECT 'MEDIPOINT-0235','ORGANISM','Organism isolated',2
  UNION ALL SELECT 'MEDIPOINT-0235','SENSITIVITY','Antibiotic sensitivity / resistance findings',3
  UNION ALL SELECT 'MEDIPOINT-0288','GROWTH','Culture growth / observation',1
  UNION ALL SELECT 'MEDIPOINT-0288','ORGANISM','Organism isolated',2
  UNION ALL SELECT 'MEDIPOINT-0288','SENSITIVITY','Antibiotic sensitivity / resistance findings',3
) x
JOIN lab_tests t ON t.code=x.test_code AND t.deleted_at IS NULL
WHERE NOT EXISTS (
  SELECT 1 FROM lab_test_parameters p
  WHERE p.test_id=t.id AND p.code=x.code
);

-- Every remaining imported rate-list item gets a ready-to-use free-text result field.
-- This includes qualitative, serology, hormone, cytology, fluid and special investigations.
INSERT INTO lab_test_parameters
  (test_id,code,name,data_type,unit,reference_range_text,sort_order,is_active)
SELECT t.id,'RESULT','Result / Finding','TEXT',NULL,NULL,1,1
FROM lab_tests t
WHERE t.code REGEXP '^MEDIPOINT-[0-9]{4}$'
  AND t.deleted_at IS NULL
  AND NOT EXISTS (
    SELECT 1 FROM lab_test_parameters p
    WHERE p.test_id=t.id AND p.is_active=1
  );
