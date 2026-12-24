-- arabic 1.0.0: Arabic text and phone numbers in MariaDB. https://github.com/arabybot/mariadb-arabic
-- Run it in the database that shall have the functions:  mariadb my_database < arabic.sql
-- Everything here is SQL. Nothing is installed on the server. This file is written by tools/write_sql.py.

SET NAMES utf8mb4;
SET @arabic_sql_mode = @@SESSION.sql_mode, SESSION sql_mode = 'STRICT_ALL_TABLES';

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

DELIMITER $$

-- ---------------------------------------------------------------- text

-- The joined shapes of old programs and PDF files, as the letters they stand for
CREATE FUNCTION arabic__shapes(written TEXT CHARACTER SET utf8mb4 COLLATE utf8mb4_bin)
RETURNS TEXT CHARACTER SET utf8mb4 COLLATE utf8mb4_bin
DETERMINISTIC NO SQL SQL SECURITY INVOKER
BEGIN
  DECLARE shapes TEXT CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT ';ﭐ=ٱ;ﭑ=ٱ;ﭒ=ٻ;ﭓ=ٻ;ﭔ=ٻ;ﭕ=ٻ;ﭖ=پ;ﭗ=پ;ﭘ=پ;ﭙ=پ;ﭚ=ڀ;ﭛ=ڀ;ﭜ=ڀ;ﭝ=ڀ;ﭞ=ٺ;ﭟ=ٺ;ﭠ=ٺ;ﭡ=ٺ;ﭢ=ٿ;ﭣ=ٿ;ﭤ=ٿ;ﭥ=ٿ;ﭦ=ٹ;ﭧ=ٹ;ﭨ=ٹ;ﭩ=ٹ;ﭪ=ڤ;ﭫ=ڤ;ﭬ=ڤ;ﭭ=ڤ;ﭮ=ڦ;ﭯ=ڦ;ﭰ=ڦ;ﭱ=ڦ;ﭲ=ڄ;ﭳ=ڄ;ﭴ=ڄ;ﭵ=ڄ;ﭶ=ڃ;ﭷ=ڃ;ﭸ=ڃ;ﭹ=ڃ;ﭺ=چ;ﭻ=چ;ﭼ=چ;ﭽ=چ;ﭾ=ڇ;ﭿ=ڇ;ﮀ=ڇ;ﮁ=ڇ;ﮂ=ڍ;ﮃ=ڍ;ﮄ=ڌ;ﮅ=ڌ;ﮆ=ڎ;ﮇ=ڎ;ﮈ=ڈ;ﮉ=ڈ;ﮊ=ژ;ﮋ=ژ;ﮌ=ڑ;ﮍ=ڑ;ﮎ=ک;ﮏ=ک;ﮐ=ک;ﮑ=ک;ﮒ=گ;ﮓ=گ;ﮔ=گ;ﮕ=گ;ﮖ=ڳ;ﮗ=ڳ;ﮘ=ڳ;ﮙ=ڳ;ﮚ=ڱ;ﮛ=ڱ;ﮜ=ڱ;ﮝ=ڱ;ﮞ=ں;ﮟ=ں;ﮠ=ڻ;ﮡ=ڻ;ﮢ=ڻ;ﮣ=ڻ;ﮤ=ۀ;ﮥ=ۀ;ﮦ=ہ;ﮧ=ہ;ﮨ=ہ;ﮩ=ہ;ﮪ=ھ;ﮫ=ھ;ﮬ=ھ;ﮭ=ھ;ﮮ=ے;ﮯ=ے;ﮰ=ۓ;ﮱ=ۓ;ﯓ=ڭ;ﯔ=ڭ;ﯕ=ڭ;ﯖ=ڭ;ﯗ=ۇ;ﯘ=ۇ;ﯙ=ۆ;ﯚ=ۆ;ﯛ=ۈ;ﯜ=ۈ;ﯝ=ۇٴ;ﯞ=ۋ;ﯟ=ۋ;ﯠ=ۅ;ﯡ=ۅ;ﯢ=ۉ;ﯣ=ۉ;ﯤ=ې;ﯥ=ې;ﯦ=ې;ﯧ=ې;ﯨ=ى;ﯩ=ى;ﯪ=ئا;ﯫ=ئا;ﯬ=ئە;ﯭ=ئە;ﯮ=ئو;ﯯ=ئو;ﯰ=ئۇ;ﯱ=ئۇ;ﯲ=ئۆ;ﯳ=ئۆ;ﯴ=ئۈ;ﯵ=ئۈ;ﯶ=ئې;ﯷ=ئې;ﯸ=ئې;ﯹ=ئى;ﯺ=ئى;ﯻ=ئى;ﯼ=ی;ﯽ=ی;ﯾ=ی;ﯿ=ی;ﰀ=ئج;ﰁ=ئح;ﰂ=ئم;ﰃ=ئى;ﰄ=ئي;ﰅ=بج;ﰆ=بح;ﰇ=بخ;ﰈ=بم;ﰉ=بى;ﰊ=بي;ﰋ=تج;ﰌ=تح;ﰍ=تخ;ﰎ=تم;ﰏ=تى;ﰐ=تي;ﰑ=ثج;ﰒ=ثم;ﰓ=ثى;ﰔ=ثي;ﰕ=جح;ﰖ=جم;ﰗ=حج;ﰘ=حم;ﰙ=خج;ﰚ=خح;ﰛ=خم;ﰜ=سج;ﰝ=سح;ﰞ=سخ;ﰟ=سم;ﰠ=صح;ﰡ=صم;ﰢ=ضج;ﰣ=ضح;ﰤ=ضخ;ﰥ=ضم;ﰦ=طح;ﰧ=طم;ﰨ=ظم;ﰩ=عج;ﰪ=عم;ﰫ=غج;ﰬ=غم;ﰭ=فج;ﰮ=فح;ﰯ=فخ;ﰰ=فم;ﰱ=فى;ﰲ=في;ﰳ=قح;ﰴ=قم;ﰵ=قى;ﰶ=قي;ﰷ=كا;ﰸ=كج;ﰹ=كح;ﰺ=كخ;ﰻ=كل;ﰼ=كم;ﰽ=كى;ﰾ=كي;ﰿ=لج;ﱀ=لح;ﱁ=لخ;ﱂ=لم;ﱃ=لى;ﱄ=لي;ﱅ=مج;ﱆ=مح;ﱇ=مخ;ﱈ=مم;ﱉ=مى;ﱊ=مي;ﱋ=نج;ﱌ=نح;ﱍ=نخ;ﱎ=نم;ﱏ=نى;ﱐ=ني;ﱑ=هج;ﱒ=هم;ﱓ=هى;ﱔ=هي;ﱕ=يج;ﱖ=يح;ﱗ=يخ;ﱘ=يم;ﱙ=يى;ﱚ=يي;ﱛ=ذٰ;ﱜ=رٰ;ﱝ=ىٰ;ﱞ=ٌّ;ﱟ=ٍّ;ﱠ=َّ;ﱡ=ُّ;ﱢ=ِّ;ﱣ=ّٰ;ﱤ=ئر;ﱥ=ئز;ﱦ=ئم;ﱧ=ئن;ﱨ=ئى;ﱩ=ئي;ﱪ=بر;ﱫ=بز;ﱬ=بم;ﱭ=بن;ﱮ=بى;ﱯ=بي;ﱰ=تر;ﱱ=تز;ﱲ=تم;ﱳ=تن;ﱴ=تى;ﱵ=تي;ﱶ=ثر;ﱷ=ثز;ﱸ=ثم;ﱹ=ثن;ﱺ=ثى;ﱻ=ثي;ﱼ=فى;ﱽ=في;ﱾ=قى;ﱿ=قي;ﲀ=كا;ﲁ=كل;ﲂ=كم;ﲃ=كى;ﲄ=كي;ﲅ=لم;ﲆ=لى;ﲇ=لي;ﲈ=ما;ﲉ=مم;ﲊ=نر;ﲋ=نز;ﲌ=نم;ﲍ=نن;ﲎ=نى;ﲏ=ني;ﲐ=ىٰ;ﲑ=ير;ﲒ=يز;ﲓ=يم;ﲔ=ين;ﲕ=يى;ﲖ=يي;ﲗ=ئج;ﲘ=ئح;ﲙ=ئخ;ﲚ=ئم;ﲛ=ئه;ﲜ=بج;ﲝ=بح;ﲞ=بخ;ﲟ=بم;ﲠ=به;ﲡ=تج;ﲢ=تح;ﲣ=تخ;ﲤ=تم;ﲥ=ته;ﲦ=ثم;ﲧ=جح;ﲨ=جم;ﲩ=حج;ﲪ=حم;ﲫ=خج;ﲬ=خم;ﲭ=سج;ﲮ=سح;ﲯ=سخ;ﲰ=سم;ﲱ=صح;ﲲ=صخ;ﲳ=صم;ﲴ=ضج;ﲵ=ضح;ﲶ=ضخ;ﲷ=ضم;ﲸ=طح;ﲹ=ظم;ﲺ=عج;ﲻ=عم;ﲼ=غج;ﲽ=غم;ﲾ=فج;ﲿ=فح;ﳀ=فخ;ﳁ=فم;ﳂ=قح;ﳃ=قم;ﳄ=كج;ﳅ=كح;ﳆ=كخ;ﳇ=كل;ﳈ=كم;ﳉ=لج;ﳊ=لح;ﳋ=لخ;ﳌ=لم;ﳍ=له;ﳎ=مج;ﳏ=مح;ﳐ=مخ;ﳑ=مم;ﳒ=نج;ﳓ=نح;ﳔ=نخ;ﳕ=نم;ﳖ=نه;ﳗ=هج;ﳘ=هم;ﳙ=هٰ;ﳚ=يج;ﳛ=يح;ﳜ=يخ;ﳝ=يم;ﳞ=يه;ﳟ=ئم;ﳠ=ئه;ﳡ=بم;ﳢ=به;ﳣ=تم;ﳤ=ته;ﳥ=ثم;ﳦ=ثه;ﳧ=سم;ﳨ=سه;ﳩ=شم;ﳪ=شه;ﳫ=كل;ﳬ=كم;ﳭ=لم;ﳮ=نم;ﳯ=نه;ﳰ=يم;ﳱ=يه;ﳲ=ـَّ;ﳳ=ـُّ;ﳴ=ـِّ;ﳵ=طى;ﳶ=طي;ﳷ=عى;ﳸ=عي;ﳹ=غى;ﳺ=غي;ﳻ=سى;ﳼ=سي;ﳽ=شى;ﳾ=شي;ﳿ=حى;ﴀ=حي;ﴁ=جى;ﴂ=جي;ﴃ=خى;ﴄ=خي;ﴅ=صى;ﴆ=صي;ﴇ=ضى;ﴈ=ضي;ﴉ=شج;ﴊ=شح;ﴋ=شخ;ﴌ=شم;ﴍ=شر;ﴎ=سر;ﴏ=صر;ﴐ=ضر;ﴑ=طى;ﴒ=طي;ﴓ=عى;ﴔ=عي;ﴕ=غى;ﴖ=غي;ﴗ=سى;ﴘ=سي;ﴙ=شى;ﴚ=شي;ﴛ=حى;ﴜ=حي;ﴝ=جى;ﴞ=جي;ﴟ=خى;ﴠ=خي;ﴡ=صى;ﴢ=صي;ﴣ=ضى;ﴤ=ضي;ﴥ=شج;ﴦ=شح;ﴧ=شخ;ﴨ=شم;ﴩ=شر;ﴪ=سر;ﴫ=صر;ﴬ=ضر;ﴭ=شج;ﴮ=شح;ﴯ=شخ;ﴰ=شم;ﴱ=سه;ﴲ=شه;ﴳ=طم;ﴴ=سج;ﴵ=سح;ﴶ=سخ;ﴷ=شج;ﴸ=شح;ﴹ=شخ;ﴺ=طم;ﴻ=ظم;ﴼ=اً;ﴽ=اً;ﵐ=تجم;ﵑ=تحج;ﵒ=تحج;ﵓ=تحم;ﵔ=تخم;ﵕ=تمج;ﵖ=تمح;ﵗ=تمخ;ﵘ=جمح;ﵙ=جمح;ﵚ=حمي;ﵛ=حمى;ﵜ=سحج;ﵝ=سجح;ﵞ=سجى;ﵟ=سمح;ﵠ=سمح;ﵡ=سمج;ﵢ=سمم;ﵣ=سمم;ﵤ=صحح;ﵥ=صحح;ﵦ=صمم;ﵧ=شحم;ﵨ=شحم;ﵩ=شجي;ﵪ=شمخ;ﵫ=شمخ;ﵬ=شمم;ﵭ=شمم;ﵮ=ضحى;ﵯ=ضخم;ﵰ=ضخم;ﵱ=طمح;ﵲ=طمح;ﵳ=طمم;ﵴ=طمي;ﵵ=عجم;ﵶ=عمم;ﵷ=عمم;ﵸ=عمى;ﵹ=غمم;ﵺ=غمي;ﵻ=غمى;ﵼ=فخم;ﵽ=فخم;ﵾ=قمح;ﵿ=قمم;ﶀ=لحم;ﶁ=لحي;ﶂ=لحى;ﶃ=لجج;ﶄ=لجج;ﶅ=لخم;ﶆ=لخم;ﶇ=لمح;ﶈ=لمح;ﶉ=محج;ﶊ=محم;ﶋ=محي;ﶌ=مجح;ﶍ=مجم;ﶎ=مخج;ﶏ=مخم;ﶒ=مجخ;ﶓ=همج;ﶔ=همم;ﶕ=نحم;ﶖ=نحى;ﶗ=نجم;ﶘ=نجم;ﶙ=نجى;ﶚ=نمي;ﶛ=نمى;ﶜ=يمم;ﶝ=يمم;ﶞ=بخي;ﶟ=تجي;ﶠ=تجى;ﶡ=تخي;ﶢ=تخى;ﶣ=تمي;ﶤ=تمى;ﶥ=جمي;ﶦ=جحى;ﶧ=جمى;ﶨ=سخى;ﶩ=صحي;ﶪ=شحي;ﶫ=ضحي;ﶬ=لجي;ﶭ=لمي;ﶮ=يحي;ﶯ=يجي;ﶰ=يمي;ﶱ=ممي;ﶲ=قمي;ﶳ=نحي;ﶴ=قمح;ﶵ=لحم;ﶶ=عمي;ﶷ=كمي;ﶸ=نجح;ﶹ=مخي;ﶺ=لجم;ﶻ=كمم;ﶼ=لجم;ﶽ=نجح;ﶾ=جحي;ﶿ=حجي;ﷀ=مجي;ﷁ=فمي;ﷂ=بحي;ﷃ=كمم;ﷄ=عجم;ﷅ=صمم;ﷆ=سخي;ﷇ=نجي;ﷰ=صلے;ﷱ=قلے;ﷲ=الله;ﷳ=اكبر;ﷴ=محمد;ﷵ=صلعم;ﷶ=رسول;ﷷ=عليه;ﷸ=وسلم;ﷹ=صلى;ﷺ=صلى الله عليه وسلم;ﷻ=جل جلاله;﷼=ریال;ﹰ=ً;ﹱ=ـً;ﹲ=ٌ;ﹴ=ٍ;ﹶ=َ;ﹷ=ـَ;ﹸ=ُ;ﹹ=ـُ;ﹺ=ِ;ﹻ=ـِ;ﹼ=ّ;ﹽ=ـّ;ﹾ=ْ;ﹿ=ـْ;ﺀ=ء;ﺁ=آ;ﺂ=آ;ﺃ=أ;ﺄ=أ;ﺅ=ؤ;ﺆ=ؤ;ﺇ=إ;ﺈ=إ;ﺉ=ئ;ﺊ=ئ;ﺋ=ئ;ﺌ=ئ;ﺍ=ا;ﺎ=ا;ﺏ=ب;ﺐ=ب;ﺑ=ب;ﺒ=ب;ﺓ=ة;ﺔ=ة;ﺕ=ت;ﺖ=ت;ﺗ=ت;ﺘ=ت;ﺙ=ث;ﺚ=ث;ﺛ=ث;ﺜ=ث;ﺝ=ج;ﺞ=ج;ﺟ=ج;ﺠ=ج;ﺡ=ح;ﺢ=ح;ﺣ=ح;ﺤ=ح;ﺥ=خ;ﺦ=خ;ﺧ=خ;ﺨ=خ;ﺩ=د;ﺪ=د;ﺫ=ذ;ﺬ=ذ;ﺭ=ر;ﺮ=ر;ﺯ=ز;ﺰ=ز;ﺱ=س;ﺲ=س;ﺳ=س;ﺴ=س;ﺵ=ش;ﺶ=ش;ﺷ=ش;ﺸ=ش;ﺹ=ص;ﺺ=ص;ﺻ=ص;ﺼ=ص;ﺽ=ض;ﺾ=ض;ﺿ=ض;ﻀ=ض;ﻁ=ط;ﻂ=ط;ﻃ=ط;ﻄ=ط;ﻅ=ظ;ﻆ=ظ;ﻇ=ظ;ﻈ=ظ;ﻉ=ع;ﻊ=ع;ﻋ=ع;ﻌ=ع;ﻍ=غ;ﻎ=غ;ﻏ=غ;ﻐ=غ;ﻑ=ف;ﻒ=ف;ﻓ=ف;ﻔ=ف;ﻕ=ق;ﻖ=ق;ﻗ=ق;ﻘ=ق;ﻙ=ك;ﻚ=ك;ﻛ=ك;ﻜ=ك;ﻝ=ل;ﻞ=ل;ﻟ=ل;ﻠ=ل;ﻡ=م;ﻢ=م;ﻣ=م;ﻤ=م;ﻥ=ن;ﻦ=ن;ﻧ=ن;ﻨ=ن;ﻩ=ه;ﻪ=ه;ﻫ=ه;ﻬ=ه;ﻭ=و;ﻮ=و;ﻯ=ى;ﻰ=ى;ﻱ=ي;ﻲ=ي;ﻳ=ي;ﻴ=ي;ﻵ=لآ;ﻶ=لآ;ﻷ=لأ;ﻸ=لأ;ﻹ=لإ;ﻺ=لإ;ﻻ=لا;ﻼ=لا;';
  DECLARE plain TEXT CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT '';
  DECLARE sign VARCHAR(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin;
  DECLARE at INT DEFAULT 1;
  DECLARE found INT;
  WHILE at <= CHAR_LENGTH(written) DO
    SET sign = SUBSTRING(written, at, 1);
    SET found = IF(sign REGEXP '[\\x{FB50}-\\x{FDFF}\\x{FE70}-\\x{FEFC}]', LOCATE(CONCAT(';', sign, '='), shapes), 0);
    SET plain = CONCAT(plain, IF(found = 0, sign, SUBSTRING_INDEX(SUBSTRING(shapes, found + 3, 40), ';', 1)));
    SET at = at + 1;
  END WHILE;
  RETURN plain;
END $$

-- One spelling of an Arabic text, for matching and for indexes
CREATE FUNCTION arabic_normalize(written TEXT CHARACTER SET utf8mb4 COLLATE utf8mb4_bin)
RETURNS TEXT CHARACTER SET utf8mb4 COLLATE utf8mb4_bin
DETERMINISTIC NO SQL SQL SECURITY INVOKER
BEGIN
  DECLARE plain TEXT CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT written;
  IF plain REGEXP '[\\x{FB50}-\\x{FDFF}\\x{FE70}-\\x{FEFC}]' THEN
    SET plain = arabic__shapes(plain);
  END IF;
  -- vowel signs, tatweel, marks of direction
  SET plain = REGEXP_REPLACE(plain, '[\\x{0610}-\\x{061A}\\x{061C}\\x{0640}\\x{064B}-\\x{065F}\\x{0670}\\x{06D6}-\\x{06DC}\\x{06DF}-\\x{06E4}\\x{06E7}\\x{06E8}\\x{06EA}-\\x{06ED}\\x{08CA}-\\x{08E1}\\x{08E3}-\\x{08FF}\\x{00AD}\\x{200B}-\\x{200F}\\x{202A}-\\x{202E}\\x{2060}-\\x{2069}\\x{FEFF}]+', '');
  -- letters that people write for one another, and the digits
  SET plain = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(plain, 'آ', 'ا'), 'أ', 'ا'), 'إ', 'ا'), 'ٱ', 'ا'), 'ى', 'ي'), 'ی', 'ي'), 'ې', 'ي'), 'ئ', 'ي'), 'ؤ', 'و'), 'ک', 'ك'), 'ة', 'ه'), 'ھ', 'ه'), 'ہ', 'ه'), 'ە', 'ه'), '٫', '.'), '٬', ','), '٠', '0'), '۰', '0'), '０', '0'), '١', '1'), '۱', '1'), '１', '1'), '٢', '2'), '۲', '2'), '２', '2'), '٣', '3'), '۳', '3'), '３', '3'), '٤', '4'), '۴', '4'), '４', '4'), '٥', '5'), '۵', '5'), '５', '5'), '٦', '6'), '۶', '6'), '６', '6'), '٧', '7'), '۷', '7'), '７', '7'), '٨', '8'), '۸', '8'), '８', '8'), '٩', '9'), '۹', '9'), '９', '9');
  RETURN TRIM(REGEXP_REPLACE(plain, '[\\x{0009}-\\x{000D}\\x{0020}\\x{0085}\\x{00A0}\\x{2000}-\\x{200A}\\x{2028}\\x{2029}\\x{202F}\\x{205F}\\x{3000}]+', ' '));
