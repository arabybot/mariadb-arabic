-- The cases of test/cases.tsv, with the answers of the same functions in C++ (github.com/arabybot/duckdb-arabic).
-- Run by test/run.sh in an empty database. The tables are not temporary: MySQL opens a temporary one only once in a query.
SET NAMES utf8mb4;
CREATE TABLE cases (
  what VARCHAR(10), written TEXT, more TEXT, expected TEXT
) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin;
LOAD DATA LOCAL INFILE 'test/cases.tsv' INTO TABLE cases CHARACTER SET utf8mb4 FIELDS TERMINATED BY '\t' LINES TERMINATED BY '\n';
CREATE TABLE answers AS SELECT *, CASE what
  WHEN 'normalize' THEN arabic_normalize(written)
  WHEN 'strip' THEN arabic_strip_marks(written)
  WHEN 'ascii' THEN arabic_to_ascii_digits(written)
  WHEN 'arabic' THEN arabic_from_ascii_digits(written)
  WHEN 'share' THEN COALESCE(ROUND(arabic_share(written), 4), '-')
  WHEN 'phone' THEN COALESCE(CONCAT(arabic_phone_country(written, more), ' ', SUBSTRING(arabic_phone(written, more), 2),
    IF(arabic_phone_is_mobile(written, more), ' m', ' o')), '-')
  WHEN 'link' THEN arabic_whatsapp_link(written, 'EG', more)
END AS got FROM cases;
CREATE TABLE wrong AS SELECT * FROM answers
WHERE NOT got <=> IF(what = 'share' AND expected <> '-', ROUND(expected, 4), expected);
SELECT what, written, more, expected, got FROM wrong LIMIT 20;

-- By hand
CREATE TABLE facts (fact VARCHAR(80), holds BOOLEAN);
INSERT INTO facts VALUES
  ('names', arabic_normalize('مُحَمَّـد  أَحْمَد') = arabic_normalize('محمد احمد')),
  ('marks', arabic_strip_marks('الـعَـرَبِيَّة') = 'العربية'),
  ('digits', arabic_to_ascii_digits('١٬٢٥٠٫٧٥') = '1,250.75' AND arabic_from_ascii_digits('2026') = '٢٠٢٦'),
  ('share', arabic_share('أهلًا') = 1 AND arabic_share('OK تمام') > 0.6 AND arabic_share('12') IS NULL),
  ('mobile', arabic_phone('0100 123 4567', 'EG') = '+201001234567' AND arabic_phone_is_mobile('0100 123 4567', 'EG')),
  ('country by name', arabic_phone('٠٥٠١٢٣٤٥٦٧', 'السعودية') = '+966501234567' AND arabic_phone('0501234567', 'Saudi Arabia') = '+966501234567'),
  ('country by code', arabic_phone('0501234567', '+966') = '+966501234567' AND arabic_phone('0501234567', '00966') = '+966501234567'),
  ('no country needed', arabic_phone('+971501234567', NULL) = '+971501234567' AND arabic_phone_country('+971501234567', '') = 'AE'),
  ('no country known', arabic_phone('0100 123 4567', NULL) IS NULL),
  ('landline', arabic_phone_is_mobile('02 2391 2345', 'EG') = 0),
  ('too short', arabic_phone('0100 123 456', 'EG') IS NULL AND arabic_phone_is_mobile('0100 123 456', 'EG') IS NULL),
  ('null', arabic_phone(NULL, 'EG') IS NULL AND arabic_normalize(NULL) IS NULL AND arabic_whatsapp_link(NULL, NULL, NULL) IS NULL),
  ('lines', arabic_phone('0100 123 4567\n', 'EG') IS NOT NULL AND arabic_phone('0100 123 4567\n0111 222 3333', 'EG') IS NULL),
  ('link', arabic_whatsapp_link('0100 123 4567', 'EG', ' أهلًا & 100%\n') = 'https://wa.me/201001234567?text=%D8%A3%D9%87%D9%84%D9%8B%D8%A7%20%26%20100%25'),
  ('link without a message', arabic_whatsapp_link('0100 123 4567', 'EG', ' ') = 'https://wa.me/201001234567');

-- In a table: a trigger keeps the key, and the index is used
CREATE TABLE customers (id INT AUTO_INCREMENT PRIMARY KEY, name VARCHAR(200) NOT NULL, name_key VARCHAR(200), KEY (name_key)) CHARACTER SET utf8mb4;
CREATE TRIGGER customers_insert BEFORE INSERT ON customers FOR EACH ROW SET NEW.name_key = arabic_normalize(NEW.name);
CREATE TRIGGER customers_update BEFORE UPDATE ON customers FOR EACH ROW SET NEW.name_key = arabic_normalize(NEW.name);
INSERT INTO customers (name) VALUES ('أحمد عليّ'), ('هدى'), ('منى سالم');
UPDATE customers SET name = 'مُنَى سالم' WHERE name = 'منى سالم';
INSERT INTO facts VALUES
  ('trigger', (SELECT COUNT(*) FROM customers WHERE name_key = arabic_normalize('احمد على')) = 1),
  ('trigger on update', (SELECT COUNT(*) FROM customers WHERE name_key = arabic_normalize('مني سالم')) = 1);
DROP TABLE customers;

SELECT fact AS failed FROM facts WHERE holds IS NOT TRUE;
SELECT IF((SELECT COUNT(*) FROM wrong) = 0 AND (SELECT COUNT(*) FROM facts WHERE holds IS NOT TRUE) = 0
  AND (SELECT COUNT(*) FROM answers) > 8000 AND (SELECT COUNT(*) FROM answers WHERE what = 'phone' AND got <> '-') > 1500,
  'PASS', 'FAIL') AS result, (SELECT COUNT(*) FROM answers) AS cases, (SELECT COUNT(*) FROM wrong) AS wrong, VERSION() AS version;
DROP TABLE cases, answers, wrong, facts;
