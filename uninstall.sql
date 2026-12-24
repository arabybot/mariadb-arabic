-- Removes the functions of arabic.sql from the database
DROP FUNCTION IF EXISTS arabic__shapes;
DROP FUNCTION IF EXISTS arabic_normalize;
DROP FUNCTION IF EXISTS arabic_strip_marks;
DROP FUNCTION IF EXISTS arabic_to_ascii_digits;
DROP FUNCTION IF EXISTS arabic_from_ascii_digits;
DROP FUNCTION IF EXISTS arabic_share;
DROP FUNCTION IF EXISTS arabic__country;
DROP FUNCTION IF EXISTS arabic__code;
DROP FUNCTION IF EXISTS arabic__possible;
DROP FUNCTION IF EXISTS arabic__national;
DROP FUNCTION IF EXISTS arabic__kind;
DROP FUNCTION IF EXISTS arabic__phone;
DROP FUNCTION IF EXISTS arabic_phone;
DROP FUNCTION IF EXISTS arabic_phone_country;
DROP FUNCTION IF EXISTS arabic_phone_is_mobile;
DROP FUNCTION IF EXISTS arabic_whatsapp_link;