END $$

-- The text without vowel signs and tatweel
CREATE FUNCTION arabic_strip_marks(written TEXT CHARACTER SET utf8mb4 COLLATE utf8mb4_bin)
RETURNS TEXT CHARACTER SET utf8mb4 COLLATE utf8mb4_bin
DETERMINISTIC NO SQL SQL SECURITY INVOKER
RETURN REGEXP_REPLACE(written, '[\\x{0610}-\\x{061A}\\x{0640}\\x{064B}-\\x{065F}\\x{0670}\\x{06D6}-\\x{06DC}\\x{06DF}-\\x{06E4}\\x{06E7}\\x{06E8}\\x{06EA}-\\x{06ED}\\x{08CA}-\\x{08E1}\\x{08E3}-\\x{08FF}]+', '') $$

-- Arabic and Persian digits as 0-9
CREATE FUNCTION arabic_to_ascii_digits(written TEXT CHARACTER SET utf8mb4 COLLATE utf8mb4_bin)
RETURNS TEXT CHARACTER SET utf8mb4 COLLATE utf8mb4_bin
DETERMINISTIC NO SQL SQL SECURITY INVOKER
RETURN REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(written, '٫', '.'), '٬', ','), '٠', '0'), '۰', '0'), '０', '0'), '١', '1'), '۱', '1'), '１', '1'), '٢', '2'), '۲', '2'), '２', '2'), '٣', '3'), '۳', '3'), '３', '3'), '٤', '4'), '۴', '4'), '４', '4'), '٥', '5'), '۵', '5'), '５', '5'), '٦', '6'), '۶', '6'), '６', '6'), '٧', '7'), '۷', '7'), '７', '7'), '٨', '8'), '۸', '8'), '８', '8'), '٩', '9'), '۹', '9'), '９', '9') $$

