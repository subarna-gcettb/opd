-- 1020: Repair an empty LIS catalogue when earlier migrations were marked applied
-- but the default laboratory seed did not create a laboratory.
-- Confirmed production branch: id=1, "Chhayabithi - Berhampore", active.
-- Safe to run once through the migration runner; all seed/import statements are idempotent.

INSERT INTO laboratories
  (branch_id, code, name, facility_type, is_active)
SELECT b.id, 'CHB-LAB', 'Chhayabithi Laboratory & Diagnostic Centre', 'LAB_AND_DIAGNOSTIC', 1
FROM branches b
WHERE b.id = 1
  AND b.is_active = 1
  AND NOT EXISTS (
    SELECT 1 FROM laboratories l WHERE l.code = 'CHB-LAB'
  )
LIMIT 1;

-- 1018_import_chhayabithi_medipoint_rate_list.sql
-- Full source rate list import. No clinical metadata is inferred from test names.
-- All imported tests remain editable in the LIS test master.
-- Source rows with rates <= Rs.5 are flagged for rate confirmation.
INSERT INTO lab_sections (laboratory_id,code,name,description)
SELECT l.id,'IMP','Imported Rate List','Tests imported from the Chhayabithi Medipoint rate chart; classify and configure clinical metadata before use.'
FROM laboratories l
WHERE l.code='CHB-LAB' AND NOT EXISTS (
  SELECT 1 FROM lab_sections s WHERE s.laboratory_id=l.id AND s.code='IMP'
);

INSERT INTO lab_test_categories (laboratory_id,code,name,sort_order)
SELECT l.id,'IMP','Imported / Unclassified',110
FROM laboratories l
WHERE l.code='CHB-LAB' AND NOT EXISTS (
  SELECT 1 FROM lab_test_categories c WHERE c.laboratory_id=l.id AND c.code='IMP'
);

INSERT INTO lab_tests
  (laboratory_id,section_id,category_id,code,name,test_type,tat_minutes,price,is_active)
