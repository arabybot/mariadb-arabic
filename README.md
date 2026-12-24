# arabic: Arabic text and phone numbers in MariaDB and MySQL

Customer lists from Arab countries hold the same person several times: `أحمد علي`, `احمد على`, `أحْمَد  علي`. The phone
numbers next to them are `0100 123 4567`, `٠١٠٠١٢٣٤٥٦٧` and `+20 100 123 4567`. These functions give each of them one form,
so that `GROUP BY`, `JOIN` and an index work.

```sql
SELECT arabic_normalize(name) AS person, arabic_phone(phone, 'EG') AS phone, COUNT(*) AS orders
FROM orders
GROUP BY 1, 2;
```

It is one file of stored functions. Nothing is installed on the server, so it also works on shared hosting.

## Why a collation is not enough

No collation of either server takes `أحمد` for `احمد`. Measured by `test/collations.sh` on MariaDB 10.6, 10.11, 11.4, 11.8 and
13.1 and on MySQL 8.0, 8.4 and 26.10. A collation gives the same answers on every version that has it:

| Written, also written | `general_ci` | `unicode_ci`, `unicode_520_ci` | `0900_ai_ci`, `uca1400_ai_ci` | `arabic_normalize` |
|---|---|---|---|---|
| `أحمد`, `احمد` | different | different | different | same |
| `على`, `علي` | different | different | different | same |
| `هبة`, `هبه` | different | different | different | same |
| `مُحَمَّد`, `محمد` | different | same | same | same |
| `محـــمد`, `محمد` | different | different | same | same |
| `٠١٠`, `010` | different | same | same | same |

`utf8mb4_0900_ai_ci` is the default of MySQL 8, `utf8mb4_uca1400_ai_ci` of the newest MariaDB, `utf8mb4_general_ci` of older
MariaDB versions.

## Install

```shell
git clone https://github.com/arabybot/mariadb-arabic
mariadb my_database < mariadb-arabic/arabic.sql
```

On MySQL the command is `mysql` instead of `mariadb`. Or open `arabic.sql` in phpMyAdmin under **Import**. The functions live in that database; `uninstall.sql` removes them.

The user needs the right `CREATE ROUTINE`. If the server writes a binary log, it may also ask for
`log_bin_trust_function_creators = 1` while the file runs. The functions read no table and write none.

## Functions

| Function | Gives |
|---|---|
| `arabic_normalize(text)` | One spelling, for matching: `مُحَمَّـد  أَحْمَد` → `محمد احمد` |
| `arabic_strip_marks(text)` | The text without vowel signs and tatweel, for showing: `الـعَـرَبِيَّة` → `العربية` |
| `arabic_to_ascii_digits(text)` | Arabic and Persian digits as 0-9: `١٬٢٥٠٫٧٥` → `1,250.75` |
| `arabic_from_ascii_digits(text)` | 0-9 as Arabic digits: `2026` → `٢٠٢٦` |
| `arabic_share(text)` | How much of the letters is Arabic, 0 to 1. `NULL` without letters |
| `arabic_phone(text, country)` | The number as `+201001234567`, or `NULL` when it is not one |
| `arabic_phone_country(text, country)` | The country of the number: `EG` |
| `arabic_phone_is_mobile(text, country)` | 1 for a mobile, 0 for a landline or a service, `NULL` when it is no number |
| `arabic_whatsapp_link(text, country, message)` | The address that opens a WhatsApp chat |

`arabic_normalize` is for comparing, not for showing: `فاطمة` comes back as `فاطمه`. It also turns the joined shapes that come
out of old programs and PDF files into letters: `ﻣﺤﻤﺪ` becomes `محمد`.

The country is a code (`EG`), a calling code (`20`, `+20`) or a name in Arabic, English or French (`مصر`, `Egypt`). It says how
to read a number that was written inside the country. A number that begins with `+` or `00` needs none: give `NULL`. The
answer is `NULL` when the text is not a number of one of the 22 Arab countries: too short, two numbers in one field, a number
from elsewhere. A correct number is not always one that is in use.

## An index on the name

Neither server allows stored functions in generated columns. Keep the key in a column of its own, and let two triggers write it:

```sql
ALTER TABLE customers ADD name_key VARCHAR(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin, ADD KEY (name_key);
UPDATE customers SET name_key = arabic_normalize(name);

CREATE TRIGGER customers_insert BEFORE INSERT ON customers FOR EACH ROW SET NEW.name_key = arabic_normalize(NEW.name);
CREATE TRIGGER customers_update BEFORE UPDATE ON customers FOR EACH ROW SET NEW.name_key = arabic_normalize(NEW.name);

SELECT * FROM customers WHERE name_key = arabic_normalize('احمد على');
```

## Tests

`sh test/run.sh -u root an_empty_database` runs more than 8,000 random texts and numbers. GitHub runs it on the eight versions
named above. Their answers come from
[the same functions in C++](https://github.com/arabybot/duckdb-arabic), which is the extension for DuckDB. There is
[one for PostgreSQL](https://github.com/arabybot/pg-arabic) too, and all three give the same answers.

`tools/write_sql.py` writes `arabic.sql` from `tools/arabic.sql.in` and the rules for phone numbers in `tools/regions.json`.

## Who makes this

[ArabyBot](https://arabybot.com/?lang=en), a platform for customer messages in Arabic on WhatsApp, Instagram and Messenger.
To check a list of numbers without a database, there is a
[phone number checker](https://arabybot.com/tools/arab-phone-number-checker?lang=en).
The functions are written and tested with the help of an AI assistant. Questions and faults: open an issue here.

MIT License. See `NOTICE` for the parts that come from others.