-- 0-9 as Arabic digits
CREATE FUNCTION arabic_from_ascii_digits(written TEXT CHARACTER SET utf8mb4 COLLATE utf8mb4_bin)
RETURNS TEXT CHARACTER SET utf8mb4 COLLATE utf8mb4_bin
DETERMINISTIC NO SQL SQL SECURITY INVOKER
RETURN REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(written, '0', '٠'), '1', '١'), '2', '٢'), '3', '٣'), '4', '٤'), '5', '٥'), '6', '٦'), '7', '٧'), '8', '٨'), '9', '٩') $$

-- How much of the letters is Arabic, 0 to 1
CREATE FUNCTION arabic_share(written TEXT CHARACTER SET utf8mb4 COLLATE utf8mb4_bin)
RETURNS DOUBLE
DETERMINISTIC NO SQL SQL SECURITY INVOKER
BEGIN
  DECLARE arabic INT DEFAULT CHAR_LENGTH(REGEXP_REPLACE(written, '[^\\x{0620}-\\x{063F}\\x{0641}-\\x{064A}\\x{066E}\\x{066F}\\x{0671}-\\x{06D3}\\x{06D5}\\x{06EE}\\x{06EF}\\x{06FA}-\\x{06FF}\\x{0750}-\\x{077F}\\x{0870}-\\x{0887}\\x{08A0}-\\x{08C9}\\x{FB50}-\\x{FBB1}\\x{FBD3}-\\x{FD3D}\\x{FD50}-\\x{FDFB}\\x{FE70}-\\x{FEFC}]+', ''));
  DECLARE other INT DEFAULT CHAR_LENGTH(REGEXP_REPLACE(written, '[^A-Za-z\\x{00C0}-\\x{00D6}\\x{00D8}-\\x{00F6}\\x{00F8}-\\x{02AF}\\x{0370}-\\x{05F4}\\x{0700}-\\x{074F}\\x{0780}-\\x{086F}\\x{0900}-\\x{1FFF}\\x{3041}-\\x{30FF}\\x{3400}-\\x{9FFF}\\x{AC00}-\\x{D7A3}\\x{20000}-\\x{3FFFF}]+', ''));
  RETURN CAST(arabic AS DOUBLE) / NULLIF(arabic + other, 0);
