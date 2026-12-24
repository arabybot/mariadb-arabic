"""Writes arabic.sql: the functions below, with the rules for phone numbers from tools/regions.json.

    python3 tools/write_sql.py

The rules come from Google's libphonenumber (Apache License 2.0), cut down to the 22 Arab countries.
"""
import json
import os
import unicodedata

HERE = os.path.dirname(os.path.abspath(__file__))

MARKS = {c for c in range(0x0600, 0x0700) if unicodedata.category(chr(c)) == "Mn"} | {0x0640}
LETTERS = {
    "ا": "\u0622\u0623\u0625\u0671",        # alef with madda, hamza above, hamza below, wasla
    "ي": "\u0649\u06cc\u06d0\u0626",        # alef maksura, Persian yeh, yeh with two dots, yeh with hamza
    "و": "\u0624",                          # waw with hamza
    "ك": "\u06a9",                          # Persian kaf
    "ه": "\u0629\u06be\u06c1\u06d5",        # teh marbuta, two Urdu hehs, Kurdish ae
}
POINTS = {".": "\u066b", ",": "\u066c"}     # the point and the comma of numbers
DIGITS = {str(n): chr(0x660 + n) + chr(0x6F0 + n) + chr(0xFF10 + n) for n in range(10)}
# Joined letters and other shapes that old programs and PDF files write
SHAPES = list(range(0xFB50, 0xFE00)) + list(range(0xFE70, 0xFEFD))


def fold(text):
    """The same as arabic_normalize, with small letters. Only for the names of countries."""
    to = {c: letter for letter, signs in LETTERS.items() for c in signs}
    text = "".join(to.get(c, c) for c in unicodedata.normalize("NFC", text) if ord(c) not in MARKS)
    return " ".join(text.lower().split())


def text(value):
    return "'" + value.replace("\\", "\\\\").replace("'", "''") + "'"


def whole(pattern):
    return text("^(?:%s)$" % pattern.replace("\\d", "[0-9]"))


def swap(inside, *tables):
    """REPLACE inside REPLACE: MariaDB has no translate()"""
    for table in tables:
        for to, signs in table.items():
            for sign in signs:
                inside = "REPLACE(%s, '%s', '%s')" % (inside, sign, to)
    return inside


def shapes():
    out = []
    for code in SHAPES:
        plain = unicodedata.normalize("NFKC", chr(code)).lstrip(" ")
        if plain != chr(code):
            assert ";" not in plain and "=" not in plain and "'" not in plain
            out.append(chr(code) + "=" + plain)
    return ";" + ";".join(out) + ";"


def by_country(regions, value):
    return "\n".join("    WHEN '%s' THEN %s" % (country, value(rules)) for country, rules in regions.items())


def main():
    with open(os.path.join(HERE, "regions.json"), encoding="utf-8") as f:
        regions = json.load(f)
    with open(os.path.join(HERE, "arabic.sql.in"), encoding="utf-8") as f:
        sql = f.read()
    parts = {
        "normalize": swap("plain", LETTERS, POINTS, DIGITS),
        "ascii": swap("written", POINTS, DIGITS),
        "line": swap("line", {"_": "\u066b\u066c"}, DIGITS),
        "arabic": swap("written", {chr(0x660 + n): str(n) for n in range(10)}),
        "shapes": shapes(),
        "names": "\n".join("    WHEN name IN (%s) THEN '%s'" % (
            ", ".join(text(n) for n in [country.lower(), rules["code"]] + sorted({fold(n) for n in rules["names"]})), country)
            for country, rules in regions.items()),
        "code": by_country(regions, lambda r: text(r["code"])),
        "codes": "\n".join("    WHEN digits LIKE '%s%%' THEN '%s'" % (r["code"], c) for c, r in regions.items()),
        "trunk": ", ".join("'%s'" % c for c, r in regions.items() if r.get("trunk") == "0"),
        "possible": by_country(regions, lambda r: whole(r["any"])),
        "mobile": by_country(regions, lambda r: whole(r["mobile"])),
        "other": by_country(regions, lambda r: whole(r["other"])),
    }
    for name, part in parts.items():
        assert "<%s>" % name in sql, name
        sql = sql.replace("<%s>" % name, part)
    with open(os.path.join(HERE, "..", "arabic.sql"), "w", encoding="utf-8") as f:
        f.write(sql)
    print("arabic.sql: %d countries, %d bytes" % (len(regions), len(sql.encode())))


if __name__ == "__main__":
    main()