SELECT l.id,s.id,c.id,CONCAT('MEDIPOINT-',LPAD(x.row_no,4,'0')),x.test_name,'LAB',1440,x.amount,1
FROM (
SELECT 1 AS row_no,'20-Minute Whole Blood Clotting Test (20WBCT)' AS test_name,150.00 AS amount
UNION ALL
SELECT 2 AS row_no,'24-Hour Urine Protein Examination' AS test_name,600.00 AS amount
UNION ALL
SELECT 3 AS row_no,'24 hrs Urine -Protein' AS test_name,600.00 AS amount
UNION ALL
SELECT 4 AS row_no,'ABSOLUTE EOSINOPHIL COUNT (AEC)' AS test_name,300.00 AS amount
UNION ALL
SELECT 5 AS row_no,'Absolute Neutrophil Count (ANC )' AS test_name,300.00 AS amount
UNION ALL
SELECT 6 AS row_no,'AFB' AS test_name,250.00 AS amount
UNION ALL
SELECT 7 AS row_no,'AFP' AS test_name,900.00 AS amount
UNION ALL
SELECT 8 AS row_no,'A/G Ratio' AS test_name,300.00 AS amount
UNION ALL
SELECT 9 AS row_no,'Allergy Profile' AS test_name,2300.00 AS amount
UNION ALL
SELECT 10 AS row_no,'Allergy profile inhalation' AS test_name,2300.00 AS amount
UNION ALL
SELECT 11 AS row_no,'AMH' AS test_name,2300.00 AS amount
UNION ALL
SELECT 12 AS row_no,'ANA HEp2 -IFA' AS test_name,0.00 AS amount
UNION ALL
SELECT 13 AS row_no,'ANA IFA' AS test_name,1300.00 AS amount
UNION ALL
SELECT 14 AS row_no,'ANA Profile' AS test_name,5500.00 AS amount
UNION ALL
SELECT 15 AS row_no,'Angiotensin Converting Enzyme (ACE)***' AS test_name,800.00 AS amount
UNION ALL
SELECT 16 AS row_no,'ANTI CARDIOLIPIN ANTIBODY Igg + Igm' AS test_name,1000.00 AS amount
UNION ALL
SELECT 17 AS row_no,'Anti - CCP' AS test_name,1500.00 AS amount
UNION ALL
SELECT 18 AS row_no,'Anti-DS DNA Antibody (IFA)' AS test_name,1300.00 AS amount
UNION ALL
SELECT 19 AS row_no,'ANTI-HAV (IgG & IgM) ANTIBODY' AS test_name,2000.00 AS amount
UNION ALL
SELECT 20 AS row_no,'Anti HAV IgM' AS test_name,1000.00 AS amount
UNION ALL
SELECT 21 AS row_no,'Anti-HBc' AS test_name,1300.00 AS amount
UNION ALL
SELECT 22 AS row_no,'Anti-HBe' AS test_name,1300.00 AS amount
UNION ALL
SELECT 23 AS row_no,'Anti-HCV (Ab)' AS test_name,600.00 AS amount
UNION ALL
SELECT 24 AS row_no,'Anti Nuclear Antibody (ANA)' AS test_name,800.00 AS amount
UNION ALL
SELECT 25 AS row_no,'Antinuclear Antibody (ANA) ( ELISA )' AS test_name,800.00 AS amount
UNION ALL
SELECT 26 AS row_no,'Anti-Phospholipid Antibody (APLA)' AS test_name,1700.00 AS amount
UNION ALL
SELECT 27 AS row_no,'Anti TPO' AS test_name,1400.00 AS amount
UNION ALL
SELECT 28 AS row_no,'APLA PROFILE (CLOT +SODIUM CITRATE)' AS test_name,5000.00 AS amount
UNION ALL
SELECT 29 AS row_no,'APTT' AS test_name,400.00 AS amount
UNION ALL
SELECT 30 AS row_no,'Ascitic Fluid Examination' AS test_name,500.00 AS amount
UNION ALL
SELECT 31 AS row_no,'ASO Titer' AS test_name,500.00 AS amount
UNION ALL
SELECT 32 AS row_no,'Aspergillus IgM Antibody' AS test_name,2800.00 AS amount
UNION ALL
SELECT 33 AS row_no,'B2 GLYCOPROTEIN IgM & Igg' AS test_name,1500.00 AS amount
UNION ALL
SELECT 34 AS row_no,'Band forms' AS test_name,0.00 AS amount
UNION ALL
SELECT 35 AS row_no,'Basic Full Body Checkup' AS test_name,0.00 AS amount
UNION ALL
SELECT 36 AS row_no,'Beta hCG' AS test_name,900.00 AS amount
UNION ALL
SELECT 37 AS row_no,'B-Galactomannan (Aspergillus Antigen)' AS test_name,4000.00 AS amount
UNION ALL
SELECT 38 AS row_no,'BILIRUBIN (TOTAL, DIRECT & INDIRECT)' AS test_name,300.00 AS amount
UNION ALL
SELECT 39 AS row_no,'Blasts' AS test_name,0.00 AS amount
UNION ALL
SELECT 40 AS row_no,'Blood C/S' AS test_name,1000.00 AS amount
UNION ALL
SELECT 41 AS row_no,'BLOOD GROUP' AS test_name,60.00 AS amount
UNION ALL
SELECT 42 AS row_no,'Blood R/E ( HB% ,TC ,DC , ESR )' AS test_name,250.00 AS amount
UNION ALL
SELECT 43 AS row_no,'Blood R/E ( HB% ,TLC ,DLC )' AS test_name,200.00 AS amount
UNION ALL
SELECT 44 AS row_no,'BLOOD SUGAR (FBS & PPBS)' AS test_name,100.00 AS amount
UNION ALL
SELECT 45 AS row_no,'Blood Sugar PP' AS test_name,50.00 AS amount
UNION ALL
SELECT 46 AS row_no,'BLOOD SUGAR (PP) ( 75 gm. Glucose intake)' AS test_name,50.00 AS amount
UNION ALL
SELECT 47 AS row_no,'BT' AS test_name,60.00 AS amount
UNION ALL
SELECT 48 AS row_no,'BT & CT' AS test_name,100.00 AS amount
UNION ALL
SELECT 49 AS row_no,'BUN (Blood Urea Nitrogen)' AS test_name,250.00 AS amount
UNION ALL
SELECT 50 AS row_no,'BUN / Creatinine Ratio' AS test_name,350.00 AS amount
UNION ALL
SELECT 51 AS row_no,'C4' AS test_name,1300.00 AS amount
UNION ALL
SELECT 52 AS row_no,'CA-125' AS test_name,1200.00 AS amount
UNION ALL
SELECT 53 AS row_no,'CA 15-3' AS test_name,1000.00 AS amount
UNION ALL
SELECT 54 AS row_no,'CA 19.9 - PANCREATIC CANCER MARKER' AS test_name,1500.00 AS amount
UNION ALL
SELECT 55 AS row_no,'CA 242' AS test_name,1000.00 AS amount
UNION ALL
SELECT 56 AS row_no,'CA 50' AS test_name,1000.00 AS amount
UNION ALL
SELECT 57 AS row_no,'CA 72-4' AS test_name,1100.00 AS amount
UNION ALL
SELECT 58 AS row_no,'Calcitonin' AS test_name,2000.00 AS amount
UNION ALL
SELECT 59 AS row_no,'CBC WITH ESR' AS test_name,400.00 AS amount
UNION ALL
SELECT 60 AS row_no,'CBC WITH PBS' AS test_name,450.00 AS amount
UNION ALL
SELECT 61 AS row_no,'CBC WITH PS' AS test_name,600.00 AS amount
UNION ALL
SELECT 62 AS row_no,'CEA' AS test_name,1000.00 AS amount
UNION ALL
SELECT 63 AS row_no,'Chikungunya' AS test_name,100.00 AS amount
UNION ALL
SELECT 64 AS row_no,'CK-MB' AS test_name,500.00 AS amount
UNION ALL
SELECT 65 AS row_no,'COLPOSCOPY' AS test_name,1500.00 AS amount
UNION ALL
SELECT 66 AS row_no,'Colposcopy with Cervical Biopsy' AS test_name,5000.00 AS amount
UNION ALL
SELECT 67 AS row_no,'Complement C3 (C3)' AS test_name,1300.00 AS amount
UNION ALL
SELECT 68 AS row_no,'Comprehensive Urea & Creatinine Analysis' AS test_name,400.00 AS amount
UNION ALL
SELECT 69 AS row_no,'C- PEPTIDE' AS test_name,1200.00 AS amount
UNION ALL
SELECT 70 AS row_no,'CPK' AS test_name,600.00 AS amount
UNION ALL
SELECT 71 AS row_no,'CPK-MB' AS test_name,500.00 AS amount
UNION ALL
SELECT 72 AS row_no,'CRP (Quantitative)' AS test_name,500.00 AS amount
UNION ALL
SELECT 73 AS row_no,'CSF Fluid Examination' AS test_name,600.00 AS amount
UNION ALL
SELECT 74 AS row_no,'CT' AS test_name,60.00 AS amount
UNION ALL
SELECT 75 AS row_no,'Culture and Sensitivity' AS test_name,500.00 AS amount
UNION ALL
SELECT 76 AS row_no,'D-Dimer' AS test_name,1500.00 AS amount
UNION ALL
SELECT 77 AS row_no,'DENGUE FEVER ANTIBODIES, IgG & IgM, SERUM (ELISA)' AS test_name,900.00 AS amount
UNION ALL
SELECT 78 AS row_no,'Dengue NS1 Antigen (ELISA)' AS test_name,900.00 AS amount
UNION ALL
SELECT 79 AS row_no,'DHEA' AS test_name,4000.00 AS amount
UNION ALL
SELECT 80 AS row_no,'Differential Leukocyte Count (Absolute count)' AS test_name,150.00 AS amount
UNION ALL
SELECT 81 AS row_no,'Direct Coomb''s Test' AS test_name,400.00 AS amount
UNION ALL
SELECT 82 AS row_no,'DLC' AS test_name,100.00 AS amount
UNION ALL
SELECT 83 AS row_no,'Drain Tip C/S' AS test_name,500.00 AS amount
UNION ALL
SELECT 84 AS row_no,'Dual Marker **' AS test_name,2500.00 AS amount
UNION ALL
SELECT 85 AS row_no,'DUAL MARKER TEST' AS test_name,2500.00 AS amount
UNION ALL
SELECT 86 AS row_no,'Echinococcus/ Hydatid Serology' AS test_name,2500.00 AS amount
UNION ALL
SELECT 87 AS row_no,'eGFR (Estimated Glomerular Filtration Rate)' AS test_name,500.00 AS amount
UNION ALL
SELECT 88 AS row_no,'ELECTROLYTES ( Na+,K+)' AS test_name,400.00 AS amount
UNION ALL
SELECT 89 AS row_no,'ELECTROLYTES ( NA+ , K+ ,CL-)' AS test_name,500.00 AS amount
UNION ALL
SELECT 90 AS row_no,'Electrolytes Panel' AS test_name,700.00 AS amount
UNION ALL
SELECT 91 AS row_no,'ESR (Westergren)' AS test_name,100.00 AS amount
UNION ALL
SELECT 92 AS row_no,'ESR (Wintrobe)' AS test_name,50.00 AS amount
UNION ALL
SELECT 93 AS row_no,'Estradiol ( e2)' AS test_name,1050.00 AS amount
UNION ALL
SELECT 94 AS row_no,'Fasting Blood Sugar' AS test_name,50.00 AS amount
UNION ALL
SELECT 95 AS row_no,'Ferritin' AS test_name,800.00 AS amount
UNION ALL
SELECT 96 AS row_no,'Fluid C/S' AS test_name,700.00 AS amount
UNION ALL
SELECT 97 AS row_no,'FNAC' AS test_name,1500.00 AS amount
UNION ALL
SELECT 98 AS row_no,'Free ß - Subunit of ß - HCG' AS test_name,0.00 AS amount
UNION ALL
SELECT 99 AS row_no,'FSH' AS test_name,600.00 AS amount
UNION ALL
SELECT 100 AS row_no,'FSH ,LH ,Prolactin, AMH' AS test_name,0.00 AS amount
UNION ALL
SELECT 101 AS row_no,'FT3' AS test_name,400.00 AS amount
UNION ALL
SELECT 102 AS row_no,'FT4' AS test_name,500.00 AS amount
UNION ALL
SELECT 103 AS row_no,'Fungai Stain' AS test_name,500.00 AS amount
UNION ALL
SELECT 104 AS row_no,'Fungal scraping smear' AS test_name,550.00 AS amount
UNION ALL
SELECT 105 AS row_no,'Fungal Stain' AS test_name,501.00 AS amount
UNION ALL
SELECT 106 AS row_no,'G6PD' AS test_name,900.00 AS amount
UNION ALL
SELECT 107 AS row_no,'GFR (Estimated Glomerular Filtration Rate)' AS test_name,300.00 AS amount
UNION ALL
SELECT 108 AS row_no,'GGT' AS test_name,450.00 AS amount
UNION ALL
SELECT 109 AS row_no,'Globulin' AS test_name,200.00 AS amount
UNION ALL
SELECT 110 AS row_no,'Gram''s Stain' AS test_name,300.00 AS amount
UNION ALL
SELECT 111 AS row_no,'GTT' AS test_name,250.00 AS amount
UNION ALL
SELECT 112 AS row_no,'H-ALB' AS test_name,800.00 AS amount
UNION ALL
SELECT 113 AS row_no,'HAV IgM' AS test_name,1000.00 AS amount
UNION ALL
SELECT 114 AS row_no,'HbA1c' AS test_name,500.00 AS amount
UNION ALL
SELECT 115 AS row_no,'HBeAg ((QUANTITIVE)' AS test_name,1300.00 AS amount
UNION ALL
SELECT 116 AS row_no,'HBsAg (ELFA )' AS test_name,800.00 AS amount
UNION ALL
SELECT 117 AS row_no,'HBsAg (Hepatitis B Surface Antigen)' AS test_name,0.00 AS amount
UNION ALL
SELECT 118 AS row_no,'HBs Antigen (Australia Antigen) Quantitative' AS test_name,800.00 AS amount
UNION ALL
SELECT 119 AS row_no,'HB, TLC, DLC, ESR' AS test_name,200.00 AS amount
UNION ALL
SELECT 120 AS row_no,'HBV DNA QUANTITATIVE (Taqman) REAL TIME PCR (EDTA & CLOTE)' AS test_name,6000.00 AS amount
UNION ALL
SELECT 121 AS row_no,'HBV DNA QUANTITATIVE ( VIRAL LOAD ) PCR(EDTA & CLOTE) (' AS test_name,6300.00 AS amount
UNION ALL
SELECT 122 AS row_no,'HBV DNA Viral Load – Quantitative (Real-Time PCR)' AS test_name,3500.00 AS amount
UNION ALL
SELECT 123 AS row_no,'Hct' AS test_name,150.00 AS amount
UNION ALL
SELECT 124 AS row_no,'HDL Cholesterol' AS test_name,300.00 AS amount
UNION ALL
SELECT 125 AS row_no,'Hemoglobin' AS test_name,80.00 AS amount
UNION ALL
SELECT 126 AS row_no,'HIV 1 & 2 Antigen/Antibody (p24)' AS test_name,800.00 AS amount
UNION ALL
SELECT 127 AS row_no,'HLA B27 (EDTA )' AS test_name,2200.00 AS amount
UNION ALL
SELECT 128 AS row_no,'HLA-B-27 (EDTA)' AS test_name,2300.00 AS amount
UNION ALL
SELECT 129 AS row_no,'HOMA-IR HOMA-IR (Beta Cell Function, and Insulin Sensitivity )' AS test_name,1250.00 AS amount
UNION ALL
SELECT 130 AS row_no,'HOMOCYSTEINE(CLOT)' AS test_name,1500.00 AS amount
UNION ALL
SELECT 131 AS row_no,'HPLC ( EDTA)' AS test_name,1350.00 AS amount
UNION ALL
SELECT 132 AS row_no,'IgE ( CLOT)' AS test_name,700.00 AS amount
UNION ALL
SELECT 133 AS row_no,'Indirect Coomb''s Test (CLOT)' AS test_name,700.00 AS amount
UNION ALL
SELECT 134 AS row_no,'Inhibin-B' AS test_name,2400.00 AS amount
UNION ALL
SELECT 135 AS row_no,'Insulin Growth Factor - I (IGF-I)' AS test_name,4200.00 AS amount
UNION ALL
SELECT 136 AS row_no,'Intact Parathyroid Hormone (iPTH)' AS test_name,2000.00 AS amount
UNION ALL
SELECT 137 AS row_no,'Interpretation' AS test_name,0.00 AS amount
UNION ALL
SELECT 138 AS row_no,'Iron' AS test_name,400.00 AS amount
UNION ALL
SELECT 139 AS row_no,'Iron Studies' AS test_name,1700.00 AS amount
UNION ALL
SELECT 140 AS row_no,'KARYOTYPE PERIPHERRAL BLOOD (SINGLE)' AS test_name,4300.00 AS amount
UNION ALL
SELECT 141 AS row_no,'Kidney Function Test (KFT)' AS test_name,1400.00 AS amount
UNION ALL
SELECT 142 AS row_no,'LDH' AS test_name,500.00 AS amount
UNION ALL
SELECT 143 AS row_no,'LDL Cholesterol' AS test_name,250.00 AS amount
UNION ALL
SELECT 144 AS row_no,'LDL / HDL' AS test_name,400.00 AS amount
UNION ALL
SELECT 145 AS row_no,'LFT' AS test_name,700.00 AS amount
UNION ALL
SELECT 146 AS row_no,'LH' AS test_name,600.00 AS amount
UNION ALL
SELECT 147 AS row_no,'Lipase' AS test_name,500.00 AS amount
UNION ALL
SELECT 148 AS row_no,'Lipid Profile' AS test_name,700.00 AS amount
UNION ALL
SELECT 149 AS row_no,'Lithium (LI)' AS test_name,900.00 AS amount
UNION ALL
SELECT 150 AS row_no,'LUPUS ANTICOAGULANT ( LA )' AS test_name,1600.00 AS amount
UNION ALL
SELECT 151 AS row_no,'Magnesium' AS test_name,500.00 AS amount
UNION ALL
SELECT 152 AS row_no,'Mantoux test' AS test_name,400.00 AS amount
UNION ALL
SELECT 153 AS row_no,'MCH' AS test_name,150.00 AS amount
UNION ALL
SELECT 154 AS row_no,'MCHC' AS test_name,150.00 AS amount
UNION ALL
SELECT 155 AS row_no,'MCV' AS test_name,150.00 AS amount
UNION ALL
SELECT 156 AS row_no,'Metamyelocytes' AS test_name,0.00 AS amount
UNION ALL
SELECT 157 AS row_no,'MF' AS test_name,1000.00 AS amount
UNION ALL
SELECT 158 AS row_no,'MOM (Free ß - Subunit of ß - HCG)' AS test_name,0.00 AS amount
UNION ALL
SELECT 159 AS row_no,'MOM (Nuchal Translucency (NT))' AS test_name,0.00 AS amount
UNION ALL
SELECT 160 AS row_no,'MOM (Pregnancy Associated Plasma Protein - A)' AS test_name,0.00 AS amount
UNION ALL
SELECT 161 AS row_no,'MP (Card Test)' AS test_name,150.00 AS amount
UNION ALL
SELECT 162 AS row_no,'MP (Microscopic)' AS test_name,150.00 AS amount
UNION ALL
SELECT 163 AS row_no,'MPV' AS test_name,150.00 AS amount
UNION ALL
SELECT 164 AS row_no,'Myelocytes' AS test_name,0.00 AS amount
UNION ALL
SELECT 165 AS row_no,'Non-HDL cholesterol' AS test_name,150.00 AS amount
UNION ALL
SELECT 166 AS row_no,'Non-invasive Prenatal Test (NIPT)******' AS test_name,10000.00 AS amount
UNION ALL
SELECT 167 AS row_no,'N-TERMINAL PRO B-TYPE NATRIURETIC PEPTIDE (NT-proBNP)' AS test_name,5.00 AS amount
UNION ALL
SELECT 168 AS row_no,'NT-pro BNP' AS test_name,1.00 AS amount
UNION ALL
SELECT 169 AS row_no,'NT-PRO BNP' AS test_name,3300.00 AS amount
UNION ALL
SELECT 170 AS row_no,'Nuchal Translucency (NT)' AS test_name,0.00 AS amount
UNION ALL
SELECT 171 AS row_no,'Occult Blood, Stool' AS test_name,150.00 AS amount
UNION ALL
SELECT 172 AS row_no,'PAP SMEAR' AS test_name,1100.00 AS amount
UNION ALL
SELECT 173 AS row_no,'Platelet' AS test_name,1.00 AS amount
UNION ALL
SELECT 174 AS row_no,'Platelet Count' AS test_name,150.00 AS amount
UNION ALL
SELECT 175 AS row_no,'Pleural Fluid Examination' AS test_name,500.00 AS amount
UNION ALL
SELECT 176 AS row_no,'Pregnancy Associated Plasma Protein - A' AS test_name,0.00 AS amount
UNION ALL
SELECT 177 AS row_no,'Pregnancy Profile - 1' AS test_name,1900.00 AS amount
UNION ALL
SELECT 178 AS row_no,'Pregnancy Profile - 2' AS test_name,2550.00 AS amount
UNION ALL
SELECT 179 AS row_no,'Pregnancy Profile - 3' AS test_name,1350.00 AS amount
UNION ALL
SELECT 180 AS row_no,'Preoperative' AS test_name,2200.00 AS amount
UNION ALL
SELECT 181 AS row_no,'PROCALCITONIN' AS test_name,2500.00 AS amount
UNION ALL
SELECT 182 AS row_no,'Products of Conception (POC) Karyotyping reflex to Fish ( 5 Probes ) (FISH)' AS test_name,5000.00 AS amount
UNION ALL
SELECT 183 AS row_no,'PROGESTERONE' AS test_name,1300.00 AS amount
UNION ALL
SELECT 184 AS row_no,'Promyelocytes' AS test_name,0.00 AS amount
UNION ALL
SELECT 185 AS row_no,'PROSTATE SPECIFIC ANTIGEN (FREE )- FPSA' AS test_name,1200.00 AS amount
UNION ALL
SELECT 186 AS row_no,'PROTEIN ELECTROPHORESIS BY SEBIA CAPILLARY' AS test_name,2.00 AS amount
UNION ALL
SELECT 187 AS row_no,'PSA ( Prostatic Specific Antigen Total )' AS test_name,900.00 AS amount
UNION ALL
SELECT 188 AS row_no,'P TIME WITH INR' AS test_name,350.00 AS amount
UNION ALL
SELECT 189 AS row_no,'PUS FOR CULTURE AND SENSITIVITY (C/S)' AS test_name,500.00 AS amount
UNION ALL
SELECT 190 AS row_no,'Quadruple Marker' AS test_name,3100.00 AS amount
UNION ALL
SELECT 191 AS row_no,'RBC MORPHOLOGY-' AS test_name,1.00 AS amount
UNION ALL
SELECT 192 AS row_no,'RBS' AS test_name,50.00 AS amount
UNION ALL
SELECT 193 AS row_no,'Renal Function Test (RFT)' AS test_name,1400.00 AS amount
UNION ALL
SELECT 194 AS row_no,'Report of Scraping Cytology' AS test_name,1500.00 AS amount
UNION ALL
SELECT 195 AS row_no,'REPORT ON THE ESTIMATION OF DOUBLE MARKER WITH GRAPH' AS test_name,2500.00 AS amount
UNION ALL
SELECT 196 AS row_no,'Reticulocyte Count' AS test_name,450.00 AS amount
UNION ALL
SELECT 197 AS row_no,'RF (Quantitative)' AS test_name,450.00 AS amount
UNION ALL
SELECT 198 AS row_no,'RK 39' AS test_name,2000.00 AS amount
UNION ALL
SELECT 199 AS row_no,'Rubella IgG' AS test_name,1200.00 AS amount
UNION ALL
SELECT 200 AS row_no,'Rubella IgG + IgM' AS test_name,1500.00 AS amount
UNION ALL
SELECT 201 AS row_no,'Rubella IgM' AS test_name,1050.00 AS amount
UNION ALL
SELECT 202 AS row_no,'Sample Collection Time' AS test_name,0.00 AS amount
UNION ALL
SELECT 203 AS row_no,'Scrub Typhus IgG' AS test_name,1000.00 AS amount
UNION ALL
SELECT 204 AS row_no,'Scrub Typhus IgM' AS test_name,1000.00 AS amount
UNION ALL
SELECT 205 AS row_no,'Scrub Typhus IgM & IgG CARD' AS test_name,1000.00 AS amount
UNION ALL
SELECT 206 AS row_no,'Semen Examination' AS test_name,400.00 AS amount
UNION ALL
SELECT 207 AS row_no,'Serology HCV, HbsAg, HIV1/2 ,VDRL' AS test_name,1630.00 AS amount
UNION ALL
SELECT 208 AS row_no,'SEROLOGY ( HIV, HBsAg , HCV )' AS test_name,1500.00 AS amount
UNION ALL
SELECT 209 AS row_no,'Serum Albumin' AS test_name,150.00 AS amount
UNION ALL
SELECT 210 AS row_no,'Serum Alkaline Phosphatase' AS test_name,200.00 AS amount
UNION ALL
SELECT 211 AS row_no,'Serum Amylase' AS test_name,500.00 AS amount
UNION ALL
SELECT 212 AS row_no,'Serum Bilirubin (Direct/Conjugated)' AS test_name,150.00 AS amount
UNION ALL
SELECT 213 AS row_no,'Serum Bilirubin (Indirect/Unconjugated)' AS test_name,100.00 AS amount
UNION ALL
SELECT 214 AS row_no,'Serum Bilirubin (Total)' AS test_name,150.00 AS amount
UNION ALL
SELECT 215 AS row_no,'Serum Calcium' AS test_name,300.00 AS amount
UNION ALL
SELECT 216 AS row_no,'Serum Chloride' AS test_name,200.00 AS amount
UNION ALL
SELECT 217 AS row_no,'SERUM CORTISOL (Test Conducted Using CLIA Technology )' AS test_name,1000.00 AS amount
UNION ALL
SELECT 218 AS row_no,'Serum Creatinine' AS test_name,150.00 AS amount
UNION ALL
SELECT 219 AS row_no,'Serum Electrolyte' AS test_name,400.00 AS amount
UNION ALL
SELECT 220 AS row_no,'Serum Phosphorus' AS test_name,520.00 AS amount
UNION ALL
SELECT 221 AS row_no,'Serum Potassium' AS test_name,300.00 AS amount
UNION ALL
SELECT 222 AS row_no,'Serum Prolactin' AS test_name,600.00 AS amount
UNION ALL
SELECT 223 AS row_no,'Serum Protein' AS test_name,200.00 AS amount
UNION ALL
SELECT 224 AS row_no,'Serum protein electrophoresis' AS test_name,1400.00 AS amount
UNION ALL
SELECT 225 AS row_no,'Serum Sodium' AS test_name,250.00 AS amount
UNION ALL
SELECT 226 AS row_no,'Serum Sodium & Potassium' AS test_name,400.00 AS amount
UNION ALL
SELECT 227 AS row_no,'Serum Urea' AS test_name,150.00 AS amount
UNION ALL
SELECT 228 AS row_no,'Serum Urea and Creatinine' AS test_name,300.00 AS amount
UNION ALL
SELECT 229 AS row_no,'SGOT' AS test_name,150.00 AS amount
UNION ALL
SELECT 230 AS row_no,'SGPT' AS test_name,150.00 AS amount
UNION ALL
SELECT 231 AS row_no,'Skin smear for AFB' AS test_name,600.00 AS amount
UNION ALL
SELECT 232 AS row_no,'Skin test for Leprosy' AS test_name,550.00 AS amount
UNION ALL
SELECT 233 AS row_no,'small biopsy tissue from cervical growth.' AS test_name,1200.00 AS amount
UNION ALL
SELECT 234 AS row_no,'SPUTUM CULTURE AND SENSITIVITY TEST' AS test_name,500.00 AS amount
UNION ALL
SELECT 235 AS row_no,'Stool C/S' AS test_name,550.00 AS amount
UNION ALL
SELECT 236 AS row_no,'Stool for Reducing Substance' AS test_name,250.00 AS amount
UNION ALL
SELECT 237 AS row_no,'Stool reducing substances' AS test_name,200.00 AS amount
UNION ALL
SELECT 238 AS row_no,'Stool Routine Examination' AS test_name,150.00 AS amount
UNION ALL
SELECT 239 AS row_no,'Swab C/S' AS test_name,600.00 AS amount
UNION ALL
SELECT 240 AS row_no,'T3' AS test_name,250.00 AS amount
UNION ALL
SELECT 241 AS row_no,'TB Gold (Heparin Vial (Green Top)' AS test_name,3500.00 AS amount
UNION ALL
SELECT 242 AS row_no,'Testosterone Free' AS test_name,1100.00 AS amount
UNION ALL
SELECT 243 AS row_no,'Testosterone Total' AS test_name,1000.00 AS amount
UNION ALL
SELECT 244 AS row_no,'TG / HDL' AS test_name,400.00 AS amount
UNION ALL
SELECT 245 AS row_no,'Throat C/S' AS test_name,550.00 AS amount
UNION ALL
SELECT 246 AS row_no,'Thyroglobulin Antibody (TgAb)' AS test_name,2000.00 AS amount
UNION ALL
SELECT 247 AS row_no,'Thyroglobulin (TG)' AS test_name,1800.00 AS amount
UNION ALL
SELECT 248 AS row_no,'THYROIDE RECEPTOR ANTIBODY' AS test_name,2500.00 AS amount
UNION ALL
SELECT 249 AS row_no,'THYROID PROFILE TSH, T4, T3' AS test_name,700.00 AS amount
UNION ALL
SELECT 250 AS row_no,'THYROXINE (T4)' AS test_name,250.00 AS amount
UNION ALL
SELECT 251 AS row_no,'TIBC' AS test_name,600.00 AS amount
UNION ALL
SELECT 252 AS row_no,'TLC' AS test_name,150.00 AS amount
UNION ALL
SELECT 253 AS row_no,'TLC DLC ESR' AS test_name,200.00 AS amount
UNION ALL
SELECT 254 AS row_no,'Torch profile' AS test_name,2600.00 AS amount
UNION ALL
SELECT 255 AS row_no,'Total Cholesterol' AS test_name,250.00 AS amount
UNION ALL
SELECT 256 AS row_no,'Total Iron Binding Capacity' AS test_name,1500.00 AS amount
UNION ALL
SELECT 257 AS row_no,'Total RBC Count' AS test_name,100.00 AS amount
UNION ALL
SELECT 258 AS row_no,'TO WHOM IT MY CONCERN' AS test_name,1.00 AS amount
UNION ALL
SELECT 259 AS row_no,'Toxo IgG' AS test_name,500.00 AS amount
UNION ALL
SELECT 260 AS row_no,'Toxo IgM' AS test_name,500.00 AS amount
UNION ALL
SELECT 261 AS row_no,'TPHA/TRPA' AS test_name,1200.00 AS amount
UNION ALL
SELECT 262 AS row_no,'Transferrin Saturation' AS test_name,0.00 AS amount
UNION ALL
SELECT 263 AS row_no,'Triglycerides' AS test_name,250.00 AS amount
UNION ALL
SELECT 264 AS row_no,'TRIIODOTHYRONINE (T3)' AS test_name,250.00 AS amount
UNION ALL
SELECT 265 AS row_no,'Triple Marker ***' AS test_name,2700.00 AS amount
UNION ALL
SELECT 266 AS row_no,'Troponin I' AS test_name,1600.00 AS amount
UNION ALL
SELECT 267 AS row_no,'TROPONIN T' AS test_name,1500.00 AS amount
UNION ALL
SELECT 268 AS row_no,'TSH' AS test_name,0.00 AS amount
UNION ALL
SELECT 269 AS row_no,'TSH(ELFA)' AS test_name,300.00 AS amount
UNION ALL
SELECT 270 AS row_no,'Typhidot Antibodies' AS test_name,500.00 AS amount
UNION ALL
SELECT 271 AS row_no,'TYPHI DOT IgG' AS test_name,500.00 AS amount
UNION ALL
SELECT 272 AS row_no,'TYPHI DOT IgM' AS test_name,500.00 AS amount
UNION ALL
SELECT 273 AS row_no,'UIBC - SERUM' AS test_name,1000.00 AS amount
UNION ALL
SELECT 274 AS row_no,'UPT' AS test_name,100.00 AS amount
UNION ALL
SELECT 275 AS row_no,'Urea / Creatinine Ratio' AS test_name,320.00 AS amount
UNION ALL
SELECT 276 AS row_no,'Uric Acid' AS test_name,200.00 AS amount
UNION ALL
SELECT 277 AS row_no,'URINE ALBUMIN CREATININE RATIO (ACR)' AS test_name,600.00 AS amount
UNION ALL
SELECT 278 AS row_no,'URINE C/S' AS test_name,500.00 AS amount
UNION ALL
SELECT 279 AS row_no,'Urine for creatinine' AS test_name,100.00 AS amount
UNION ALL
SELECT 280 AS row_no,'Urine for Ketone' AS test_name,150.00 AS amount
UNION ALL
SELECT 281 AS row_no,'Urine for Microalbumin' AS test_name,400.00 AS amount
UNION ALL
SELECT 282 AS row_no,'Urine for Protein' AS test_name,300.00 AS amount
UNION ALL
SELECT 283 AS row_no,'URINE PROTEIN TO CREATININE RATIO (UPCR)' AS test_name,700.00 AS amount
UNION ALL
SELECT 284 AS row_no,'Urine Routine Examination' AS test_name,200.00 AS amount
UNION ALL
SELECT 285 AS row_no,'Urine Sugar Fasting' AS test_name,50.00 AS amount
UNION ALL
SELECT 286 AS row_no,'Urine Sugar PP' AS test_name,100.00 AS amount
UNION ALL
SELECT 287 AS row_no,'Urine Sugar Random' AS test_name,100.00 AS amount
UNION ALL
SELECT 288 AS row_no,'Vaginal Swab C/S' AS test_name,500.00 AS amount
UNION ALL
SELECT 289 AS row_no,'VALPORIC ACID (SODIUM VALPROATE)' AS test_name,1000.00 AS amount
UNION ALL
SELECT 290 AS row_no,'VDRL' AS test_name,150.00 AS amount
UNION ALL
SELECT 291 AS row_no,'VITAMIN B12' AS test_name,1500.00 AS amount
UNION ALL
SELECT 292 AS row_no,'VITAMIN D3 (25-OH VITAMIN D)' AS test_name,1400.00 AS amount
UNION ALL
SELECT 293 AS row_no,'VLDL Cholesterol' AS test_name,200.00 AS amount
UNION ALL
SELECT 294 AS row_no,'WBC Count' AS test_name,150.00 AS amount
UNION ALL
SELECT 295 AS row_no,'WBC MORPHOLOGY-' AS test_name,1.00 AS amount
UNION ALL
SELECT 296 AS row_no,'Widal (Slide Method).' AS test_name,200.00 AS amount
UNION ALL
SELECT 297 AS row_no,'Zinc' AS test_name,1500.00 AS amount
) x
JOIN laboratories l ON l.code='CHB-LAB' AND l.is_active=1 AND l.deleted_at IS NULL
JOIN lab_sections s ON s.laboratory_id=l.id AND s.code='IMP'
JOIN lab_test_categories c ON c.laboratory_id=l.id AND c.code='IMP'
WHERE NOT EXISTS (
  SELECT 1 FROM lab_tests old
  WHERE old.laboratory_id=l.id AND old.code=CONCAT('MEDIPOINT-',LPAD(x.row_no,4,'0'))
);