END $$

-- ---------------------------------------------------------------- phone numbers

-- EG, 20, +20, 0020, Egypt, مصر -> EG
CREATE FUNCTION arabic__country(home TEXT CHARACTER SET utf8mb4 COLLATE utf8mb4_bin)
RETURNS CHAR(2) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin
DETERMINISTIC NO SQL SQL SECURITY INVOKER
BEGIN
  DECLARE name TEXT CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT REGEXP_REPLACE(LOWER(arabic_normalize(home)), '^(?:\\+|00)(?=[0-9]+$)', '');
  RETURN CASE
    WHEN name IN ('eg', '20', 'egypt', 'égypte', 'جمهوريه مصر العربيه', 'مصر') THEN 'EG'
    WHEN name IN ('sa', '966', 'arabie saoudite', 'ksa', 'saudi', 'saudi arabia', 'السعوديه', 'المملكه العربيه السعوديه') THEN 'SA'
    WHEN name IN ('ae', '971', 'emirates', 'uae', 'united arab emirates', 'émirats arabes unis', 'الامارات', 'الامارات العربيه المتحده') THEN 'AE'
    WHEN name IN ('kw', '965', 'koweït', 'kuwait', 'الكويت') THEN 'KW'
    WHEN name IN ('qa', '974', 'qatar', 'قطر') THEN 'QA'
    WHEN name IN ('bh', '973', 'bahrain', 'bahreïn', 'البحرين') THEN 'BH'
    WHEN name IN ('om', '968', 'oman', 'سلطنه عمان', 'عمان') THEN 'OM'
    WHEN name IN ('jo', '962', 'jordan', 'jordanie', 'الاردن', 'المملكه الاردنيه الهاشميه') THEN 'JO'
    WHEN name IN ('lb', '961', 'lebanon', 'liban', 'لبنان') THEN 'LB'
    WHEN name IN ('sy', '963', 'syria', 'syrie', 'سوريا', 'سوريه') THEN 'SY'
    WHEN name IN ('iq', '964', 'irak', 'iraq', 'العراق') THEN 'IQ'
    WHEN name IN ('ps', '970', 'palestine', 'palestinian territories', 'territoires palestiniens', 'الاراضي الفلسطينيه', 'فلسطين') THEN 'PS'
    WHEN name IN ('ye', '967', 'yemen', 'yémen', 'اليمن') THEN 'YE'
    WHEN name IN ('sd', '249', 'soudan', 'sudan', 'السودان') THEN 'SD'
    WHEN name IN ('ly', '218', 'libya', 'libye', 'ليبيا') THEN 'LY'
    WHEN name IN ('tn', '216', 'tunisia', 'tunisie', 'تونس') THEN 'TN'
    WHEN name IN ('dz', '213', 'algeria', 'algérie', 'الجزاير') THEN 'DZ'
    WHEN name IN ('ma', '212', 'maroc', 'morocco', 'المغرب') THEN 'MA'
    WHEN name IN ('mr', '222', 'mauritania', 'mauritanie', 'موريتانيا') THEN 'MR'
    WHEN name IN ('so', '252', 'somalia', 'somalie', 'الصومال') THEN 'SO'
    WHEN name IN ('dj', '253', 'djibouti', 'جيبوتي') THEN 'DJ'
    WHEN name IN ('km', '269', 'comores', 'comoros', 'جزر القمر') THEN 'KM'
  END;
