#!/bin/sh
# test/collations.sh <options of the client> : which spellings the server's own collations take for the same
client=$(command -v mariadb || command -v mysql)
"$client" "$@" -NBe "SELECT CONCAT('server ', VERSION(), ', default for utf8mb4: ', (SELECT default_collate_name FROM information_schema.character_sets WHERE character_set_name = 'utf8mb4'))"
echo "collation|أحمد احمد|على علي|هبة هبه|مُحَمَّد محمد|محـــمد محمد|٠١٠ 010|سؤال سوال|شئ شيء"
for c in utf8mb4_general_ci utf8mb4_unicode_ci utf8mb4_unicode_520_ci utf8mb4_0900_ai_ci utf8mb4_uca1400_ai_ci; do
  "$client" --default-character-set=utf8mb4 "$@" -NBe "SET NAMES utf8mb4 COLLATE $c; SELECT CONCAT_WS('|', '$c', 'أحمد' = 'احمد', 'على' = 'علي', 'هبة' = 'هبه', 'مُحَمَّد' = 'محمد', 'محـــمد' = 'محمد', '٠١٠' = '010', 'سؤال' = 'سوال', 'شئ' = 'شيء')" 2>/dev/null || echo "$c|not on this server"
done