CREATE TABLE IF NOT EXISTS lab_test_rate_imports (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  test_id INT UNSIGNED NOT NULL,
  source_document VARCHAR(255) NOT NULL,
  source_row_number INT UNSIGNED NOT NULL,
  source_test_name VARCHAR(180) NOT NULL,
  source_amount DECIMAL(10,2) NOT NULL,
  price_review_required TINYINT(1) NOT NULL DEFAULT 0,
  imported_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_lab_rate_import_test FOREIGN KEY (test_id) REFERENCES lab_tests(id),
  UNIQUE KEY uk_lab_rate_import_source_row (source_document,source_row_number),
  UNIQUE KEY uk_lab_rate_import_test (test_id)
) ENGINE=InnoDB;

INSERT INTO lab_test_rate_imports
  (test_id,source_document,source_row_number,source_test_name,source_amount,price_review_required)
SELECT t.id,'Lab Test Rate Chart (Chhayabithi Medipoint).pdf',x.row_no,x.test_name,x.amount,
       CASE WHEN x.amount<=5 THEN 1 ELSE 0 END
FROM (
SELECT 1 AS row_no,'20-Minute Whole Blood Clotting Test (20WBCT)' AS test_name,150.00 AS amount
UNION ALL
SELECT 2 AS row_no,'24-Hour Urine Protein Examination' AS test_name,600.00 AS amount
UNION ALL
SELECT 3 AS row_no,'24 hrs Urine -Protein' AS test_name,600.00 AS amount
UNION ALL
SELECT 4 AS row_no,'ABSOLUTE EOSINOPHIL COUNT (AEC)' AS test_name,300.00 AS amount
UNION ALL
SELECT 5 AS row_no,'Absolute Neutrophil Count (ANC )' AS test_name,300.00 AS amount
UNION ALL
SELECT 6 AS row_no,'AFB' AS test_name,250.00 AS amount
UNION ALL
SELECT 7 AS row_no,'AFP' AS test_name,900.00 AS amount
UNION ALL
SELECT 8 AS row_no,'A/G Ratio' AS test_name,300.00 AS amount
UNION ALL
SELECT 9 AS row_no,'Allergy Profile' AS test_name,2300.00 AS amount
UNION ALL
SELECT 10 AS row_no,'Allergy profile inhalation' AS test_name,2300.00 AS amount
UNION ALL
SELECT 11 AS row_no,'AMH' AS test_name,2300.00 AS amount
UNION ALL
SELECT 12 AS row_no,'ANA HEp2 -IFA' AS test_name,0.00 AS amount
UNION ALL
SELECT 13 AS row_no,'ANA IFA' AS test_name,1300.00 AS amount
UNION ALL
SELECT 14 AS row_no,'ANA Profile' AS test_name,5500.00 AS amount
UNION ALL
SELECT 15 AS row_no,'Angiotensin Converting Enzyme (ACE)***' AS test_name,800.00 AS amount
UNION ALL
SELECT 16 AS row_no,'ANTI CARDIOLIPIN ANTIBODY Igg + Igm' AS test_name,1000.00 AS amount
UNION ALL
SELECT 17 AS row_no,'Anti - CCP' AS test_name,1500.00 AS amount
UNION ALL
SELECT 18 AS row_no,'Anti-DS DNA Antibody (IFA)' AS test_name,1300.00 AS amount
UNION ALL
SELECT 19 AS row_no,'ANTI-HAV (IgG & IgM) ANTIBODY' AS test_name,2000.00 AS amount
UNION ALL
SELECT 20 AS row_no,'Anti HAV IgM' AS test_name,1000.00 AS amount
UNION ALL
SELECT 21 AS row_no,'Anti-HBc' AS test_name,1300.00 AS amount
UNION ALL
SELECT 22 AS row_no,'Anti-HBe' AS test_name,1300.00 AS amount
UNION ALL
SELECT 23 AS row_no,'Anti-HCV (Ab)' AS test_name,600.00 AS amount
UNION ALL
SELECT 24 AS row_no,'Anti Nuclear Antibody (ANA)' AS test_name,800.00 AS amount
UNION ALL
SELECT 25 AS row_no,'Antinuclear Antibody (ANA) ( ELISA )' AS test_name,800.00 AS amount
UNION ALL
SELECT 26 AS row_no,'Anti-Phospholipid Antibody (APLA)' AS test_name,1700.00 AS amount
UNION ALL
SELECT 27 AS row_no,'Anti TPO' AS test_name,1400.00 AS amount
UNION ALL
SELECT 28 AS row_no,'APLA PROFILE (CLOT +SODIUM CITRATE)' AS test_name,5000.00 AS amount
UNION ALL
SELECT 29 AS row_no,'APTT' AS test_name,400.00 AS amount
UNION ALL
SELECT 30 AS row_no,'Ascitic Fluid Examination' AS test_name,500.00 AS amount
UNION ALL
SELECT 31 AS row_no,'ASO Titer' AS test_name,500.00 AS amount
UNION ALL
SELECT 32 AS row_no,'Aspergillus IgM Antibody' AS test_name,2800.00 AS amount
UNION ALL
SELECT 33 AS row_no,'B2 GLYCOPROTEIN IgM & Igg' AS test_name,1500.00 AS amount
UNION ALL
SELECT 34 AS row_no,'Band forms' AS test_name,0.00 AS amount
UNION ALL
SELECT 35 AS row_no,'Basic Full Body Checkup' AS test_name,0.00 AS amount
UNION ALL
SELECT 36 AS row_no,'Beta hCG' AS test_name,900.00 AS amount
UNION ALL
SELECT 37 AS row_no,'B-Galactomannan (Aspergillus Antigen)' AS test_name,4000.00 AS amount
UNION ALL
SELECT 38 AS row_no,'BILIRUBIN (TOTAL, DIRECT & INDIRECT)' AS test_name,300.00 AS amount
UNION ALL
SELECT 39 AS row_no,'Blasts' AS test_name,0.00 AS amount
UNION ALL
SELECT 40 AS row_no,'Blood C/S' AS test_name,1000.00 AS amount
UNION ALL
SELECT 41 AS row_no,'BLOOD GROUP' AS test_name,60.00 AS amount
UNION ALL
SELECT 42 AS row_no,'Blood R/E ( HB% ,TC ,DC , ESR )' AS test_name,250.00 AS amount
UNION ALL
SELECT 43 AS row_no,'Blood R/E ( HB% ,TLC ,DLC )' AS test_name,200.00 AS amount
UNION ALL
SELECT 44 AS row_no,'BLOOD SUGAR (FBS & PPBS)' AS test_name,100.00 AS amount
UNION ALL
SELECT 45 AS row_no,'Blood Sugar PP' AS test_name,50.00 AS amount
UNION ALL
SELECT 46 AS row_no,'BLOOD SUGAR (PP) ( 75 gm. Glucose intake)' AS test_name,50.00 AS amount
UNION ALL
SELECT 47 AS row_no,'BT' AS test_name,60.00 AS amount
UNION ALL
SELECT 48 AS row_no,'BT & CT' AS test_name,100.00 AS amount
UNION ALL
SELECT 49 AS row_no,'BUN (Blood Urea Nitrogen)' AS test_name,250.00 AS amount
UNION ALL
SELECT 50 AS row_no,'BUN / Creatinine Ratio' AS test_name,350.00 AS amount
UNION ALL
SELECT 51 AS row_no,'C4' AS test_name,1300.00 AS amount
UNION ALL
SELECT 52 AS row_no,'CA-125' AS test_name,1200.00 AS amount
UNION ALL
SELECT 53 AS row_no,'CA 15-3' AS test_name,1000.00 AS amount
UNION ALL
SELECT 54 AS row_no,'CA 19.9 - PANCREATIC CANCER MARKER' AS test_name,1500.00 AS amount
UNION ALL
SELECT 55 AS row_no,'CA 242' AS test_name,1000.00 AS amount
UNION ALL
SELECT 56 AS row_no,'CA 50' AS test_name,1000.00 AS amount
UNION ALL
SELECT 57 AS row_no,'CA 72-4' AS test_name,1100.00 AS amount
UNION ALL
SELECT 58 AS row_no,'Calcitonin' AS test_name,2000.00 AS amount
UNION ALL
SELECT 59 AS row_no,'CBC WITH ESR' AS test_name,400.00 AS amount
UNION ALL
SELECT 60 AS row_no,'CBC WITH PBS' AS test_name,450.00 AS amount
UNION ALL
SELECT 61 AS row_no,'CBC WITH PS' AS test_name,600.00 AS amount
UNION ALL
SELECT 62 AS row_no,'CEA' AS test_name,1000.00 AS amount
UNION ALL
SELECT 63 AS row_no,'Chikungunya' AS test_name,100.00 AS amount
UNION ALL
SELECT 64 AS row_no,'CK-MB' AS test_name,500.00 AS amount
UNION ALL
SELECT 65 AS row_no,'COLPOSCOPY' AS test_name,1500.00 AS amount
UNION ALL
SELECT 66 AS row_no,'Colposcopy with Cervical Biopsy' AS test_name,5000.00 AS amount
UNION ALL
SELECT 67 AS row_no,'Complement C3 (C3)' AS test_name,1300.00 AS amount
UNION ALL
SELECT 68 AS row_no,'Comprehensive Urea & Creatinine Analysis' AS test_name,400.00 AS amount
UNION ALL
SELECT 69 AS row_no,'C- PEPTIDE' AS test_name,1200.00 AS amount
UNION ALL
SELECT 70 AS row_no,'CPK' AS test_name,600.00 AS amount
UNION ALL
SELECT 71 AS row_no,'CPK-MB' AS test_name,500.00 AS amount
UNION ALL
SELECT 72 AS row_no,'CRP (Quantitative)' AS test_name,500.00 AS amount
UNION ALL
SELECT 73 AS row_no,'CSF Fluid Examination' AS test_name,600.00 AS amount
UNION ALL
SELECT 74 AS row_no,'CT' AS test_name,60.00 AS amount
UNION ALL
SELECT 75 AS row_no,'Culture and Sensitivity' AS test_name,500.00 AS amount
UNION ALL
SELECT 76 AS row_no,'D-Dimer' AS test_name,1500.00 AS amount
UNION ALL
SELECT 77 AS row_no,'DENGUE FEVER ANTIBODIES, IgG & IgM, SERUM (ELISA)' AS test_name,900.00 AS amount
UNION ALL
SELECT 78 AS row_no,'Dengue NS1 Antigen (ELISA)' AS test_name,900.00 AS amount
UNION ALL
SELECT 79 AS row_no,'DHEA' AS test_name,4000.00 AS amount
UNION ALL
SELECT 80 AS row_no,'Differential Leukocyte Count (Absolute count)' AS test_name,150.00 AS amount
UNION ALL
SELECT 81 AS row_no,'Direct Coomb''s Test' AS test_name,400.00 AS amount
UNION ALL
SELECT 82 AS row_no,'DLC' AS test_name,100.00 AS amount
UNION ALL
SELECT 83 AS row_no,'Drain Tip C/S' AS test_name,500.00 AS amount
UNION ALL
SELECT 84 AS row_no,'Dual Marker **' AS test_name,2500.00 AS amount
UNION ALL
SELECT 85 AS row_no,'DUAL MARKER TEST' AS test_name,2500.00 AS amount
UNION ALL
SELECT 86 AS row_no,'Echinococcus/ Hydatid Serology' AS test_name,2500.00 AS amount
UNION ALL
SELECT 87 AS row_no,'eGFR (Estimated Glomerular Filtration Rate)' AS test_name,500.00 AS amount
UNION ALL
SELECT 88 AS row_no,'ELECTROLYTES ( Na+,K+)' AS test_name,400.00 AS amount
UNION ALL
SELECT 89 AS row_no,'ELECTROLYTES ( NA+ , K+ ,CL-)' AS test_name,500.00 AS amount
UNION ALL
SELECT 90 AS row_no,'Electrolytes Panel' AS test_name,700.00 AS amount
UNION ALL
SELECT 91 AS row_no,'ESR (Westergren)' AS test_name,100.00 AS amount
UNION ALL
SELECT 92 AS row_no,'ESR (Wintrobe)' AS test_name,50.00 AS amount
UNION ALL
SELECT 93 AS row_no,'Estradiol ( e2)' AS test_name,1050.00 AS amount
UNION ALL
SELECT 94 AS row_no,'Fasting Blood Sugar' AS test_name,50.00 AS amount
UNION ALL
SELECT 95 AS row_no,'Ferritin' AS test_name,800.00 AS amount
UNION ALL
SELECT 96 AS row_no,'Fluid C/S' AS test_name,700.00 AS amount
UNION ALL
SELECT 97 AS row_no,'FNAC' AS test_name,1500.00 AS amount
UNION ALL
SELECT 98 AS row_no,'Free ß - Subunit of ß - HCG' AS test_name,0.00 AS amount
UNION ALL
SELECT 99 AS row_no,'FSH' AS test_name,600.00 AS amount
UNION ALL
SELECT 100 AS row_no,'FSH ,LH ,Prolactin, AMH' AS test_name,0.00 AS amount
UNION ALL
SELECT 101 AS row_no,'FT3' AS test_name,400.00 AS amount
UNION ALL
SELECT 102 AS row_no,'FT4' AS test_name,500.00 AS amount
UNION ALL
SELECT 103 AS row_no,'Fungai Stain' AS test_name,500.00 AS amount
UNION ALL
SELECT 104 AS row_no,'Fungal scraping smear' AS test_name,550.00 AS amount
UNION ALL
SELECT 105 AS row_no,'Fungal Stain' AS test_name,501.00 AS amount
UNION ALL
SELECT 106 AS row_no,'G6PD' AS test_name,900.00 AS amount
UNION ALL
SELECT 107 AS row_no,'GFR (Estimated Glomerular Filtration Rate)' AS test_name,300.00 AS amount
UNION ALL
SELECT 108 AS row_no,'GGT' AS test_name,450.00 AS amount
UNION ALL
SELECT 109 AS row_no,'Globulin' AS test_name,200.00 AS amount
UNION ALL
SELECT 110 AS row_no,'Gram''s Stain' AS test_name,300.00 AS amount
UNION ALL
SELECT 111 AS row_no,'GTT' AS test_name,250.00 AS amount
UNION ALL
SELECT 112 AS row_no,'H-ALB' AS test_name,800.00 AS amount
UNION ALL
SELECT 113 AS row_no,'HAV IgM' AS test_name,1000.00 AS amount
UNION ALL
SELECT 114 AS row_no,'HbA1c' AS test_name,500.00 AS amount
UNION ALL
SELECT 115 AS row_no,'HBeAg ((QUANTITIVE)' AS test_name,1300.00 AS amount
UNION ALL
SELECT 116 AS row_no,'HBsAg (ELFA )' AS test_name,800.00 AS amount
UNION ALL
SELECT 117 AS row_no,'HBsAg (Hepatitis B Surface Antigen)' AS test_name,0.00 AS amount
UNION ALL
SELECT 118 AS row_no,'HBs Antigen (Australia Antigen) Quantitative' AS test_name,800.00 AS amount
UNION ALL
SELECT 119 AS row_no,'HB, TLC, DLC, ESR' AS test_name,200.00 AS amount
UNION ALL
SELECT 120 AS row_no,'HBV DNA QUANTITATIVE (Taqman) REAL TIME PCR (EDTA & CLOTE)' AS test_name,6000.00 AS amount
UNION ALL
SELECT 121 AS row_no,'HBV DNA QUANTITATIVE ( VIRAL LOAD ) PCR(EDTA & CLOTE) (' AS test_name,6300.00 AS amount
UNION ALL
SELECT 122 AS row_no,'HBV DNA Viral Load – Quantitative (Real-Time PCR)' AS test_name,3500.00 AS amount
UNION ALL
SELECT 123 AS row_no,'Hct' AS test_name,150.00 AS amount
UNION ALL
SELECT 124 AS row_no,'HDL Cholesterol' AS test_name,300.00 AS amount
UNION ALL
SELECT 125 AS row_no,'Hemoglobin' AS test_name,80.00 AS amount
UNION ALL
SELECT 126 AS row_no,'HIV 1 & 2 Antigen/Antibody (p24)' AS test_name,800.00 AS amount
UNION ALL
SELECT 127 AS row_no,'HLA B27 (EDTA )' AS test_name,2200.00 AS amount
UNION ALL
SELECT 128 AS row_no,'HLA-B-27 (EDTA)' AS test_name,2300.00 AS amount
UNION ALL
SELECT 129 AS row_no,'HOMA-IR HOMA-IR (Beta Cell Function, and Insulin Sensitivity )' AS test_name,1250.00 AS amount
UNION ALL
SELECT 130 AS row_no,'HOMOCYSTEINE(CLOT)' AS test_name,1500.00 AS amount
UNION ALL
SELECT 131 AS row_no,'HPLC ( EDTA)' AS test_name,1350.00 AS amount
UNION ALL
SELECT 132 AS row_no,'IgE ( CLOT)' AS test_name,700.00 AS amount
UNION ALL
SELECT 133 AS row_no,'Indirect Coomb''s Test (CLOT)' AS test_name,700.00 AS amount
UNION ALL
SELECT 134 AS row_no,'Inhibin-B' AS test_name,2400.00 AS amount
UNION ALL
SELECT 135 AS row_no,'Insulin Growth Factor - I (IGF-I)' AS test_name,4200.00 AS amount
UNION ALL
SELECT 136 AS row_no,'Intact Parathyroid Hormone (iPTH)' AS test_name,2000.00 AS amount
UNION ALL
SELECT 137 AS row_no,'Interpretation' AS test_name,0.00 AS amount
UNION ALL
SELECT 138 AS row_no,'Iron' AS test_name,400.00 AS amount
UNION ALL
SELECT 139 AS row_no,'Iron Studies' AS test_name,1700.00 AS amount
UNION ALL
SELECT 140 AS row_no,'KARYOTYPE PERIPHERRAL BLOOD (SINGLE)' AS test_name,4300.00 AS amount
UNION ALL
SELECT 141 AS row_no,'Kidney Function Test (KFT)' AS test_name,1400.00 AS amount
UNION ALL
SELECT 142 AS row_no,'LDH' AS test_name,500.00 AS amount
UNION ALL
SELECT 143 AS row_no,'LDL Cholesterol' AS test_name,250.00 AS amount
UNION ALL
SELECT 144 AS row_no,'LDL / HDL' AS test_name,400.00 AS amount
UNION ALL
SELECT 145 AS row_no,'LFT' AS test_name,700.00 AS amount
UNION ALL
SELECT 146 AS row_no,'LH' AS test_name,600.00 AS amount
UNION ALL
SELECT 147 AS row_no,'Lipase' AS test_name,500.00 AS amount
UNION ALL
SELECT 148 AS row_no,'Lipid Profile' AS test_name,700.00 AS amount
UNION ALL
SELECT 149 AS row_no,'Lithium (LI)' AS test_name,900.00 AS amount
UNION ALL
SELECT 150 AS row_no,'LUPUS ANTICOAGULANT ( LA )' AS test_name,1600.00 AS amount
UNION ALL
SELECT 151 AS row_no,'Magnesium' AS test_name,500.00 AS amount
UNION ALL
SELECT 152 AS row_no,'Mantoux test' AS test_name,400.00 AS amount
UNION ALL
SELECT 153 AS row_no,'MCH' AS test_name,150.00 AS amount
UNION ALL
SELECT 154 AS row_no,'MCHC' AS test_name,150.00 AS amount
UNION ALL
SELECT 155 AS row_no,'MCV' AS test_name,150.00 AS amount
UNION ALL
SELECT 156 AS row_no,'Metamyelocytes' AS test_name,0.00 AS amount
UNION ALL
SELECT 157 AS row_no,'MF' AS test_name,1000.00 AS amount
UNION ALL
SELECT 158 AS row_no,'MOM (Free ß - Subunit of ß - HCG)' AS test_name,0.00 AS amount
UNION ALL
SELECT 159 AS row_no,'MOM (Nuchal Translucency (NT))' AS test_name,0.00 AS amount
UNION ALL
SELECT 160 AS row_no,'MOM (Pregnancy Associated Plasma Protein - A)' AS test_name,0.00 AS amount
UNION ALL
SELECT 161 AS row_no,'MP (Card Test)' AS test_name,150.00 AS amount
UNION ALL
SELECT 162 AS row_no,'MP (Microscopic)' AS test_name,150.00 AS amount
UNION ALL
SELECT 163 AS row_no,'MPV' AS test_name,150.00 AS amount
UNION ALL
SELECT 164 AS row_no,'Myelocytes' AS test_name,0.00 AS amount
UNION ALL
SELECT 165 AS row_no,'Non-HDL cholesterol' AS test_name,150.00 AS amount
UNION ALL
SELECT 166 AS row_no,'Non-invasive Prenatal Test (NIPT)******' AS test_name,10000.00 AS amount
UNION ALL
SELECT 167 AS row_no,'N-TERMINAL PRO B-TYPE NATRIURETIC PEPTIDE (NT-proBNP)' AS test_name,5.00 AS amount
UNION ALL
SELECT 168 AS row_no,'NT-pro BNP' AS test_name,1.00 AS amount
UNION ALL
SELECT 169 AS row_no,'NT-PRO BNP' AS test_name,3300.00 AS amount
UNION ALL
SELECT 170 AS row_no,'Nuchal Translucency (NT)' AS test_name,0.00 AS amount
UNION ALL
SELECT 171 AS row_no,'Occult Blood, Stool' AS test_name,150.00 AS amount
UNION ALL
SELECT 172 AS row_no,'PAP SMEAR' AS test_name,1100.00 AS amount
UNION ALL
SELECT 173 AS row_no,'Platelet' AS test_name,1.00 AS amount
UNION ALL
SELECT 174 AS row_no,'Platelet Count' AS test_name,150.00 AS amount
UNION ALL
SELECT 175 AS row_no,'Pleural Fluid Examination' AS test_name,500.00 AS amount
UNION ALL
SELECT 176 AS row_no,'Pregnancy Associated Plasma Protein - A' AS test_name,0.00 AS amount
UNION ALL
SELECT 177 AS row_no,'Pregnancy Profile - 1' AS test_name,1900.00 AS amount
UNION ALL
SELECT 178 AS row_no,'Pregnancy Profile - 2' AS test_name,2550.00 AS amount
UNION ALL
SELECT 179 AS row_no,'Pregnancy Profile - 3' AS test_name,1350.00 AS amount
UNION ALL
SELECT 180 AS row_no,'Preoperative' AS test_name,2200.00 AS amount
UNION ALL
SELECT 181 AS row_no,'PROCALCITONIN' AS test_name,2500.00 AS amount
UNION ALL
SELECT 182 AS row_no,'Products of Conception (POC) Karyotyping reflex to Fish ( 5 Probes ) (FISH)' AS test_name,5000.00 AS amount
UNION ALL
SELECT 183 AS row_no,'PROGESTERONE' AS test_name,1300.00 AS amount
UNION ALL
SELECT 184 AS row_no,'Promyelocytes' AS test_name,0.00 AS amount
UNION ALL
SELECT 185 AS row_no,'PROSTATE SPECIFIC ANTIGEN (FREE )- FPSA' AS test_name,1200.00 AS amount
UNION ALL
SELECT 186 AS row_no,'PROTEIN ELECTROPHORESIS BY SEBIA CAPILLARY' AS test_name,2.00 AS amount
UNION ALL
SELECT 187 AS row_no,'PSA ( Prostatic Specific Antigen Total )' AS test_name,900.00 AS amount
UNION ALL
SELECT 188 AS row_no,'P TIME WITH INR' AS test_name,350.00 AS amount
UNION ALL
SELECT 189 AS row_no,'PUS FOR CULTURE AND SENSITIVITY (C/S)' AS test_name,500.00 AS amount
UNION ALL
SELECT 190 AS row_no,'Quadruple Marker' AS test_name,3100.00 AS amount
UNION ALL
SELECT 191 AS row_no,'RBC MORPHOLOGY-' AS test_name,1.00 AS amount
UNION ALL
SELECT 192 AS row_no,'RBS' AS test_name,50.00 AS amount
UNION ALL
SELECT 193 AS row_no,'Renal Function Test (RFT)' AS test_name,1400.00 AS amount
UNION ALL
SELECT 194 AS row_no,'Report of Scraping Cytology' AS test_name,1500.00 AS amount
UNION ALL
SELECT 195 AS row_no,'REPORT ON THE ESTIMATION OF DOUBLE MARKER WITH GRAPH' AS test_name,2500.00 AS amount
UNION ALL
SELECT 196 AS row_no,'Reticulocyte Count' AS test_name,450.00 AS amount
UNION ALL
SELECT 197 AS row_no,'RF (Quantitative)' AS test_name,450.00 AS amount
UNION ALL
SELECT 198 AS row_no,'RK 39' AS test_name,2000.00 AS amount
UNION ALL
SELECT 199 AS row_no,'Rubella IgG' AS test_name,1200.00 AS amount
UNION ALL
SELECT 200 AS row_no,'Rubella IgG + IgM' AS test_name,1500.00 AS amount
UNION ALL
SELECT 201 AS row_no,'Rubella IgM' AS test_name,1050.00 AS amount
UNION ALL
SELECT 202 AS row_no,'Sample Collection Time' AS test_name,0.00 AS amount
UNION ALL
SELECT 203 AS row_no,'Scrub Typhus IgG' AS test_name,1000.00 AS amount
UNION ALL
SELECT 204 AS row_no,'Scrub Typhus IgM' AS test_name,1000.00 AS amount
UNION ALL
SELECT 205 AS row_no,'Scrub Typhus IgM & IgG CARD' AS test_name,1000.00 AS amount
UNION ALL
SELECT 206 AS row_no,'Semen Examination' AS test_name,400.00 AS amount
UNION ALL
SELECT 207 AS row_no,'Serology HCV, HbsAg, HIV1/2 ,VDRL' AS test_name,1630.00 AS amount
UNION ALL
SELECT 208 AS row_no,'SEROLOGY ( HIV, HBsAg , HCV )' AS test_name,1500.00 AS amount
UNION ALL
SELECT 209 AS row_no,'Serum Albumin' AS test_name,150.00 AS amount
UNION ALL
SELECT 210 AS row_no,'Serum Alkaline Phosphatase' AS test_name,200.00 AS amount
UNION ALL
SELECT 211 AS row_no,'Serum Amylase' AS test_name,500.00 AS amount
UNION ALL
SELECT 212 AS row_no,'Serum Bilirubin (Direct/Conjugated)' AS test_name,150.00 AS amount
UNION ALL
SELECT 213 AS row_no,'Serum Bilirubin (Indirect/Unconjugated)' AS test_name,100.00 AS amount
UNION ALL
SELECT 214 AS row_no,'Serum Bilirubin (Total)' AS test_name,150.00 AS amount
UNION ALL
SELECT 215 AS row_no,'Serum Calcium' AS test_name,300.00 AS amount
UNION ALL
SELECT 216 AS row_no,'Serum Chloride' AS test_name,200.00 AS amount
UNION ALL
SELECT 217 AS row_no,'SERUM CORTISOL (Test Conducted Using CLIA Technology )' AS test_name,1000.00 AS amount
UNION ALL
SELECT 218 AS row_no,'Serum Creatinine' AS test_name,150.00 AS amount
UNION ALL
SELECT 219 AS row_no,'Serum Electrolyte' AS test_name,400.00 AS amount
UNION ALL
SELECT 220 AS row_no,'Serum Phosphorus' AS test_name,520.00 AS amount
UNION ALL
SELECT 221 AS row_no,'Serum Potassium' AS test_name,300.00 AS amount
UNION ALL
SELECT 222 AS row_no,'Serum Prolactin' AS test_name,600.00 AS amount
UNION ALL
SELECT 223 AS row_no,'Serum Protein' AS test_name,200.00 AS amount
UNION ALL
SELECT 224 AS row_no,'Serum protein electrophoresis' AS test_name,1400.00 AS amount
UNION ALL
SELECT 225 AS row_no,'Serum Sodium' AS test_name,250.00 AS amount
UNION ALL
SELECT 226 AS row_no,'Serum Sodium & Potassium' AS test_name,400.00 AS amount
UNION ALL
SELECT 227 AS row_no,'Serum Urea' AS test_name,150.00 AS amount
UNION ALL
SELECT 228 AS row_no,'Serum Urea and Creatinine' AS test_name,300.00 AS amount
UNION ALL
SELECT 229 AS row_no,'SGOT' AS test_name,150.00 AS amount
UNION ALL
SELECT 230 AS row_no,'SGPT' AS test_name,150.00 AS amount
UNION ALL
SELECT 231 AS row_no,'Skin smear for AFB' AS test_name,600.00 AS amount
UNION ALL
SELECT 232 AS row_no,'Skin test for Leprosy' AS test_name,550.00 AS amount
UNION ALL
SELECT 233 AS row_no,'small biopsy tissue from cervical growth.' AS test_name,1200.00 AS amount
UNION ALL
SELECT 234 AS row_no,'SPUTUM CULTURE AND SENSITIVITY TEST' AS test_name,500.00 AS amount
UNION ALL
SELECT 235 AS row_no,'Stool C/S' AS test_name,550.00 AS amount
UNION ALL
SELECT 236 AS row_no,'Stool for Reducing Substance' AS test_name,250.00 AS amount
UNION ALL
SELECT 237 AS row_no,'Stool reducing substances' AS test_name,200.00 AS amount
UNION ALL
SELECT 238 AS row_no,'Stool Routine Examination' AS test_name,150.00 AS amount
UNION ALL
SELECT 239 AS row_no,'Swab C/S' AS test_name,600.00 AS amount
UNION ALL
SELECT 240 AS row_no,'T3' AS test_name,250.00 AS amount
UNION ALL
SELECT 241 AS row_no,'TB Gold (Heparin Vial (Green Top)' AS test_name,3500.00 AS amount
UNION ALL
SELECT 242 AS row_no,'Testosterone Free' AS test_name,1100.00 AS amount
UNION ALL
SELECT 243 AS row_no,'Testosterone Total' AS test_name,1000.00 AS amount
UNION ALL
SELECT 244 AS row_no,'TG / HDL' AS test_name,400.00 AS amount
UNION ALL
SELECT 245 AS row_no,'Throat C/S' AS test_name,550.00 AS amount
UNION ALL
SELECT 246 AS row_no,'Thyroglobulin Antibody (TgAb)' AS test_name,2000.00 AS amount
UNION ALL
SELECT 247 AS row_no,'Thyroglobulin (TG)' AS test_name,1800.00 AS amount
UNION ALL
SELECT 248 AS row_no,'THYROIDE RECEPTOR ANTIBODY' AS test_name,2500.00 AS amount
UNION ALL
SELECT 249 AS row_no,'THYROID PROFILE TSH, T4, T3' AS test_name,700.00 AS amount
UNION ALL
SELECT 250 AS row_no,'THYROXINE (T4)' AS test_name,250.00 AS amount
UNION ALL
SELECT 251 AS row_no,'TIBC' AS test_name,600.00 AS amount
UNION ALL
SELECT 252 AS row_no,'TLC' AS test_name,150.00 AS amount
UNION ALL
SELECT 253 AS row_no,'TLC DLC ESR' AS test_name,200.00 AS amount
UNION ALL
SELECT 254 AS row_no,'Torch profile' AS test_name,2600.00 AS amount
UNION ALL
SELECT 255 AS row_no,'Total Cholesterol' AS test_name,250.00 AS amount
UNION ALL
SELECT 256 AS row_no,'Total Iron Binding Capacity' AS test_name,1500.00 AS amount
UNION ALL
SELECT 257 AS row_no,'Total RBC Count' AS test_name,100.00 AS amount
UNION ALL
SELECT 258 AS row_no,'TO WHOM IT MY CONCERN' AS test_name,1.00 AS amount
UNION ALL
SELECT 259 AS row_no,'Toxo IgG' AS test_name,500.00 AS amount
UNION ALL
SELECT 260 AS row_no,'Toxo IgM' AS test_name,500.00 AS amount
UNION ALL
SELECT 261 AS row_no,'TPHA/TRPA' AS test_name,1200.00 AS amount
UNION ALL
SELECT 262 AS row_no,'Transferrin Saturation' AS test_name,0.00 AS amount
UNION ALL
SELECT 263 AS row_no,'Triglycerides' AS test_name,250.00 AS amount
UNION ALL
SELECT 264 AS row_no,'TRIIODOTHYRONINE (T3)' AS test_name,250.00 AS amount
UNION ALL
SELECT 265 AS row_no,'Triple Marker ***' AS test_name,2700.00 AS amount
UNION ALL
SELECT 266 AS row_no,'Troponin I' AS test_name,1600.00 AS amount
UNION ALL
SELECT 267 AS row_no,'TROPONIN T' AS test_name,1500.00 AS amount
UNION ALL
SELECT 268 AS row_no,'TSH' AS test_name,0.00 AS amount
UNION ALL
SELECT 269 AS row_no,'TSH(ELFA)' AS test_name,300.00 AS amount
UNION ALL
SELECT 270 AS row_no,'Typhidot Antibodies' AS test_name,500.00 AS amount
UNION ALL
SELECT 271 AS row_no,'TYPHI DOT IgG' AS test_name,500.00 AS amount
UNION ALL
SELECT 272 AS row_no,'TYPHI DOT IgM' AS test_name,500.00 AS amount
UNION ALL
SELECT 273 AS row_no,'UIBC - SERUM' AS test_name,1000.00 AS amount
UNION ALL
SELECT 274 AS row_no,'UPT' AS test_name,100.00 AS amount
UNION ALL
SELECT 275 AS row_no,'Urea / Creatinine Ratio' AS test_name,320.00 AS amount
UNION ALL
SELECT 276 AS row_no,'Uric Acid' AS test_name,200.00 AS amount
UNION ALL
SELECT 277 AS row_no,'URINE ALBUMIN CREATININE RATIO (ACR)' AS test_name,600.00 AS amount
UNION ALL
SELECT 278 AS row_no,'URINE C/S' AS test_name,500.00 AS amount
UNION ALL
SELECT 279 AS row_no,'Urine for creatinine' AS test_name,100.00 AS amount
UNION ALL
SELECT 280 AS row_no,'Urine for Ketone' AS test_name,150.00 AS amount
UNION ALL
SELECT 281 AS row_no,'Urine for Microalbumin' AS test_name,400.00 AS amount
UNION ALL
SELECT 282 AS row_no,'Urine for Protein' AS test_name,300.00 AS amount
UNION ALL
SELECT 283 AS row_no,'URINE PROTEIN TO CREATININE RATIO (UPCR)' AS test_name,700.00 AS amount
UNION ALL
SELECT 284 AS row_no,'Urine Routine Examination' AS test_name,200.00 AS amount
UNION ALL
SELECT 285 AS row_no,'Urine Sugar Fasting' AS test_name,50.00 AS amount
UNION ALL
SELECT 286 AS row_no,'Urine Sugar PP' AS test_name,100.00 AS amount
UNION ALL
SELECT 287 AS row_no,'Urine Sugar Random' AS test_name,100.00 AS amount
UNION ALL
SELECT 288 AS row_no,'Vaginal Swab C/S' AS test_name,500.00 AS amount
UNION ALL
SELECT 289 AS row_no,'VALPORIC ACID (SODIUM VALPROATE)' AS test_name,1000.00 AS amount
UNION ALL
SELECT 290 AS row_no,'VDRL' AS test_name,150.00 AS amount
UNION ALL
SELECT 291 AS row_no,'VITAMIN B12' AS test_name,1500.00 AS amount
UNION ALL
SELECT 292 AS row_no,'VITAMIN D3 (25-OH VITAMIN D)' AS test_name,1400.00 AS amount
UNION ALL
SELECT 293 AS row_no,'VLDL Cholesterol' AS test_name,200.00 AS amount
UNION ALL
SELECT 294 AS row_no,'WBC Count' AS test_name,150.00 AS amount
UNION ALL
SELECT 295 AS row_no,'WBC MORPHOLOGY-' AS test_name,1.00 AS amount
UNION ALL
SELECT 296 AS row_no,'Widal (Slide Method).' AS test_name,200.00 AS amount
UNION ALL
SELECT 297 AS row_no,'Zinc' AS test_name,1500.00 AS amount
) x
JOIN lab_tests t ON t.code=CONCAT('MEDIPOINT-',LPAD(x.row_no,4,'0'))
JOIN laboratories l ON l.id=t.laboratory_id AND l.code='CHB-LAB'
ON DUPLICATE KEY UPDATE source_test_name=VALUES(source_test_name),
  source_amount=VALUES(source_amount),price_review_required=VALUES(price_review_required);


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