END $$

CREATE FUNCTION arabic__code(country CHAR(2) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin)
RETURNS VARCHAR(3) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin
DETERMINISTIC NO SQL SQL SECURITY INVOKER
RETURN CASE country
    WHEN 'EG' THEN '20'
    WHEN 'SA' THEN '966'
    WHEN 'AE' THEN '971'
    WHEN 'KW' THEN '965'
    WHEN 'QA' THEN '974'
    WHEN 'BH' THEN '973'
    WHEN 'OM' THEN '968'
    WHEN 'JO' THEN '962'
    WHEN 'LB' THEN '961'
    WHEN 'SY' THEN '963'
    WHEN 'IQ' THEN '964'
    WHEN 'PS' THEN '970'
    WHEN 'YE' THEN '967'
    WHEN 'SD' THEN '249'
    WHEN 'LY' THEN '218'
    WHEN 'TN' THEN '216'
    WHEN 'DZ' THEN '213'
    WHEN 'MA' THEN '212'
    WHEN 'MR' THEN '222'
    WHEN 'SO' THEN '252'
    WHEN 'DJ' THEN '253'
    WHEN 'KM' THEN '269'
END $$

-- Every number of a length and a beginning that the country has
CREATE FUNCTION arabic__possible(country CHAR(2) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin, digits VARCHAR(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin)
RETURNS BOOLEAN
DETERMINISTIC NO SQL SQL SECURITY INVOKER
RETURN digits REGEXP CASE country
    WHEN 'EG' THEN '^(?:[189][0-9]{8,9}|[24-6][0-9]{8}|[135][0-9]{7})$'
    WHEN 'SA' THEN '^(?:(?:[15][0-9]|800|92)[0-9]{7})$'
    WHEN 'AE' THEN '^(?:(?:[4-7][0-9]|9[0-689])[0-9]{7}|800[0-9]{2,9}|[2-4679][0-9]{7})$'
    WHEN 'KW' THEN '^(?:18[0-9]{5}|(?:[2569][0-9]|41)[0-9]{6})$'
    WHEN 'QA' THEN '^(?:800[0-9]{4}|(?:2|800)[0-9]{6}|(?:0080|[3-7])[0-9]{7})$'
    WHEN 'BH' THEN '^(?:[136-9][0-9]{7})$'
    WHEN 'OM' THEN '^(?:(?:1505|[279][0-9]{3}|500)[0-9]{4}|800[0-9]{5,6})$'
    WHEN 'JO' THEN '^(?:(?:(?:[2689]|7[0-9])[0-9]|32|427|53)[0-9]{6})$'
    WHEN 'LB' THEN '^(?:[27-9][0-9]{7}|[13-9][0-9]{6})$'
    WHEN 'SY' THEN '^(?:[1-359][0-9]{8}|[1-5][0-9]{7})$'
    WHEN 'IQ' THEN '^(?:(?:1|7[0-9][0-9])[0-9]{7}|[2-6][0-9]{7,8})$'
    WHEN 'PS' THEN '^(?:[2489]2[0-9]{6}|(?:1[0-9]|5)[0-9]{8})$'
    WHEN 'YE' THEN '^(?:(?:1|7[0-9])[0-9]{7}|[1-7][0-9]{6})$'
    WHEN 'SD' THEN '^(?:[19][0-9]{8})$'
    WHEN 'LY' THEN '^(?:[2-9][0-9]{8})$'
    WHEN 'TN' THEN '^(?:[2-57-9][0-9]{7})$'
    WHEN 'DZ' THEN '^(?:(?:[1-4]|[5-79][0-9]|80)[0-9]{7})$'
    WHEN 'MA' THEN '^(?:[5-8][0-9]{8})$'
    WHEN 'MR' THEN '^(?:800[0-9]{5}|(?:[2-4][0-9]|77)[0-9]{6})$'
    WHEN 'SO' THEN '^(?:[346-9][0-9]{8}|[12679][0-9]{7}|[1-5][0-9]{6}|[1348][0-9]{5})$'
    WHEN 'DJ' THEN '^(?:(?:2[0-9]|77)[0-9]{6})$'
    WHEN 'KM' THEN '^(?:[3478][0-9]{6})$'
END $$

-- 0100 123 4567 -> 100 123 4567, in the countries where a 0 is dialled before the number
CREATE FUNCTION arabic__national(country CHAR(2) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin, digits VARCHAR(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin)
RETURNS VARCHAR(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin
DETERMINISTIC NO SQL SQL SECURITY INVOKER
BEGIN
  IF country IN ('EG', 'SA', 'AE', 'JO', 'LB', 'SY', 'IQ', 'PS', 'YE', 'SD', 'LY', 'DZ', 'MA', 'SO') AND LEFT(digits, 1) = '0'
      AND NOT (arabic__possible(country, digits) AND NOT arabic__possible(country, SUBSTRING(digits, 2))) THEN
    RETURN SUBSTRING(digits, 2);
  END IF;
  RETURN digits;
END $$

-- 1: a mobile, 0: another real number, NULL: no number of this country
CREATE FUNCTION arabic__kind(country CHAR(2) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin, digits VARCHAR(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin)
RETURNS BOOLEAN
DETERMINISTIC NO SQL SQL SECURITY INVOKER
BEGIN
  IF digits REGEXP CASE country
    WHEN 'EG' THEN '^(?:1[0-25][0-9]{8})$'
    WHEN 'SA' THEN '^(?:579[0-8][0-9]{5}|5(?:[013-689][0-9]|7[0-8])[0-9]{6})$'
    WHEN 'AE' THEN '^(?:5[02-68][0-9]{7})$'
    WHEN 'KW' THEN '^(?:(?:41[0-9][0-9]|5(?:(?:[05][0-9]|1[0-7]|6[56])[0-9]|2(?:22|5[25])|7(?:55|77)|88[58]|999)|6(?:(?:0[034679]|5[015-9]|6[0-9])[0-9]|1(?:00|11|6[16])|2[26]2|3[36]3|4[46]4|7(?:0[013-9]|[67][0-9])|8[68]8|9(?:[069][0-9]|3[039]))|9(?:(?:[04679][0-9]|8[057-9])[0-9]|1(?:00|1[01]|99)|2(?:00|2[0-9])|3(?:00|3[03])|5(?:00|5[0-9])))[0-9]{4})$'
    WHEN 'QA' THEN '^(?:[35-7][0-9]{7})$'
    WHEN 'BH' THEN '^(?:(?:3(?:[0-79][0-9]|8[0-57-9])[0-9]|6(?:3(?:00|33|6[16])|441|6(?:3[03-9]|[69][0-9]|7[0-689])))[0-9]{4})$'
    WHEN 'OM' THEN '^(?:(?:1505|90[1-9][0-9])[0-9]{4}|(?:7[124-9]|9[1-9])[0-9]{6})$'
    WHEN 'JO' THEN '^(?:(?:427|7(?:11|[29][0-9]|[78][0-25-9]))[0-9]{6})$'
    WHEN 'LB' THEN '^(?:(?:(?:3|81)[0-9]|7(?:[01][0-9]|6[013-9]|8[7-9]|9[0-4]))[0-9]{5})$'
    WHEN 'SY' THEN '^(?:(?:50|9[03-689])[0-9]{7})$'
    WHEN 'IQ' THEN '^(?:7[3-9][0-9]{8})$'
    WHEN 'PS' THEN '^(?:5[69][0-9]{7})$'
    WHEN 'YE' THEN '^(?:7[0-378][0-9]{7})$'
    WHEN 'SD' THEN '^(?:(?:1[0-2]|9[0-3569])[0-9]{7})$'
    WHEN 'LY' THEN '^(?:9[1-6][0-9]{7})$'
    WHEN 'TN' THEN '^(?:3(?:001|[12]40)[0-9]{4}|(?:(?:[259][0-9]|4[0-8])[0-9]|3(?:1[1-35]|6[0-4]|91))[0-9]{5})$'
    WHEN 'DZ' THEN '^(?:5(?:4[0-29]|6[0-5])[0-9]{6}|(?:55|6[0-9]|7[7-9])[0-9]{7})$'
    WHEN 'MA' THEN '^(?:(?:6(?:[0-79][0-9]|8[0-247-9])|7(?:[016-8][0-9]|2[0-8]|3[01]|5[0-5]))[0-9]{6})$'
    WHEN 'MR' THEN '^(?:(?:[2-4][0-46-9]|77)[0-9]{6})$'
    WHEN 'SO' THEN '^(?:(?:(?:15|(?:3[59]|4[89]|6[0-9]|7[0-35-9]|8[08])[0-9]|9(?:0[0-9]|[2-9]))[0-9]|2(?:4[0-9]|8))[0-9]{5}|(?:[67][0-9][0-9]|904)[0-9]{5})$'
    WHEN 'DJ' THEN '^(?:77[0-9]{6})$'
    WHEN 'KM' THEN '^(?:[34][0-9]{6})$'
  END THEN
    RETURN 1;
  END IF;
  IF digits REGEXP CASE country
    WHEN 'EG' THEN '^(?:13[23][0-9]{6}|(?:15|57)[0-9]{6,7}|(?:2[0-9]|3|4[05-8]|5[05]|6[24-689]|8[2468]|9[235-7])[0-9]{7}|800[0-9]{7})$'
    WHEN 'SA' THEN '^(?:1(?:1[0-9]|2[24-8]|3[35-8]|4[3-68]|6[2-5]|7[235-7])[0-9]{6}|800[0-9]{7}|920[0-9]{6})$'
    WHEN 'AE' THEN '^(?:[2-4679][2-8][0-9]{6}|600[25][0-9]{5}|400[0-9]{6}|800[0-9]{2,9}|700[05][0-9]{5})$'
    WHEN 'KW' THEN '^(?:2(?:[23][0-9][0-9]|4(?:[1-35-9][0-9]|44)|5(?:0[034]|[2-46][0-9]|5[1-3]|7[1-7]))[0-9]{4}|18[0-9]{5})$'
    WHEN 'QA' THEN '^(?:4(?:(?:[014][0-9][0-9]|999)[0-9]|2022)[0-9]{3}|800[0-9]{4}|(?:0080[01]|800)[0-9]{6})$'
    WHEN 'BH' THEN '^(?:(?:1(?:3[1356]|6[0156]|7[0-9])[0-9]|6(?:1[16][0-9]|500|6(?:0[0-9]|3[12]|44|55|7[7-9]|88)|9[69][69])|7(?:[07][0-9][0-9]|1(?:11|78)))[0-9]{4}|8[02369][0-9]{6}|84[0-9]{6})$'
    WHEN 'OM' THEN '^(?:2[1-6][0-9]{6}|8007[0-9]{4,5}|(?:500|800[05])[0-9]{4})$'
    WHEN 'JO' THEN '^(?:87(?:000|90[01])[0-9]{3}|(?:2(?:6(?:2[0-35-9]|3[0-578]|4[24-7]|5[0-24-8]|[6-8][023]|9[0-3])|7(?:0[1-79]|10|2[014-7]|3[0-689]|4[019]|5[0-3578]))|32(?:0[1-69]|1[1-35-7]|2[024-7]|3[0-9]|4[0-3]|[5-7][023])|53(?:0[0-3]|[13][023]|2[0-59]|49|5[0-35-9]|6[15]|7[45]|8[1-6]|9[0-36-9])|6(?:2(?:[05]0|22)|3(?:00|33)|4(?:0[0-25]|1[2-7]|2[0569]|[38][07-9]|4[025689]|6[0-589]|7[0-9]|9[0-2])|5(?:[01][056]|2[034]|3[0-57-9]|4[178]|5[0-69]|6[0-35-9]|7[1-379]|8[0-68]|9[0239]))|87(?:20|7[078]|99))[0-9]{4}|8(?:10|8[0-9])[0-9]{5}|80[0-9]{6}|70[0-9]{7}|85[0-9]{6})$'
    WHEN 'LB' THEN '^(?:7(?:62|8[0-6]|9[04-9])[0-9]{4}|(?:[14-69][0-9]|2(?:[14-69][0-9]|[78][1-9])|7[2-57]|8[02-9])[0-9]{5}|80[0-9]{6})$'
    WHEN 'SY' THEN '^(?:(?:1(?:[1478][0-9]|[2356])|21[0-9]|3(?:[13][0-9]|4)|4[134]|5[1-3])[0-9]{6}|2[1-5][0-9]{6})$'
    WHEN 'IQ' THEN '^(?:1[0-9]{7}|(?:2[13-5]|3[02367]|4[023]|5[03]|6[026])[0-9]{6,7})$'
    WHEN 'PS' THEN '^(?:(?:22[2-47-9]|42[45]|82[014-68]|92[3569])[0-9]{5}|1800[0-9]{6}|1700[0-9]{6})$'
    WHEN 'YE' THEN '^(?:78[0-7][0-9]{4}|17[0-9]{6}|(?:[12][2-68]|3[2358]|4[2-58]|5[2-6]|6[3-58]|7[24-6])[0-9]{5})$'
    WHEN 'SD' THEN '^(?:1(?:5[0-9]|8[35-7])[0-9]{6})$'
    WHEN 'LY' THEN '^(?:(?:2(?:0[56]|[1-6][0-9]|7[124579]|8[124])|3(?:1[0-9]|2[2356])|4(?:[17][0-9]|2[1-357]|5[2-4]|8[124])|5(?:[1347][0-9]|2[1-469]|5[13-5]|8[1-4])|6(?:[1-479][0-9]|5[2-57]|8[1-5])|7(?:[13][0-9]|2[13-79])|8(?:[124][0-9]|5[124]|84))[0-9]{6})$'
    WHEN 'TN' THEN '^(?:81200[0-9]{3}|(?:3[0-2]|7[0-9])[0-9]{6}|8010[0-9]{4}|8[12]10[0-9]{4})$'
    WHEN 'DZ' THEN '^(?:(?:[1-4][0-9][0-9]|9619)[0-9]{5}|98[23][0-9]{6}|800[0-9]{6}|80[12]1[0-9]{5})$'
    WHEN 'MA' THEN '^(?:5(?:(?:18|4[0679]|5[03])[0-9]|2(?:[0-25-79][0-9]|3[1-578]|4[02-46-8]|8[0235-9])|3(?:[0-47][0-9]|5[02-9]|6[02-8]|8[014-9]|9[3-9]))[0-9]{5}|(?:592(?:4[0-2]|93)|80[89][0-9][0-9])[0-9]{4}|80[0-7][0-9]{6}|528[89][0-9]{5}|(?:592(?:4[0-2]|93)|80[89][0-9][0-9])[0-9]{4}|80[0-7][0-9]{6})$'
    WHEN 'MR' THEN '^(?:(?:25[08]|35[0-9]|45[1-7])[0-9]{5}|800[0-9]{5})$'
    WHEN 'SO' THEN '^(?:(?:1[0-9]|2[0-79]|3[0-46-8]|4[0-7]|5[57-9])[0-9]{5}|(?:[134][0-9]|8[125])[0-9]{4})$'
    WHEN 'DJ' THEN '^(?:2(?:1[2-5]|7[45])[0-9]{5})$'
    WHEN 'KM' THEN '^(?:7[4-7][0-9]{5})$'
  END THEN
    RETURN 0;
  END IF;
  RETURN NULL;
END $$

-- 'EG1+201001234567': the country, whether it is a mobile, the number
CREATE FUNCTION arabic__phone(written TEXT CHARACTER SET utf8mb4 COLLATE utf8mb4_bin, home TEXT CHARACTER SET utf8mb4 COLLATE utf8mb4_bin)
RETURNS VARCHAR(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin
DETERMINISTIC NO SQL SQL SECURITY INVOKER
BEGIN
  DECLARE line, digits TEXT CHARACTER SET utf8mb4 COLLATE utf8mb4_bin;
  DECLARE country CHAR(2) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin;
  DECLARE code VARCHAR(3) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin;
  DECLARE one, two VARCHAR(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin;
  DECLARE plus BOOLEAN DEFAULT TRUE;
  DECLARE kind, kind_two BOOLEAN;

  IF written IS NULL THEN
    RETURN NULL;
  END IF;
  -- One kind of digit, of space and of long dash. A long dash is allowed, but it does not stand between two numbers.
  SET line = REGEXP_REPLACE(written, '[\\x{061C}\\x{00AD}\\x{200B}-\\x{200F}\\x{202A}-\\x{202E}\\x{2060}-\\x{2069}\\x{FEFF}]+', '');
  SET line = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(line, '٫', '_'), '٬', '_'), '٠', '0'), '۰', '0'), '０', '0'), '١', '1'), '۱', '1'), '１', '1'), '٢', '2'), '۲', '2'), '２', '2'), '٣', '3'), '۳', '3'), '３', '3'), '٤', '4'), '۴', '4'), '４', '4'), '٥', '5'), '۵', '5'), '５', '5'), '٦', '6'), '۶', '6'), '６', '6'), '٧', '7'), '۷', '7'), '７', '7'), '٨', '8'), '۸', '8'), '８', '8'), '٩', '9'), '۹', '9'), '９', '9');
  SET line = REGEXP_REPLACE(line, '[\\x{0009}\\x{000B}-\\x{000D}\\x{0085}\\x{00A0}\\x{2000}-\\x{200A}\\x{2028}\\x{2029}\\x{202F}\\x{205F}\\x{3000}]', ' ');
  SET line = REGEXP_REPLACE(line, '[\\x{2010}-\\x{2015}\\x{2212}]', '~');
  SET line = REGEXP_REPLACE(line, '^[ \\n]+|[ \\n]+\\z', '');

  -- https://wa.me/2010..., https://api.whatsapp.com/send?phone=2010...
  SET digits = COALESCE(
    NULLIF(REGEXP_SUBSTR(line, '(?i)wa\\.me/\\+?[0-9]{7,15}(?![0-9A-Za-z_]|[^\\x{01}-\\x{7F}])'), ''),
    NULLIF(REGEXP_SUBSTR(line, '(?i)\\?phone=\\+?[0-9]{7,15}(?![0-9A-Za-z_]|[^\\x{01}-\\x{7F}])'), ''),
    NULLIF(REGEXP_SUBSTR(line, '(?i)&phone=\\+?[0-9]{7,15}(?![0-9A-Za-z_]|[^\\x{01}-\\x{7F}])'), ''));

  IF digits IS NULL THEN
    SET line = REGEXP_REPLACE(line, '^(?i:tel|whatsapp|sms): *', '');
    IF line NOT REGEXP '^[0-9 ().+~/\\\\,;|\\n-]*\\z' THEN
      RETURN NULL; -- letters: this is not a number
    END IF;
    IF REGEXP_REPLACE(REGEXP_REPLACE(line, '[/\\\\,;|\\n]| - ', '|'), '[^0-9|]+', '') REGEXP '[0-9]{7,}\\|(?:.*\\|)?[0-9]{7,}' THEN
      RETURN NULL; -- two numbers in one cell: which one?
    END IF;
    SET plus = line REGEXP '^[ (]*\\+';
  END IF;
  SET digits = REGEXP_REPLACE(COALESCE(digits, line), '[^0-9]+', '');
  IF CHAR_LENGTH(digits) NOT BETWEEN 4 AND 18 THEN
    RETURN NULL;
  END IF;

  IF home <> '' THEN
    SET country = arabic__country(home);
    IF country IS NULL THEN
      RETURN NULL;
    END IF;
    IF NOT plus THEN
      -- As it is written inside the country, or with the code of the country and without +
      SET code = arabic__code(country);
      SET one = arabic__national(country, digits);
      SET kind = arabic__kind(country, one);
      IF COALESCE(kind, 0) = 0 AND digits LIKE CONCAT(code, '%') THEN
        SET two = arabic__national(country, SUBSTRING(digits, CHAR_LENGTH(code) + 1));
        SET kind_two = arabic__kind(country, two);
        IF kind_two = 1 OR kind IS NULL THEN
          SET one = two, kind = kind_two;
        END IF;
      END IF;
      IF kind IS NOT NULL THEN
        RETURN CONCAT(country, kind, '+', code, one);
      END IF;
    END IF;
  END IF;

  IF NOT plus THEN
    IF digits NOT LIKE '00%' THEN
      RETURN NULL;
    END IF;
    SET digits = SUBSTRING(digits, 3);
  END IF;
  SET country = CASE
    WHEN digits LIKE '20%' THEN 'EG'
    WHEN digits LIKE '966%' THEN 'SA'
    WHEN digits LIKE '971%' THEN 'AE'
    WHEN digits LIKE '965%' THEN 'KW'
    WHEN digits LIKE '974%' THEN 'QA'
    WHEN digits LIKE '973%' THEN 'BH'
    WHEN digits LIKE '968%' THEN 'OM'
    WHEN digits LIKE '962%' THEN 'JO'
    WHEN digits LIKE '961%' THEN 'LB'
    WHEN digits LIKE '963%' THEN 'SY'
    WHEN digits LIKE '964%' THEN 'IQ'
    WHEN digits LIKE '970%' THEN 'PS'
    WHEN digits LIKE '967%' THEN 'YE'
    WHEN digits LIKE '249%' THEN 'SD'
    WHEN digits LIKE '218%' THEN 'LY'
    WHEN digits LIKE '216%' THEN 'TN'
    WHEN digits LIKE '213%' THEN 'DZ'
    WHEN digits LIKE '212%' THEN 'MA'
    WHEN digits LIKE '222%' THEN 'MR'
    WHEN digits LIKE '252%' THEN 'SO'
    WHEN digits LIKE '253%' THEN 'DJ'
    WHEN digits LIKE '269%' THEN 'KM'
  END;
  IF country IS NULL THEN
    RETURN NULL;
  END IF;
  SET code = arabic__code(country);
  SET one = arabic__national(country, SUBSTRING(digits, CHAR_LENGTH(code) + 1));
  RETURN CONCAT(country, arabic__kind(country, one), '+', code, one);
