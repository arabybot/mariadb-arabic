#!/bin/sh
# test/run.sh <options of the mariadb client, with an empty database at the end>
#   test/run.sh -u root my_test_database
set -e
cd "$(dirname "$0")/.."
client=$(command -v mariadb || command -v mysql)
"$client" --default-character-set=utf8mb4 "$@" < arabic.sql
"$client" --default-character-set=utf8mb4 --local-infile=1 "$@" < test/test.sql | tee test/result.txt
grep -q '^PASS' test/result.txt
"$client" --default-character-set=utf8mb4 "$@" < uninstall.sql
left=$("$client" "$@" -NBe "SELECT COUNT(*) FROM information_schema.routines WHERE routine_schema = DATABASE()")
echo "functions left after uninstall.sql: $left"
[ "$left" = 0 ]