END $$

-- A phone number of an Arab country as +201001234567, or NULL
CREATE FUNCTION arabic_phone(written TEXT CHARACTER SET utf8mb4 COLLATE utf8mb4_bin, home TEXT CHARACTER SET utf8mb4 COLLATE utf8mb4_bin)
RETURNS VARCHAR(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin
DETERMINISTIC NO SQL SQL SECURITY INVOKER
RETURN SUBSTRING(arabic__phone(written, home), 4) $$

-- The country of the number: EG
CREATE FUNCTION arabic_phone_country(written TEXT CHARACTER SET utf8mb4 COLLATE utf8mb4_bin, home TEXT CHARACTER SET utf8mb4 COLLATE utf8mb4_bin)
RETURNS CHAR(2) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin
DETERMINISTIC NO SQL SQL SECURITY INVOKER
RETURN LEFT(arabic__phone(written, home), 2) $$

-- 1: a mobile, 0: a landline or a service, NULL: no real number
CREATE FUNCTION arabic_phone_is_mobile(written TEXT CHARACTER SET utf8mb4 COLLATE utf8mb4_bin, home TEXT CHARACTER SET utf8mb4 COLLATE utf8mb4_bin)
RETURNS BOOLEAN
DETERMINISTIC NO SQL SQL SECURITY INVOKER
RETURN SUBSTRING(arabic__phone(written, home), 3, 1) = '1' $$

-- The address that opens a WhatsApp chat with the number
CREATE FUNCTION arabic_whatsapp_link(written TEXT CHARACTER SET utf8mb4 COLLATE utf8mb4_bin, home TEXT CHARACTER SET utf8mb4 COLLATE utf8mb4_bin, message TEXT CHARACTER SET utf8mb4 COLLATE utf8mb4_bin)
RETURNS TEXT CHARACTER SET utf8mb4 COLLATE utf8mb4_bin
DETERMINISTIC NO SQL SQL SECURITY INVOKER
BEGIN
  DECLARE link TEXT CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT CONCAT('https://wa.me/', SUBSTRING(arabic_phone(written, home), 2));
  DECLARE sign VARCHAR(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin;
  DECLARE bytes VARCHAR(8);
  DECLARE at INT DEFAULT 1;
  IF link IS NULL THEN
    RETURN NULL;
  END IF;
  SET message = REGEXP_REPLACE(message, '^[ \\t\\r\\n]+|[ \\t\\r\\n]+\\z', '');
  IF message <> '' THEN
    SET link = CONCAT(link, '?text=');
    WHILE at <= CHAR_LENGTH(message) DO
      SET sign = SUBSTRING(message, at, 1);
      IF sign REGEXP '[A-Za-z0-9_.~-]' THEN
        SET link = CONCAT(link, sign);
      ELSE
        SET bytes = HEX(sign);
        WHILE bytes <> '' DO
          SET link = CONCAT(link, '%', LEFT(bytes, 2)), bytes = SUBSTRING(bytes, 3);
        END WHILE;
      END IF;
      SET at = at + 1;
    END WHILE;
  END IF;
  RETURN link;
END $$

DELIMITER ;

SET SESSION sql_mode = @arabic_sql_mode;
