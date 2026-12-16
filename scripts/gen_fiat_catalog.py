#!/usr/bin/env python3
"""Generate the fiat catalog data used by both ends of 三观计算器.

Source of truth: scripts/fiat_catalog.json
Outputs (only the block between the GENERATED CATALOG markers is rewritten):
  * Sources/Models/FiatCatalog.swift      (iOS, committed to this repo)
  * ../../mini-apps/values-corrector/fiat-catalog.js  (Mini-App, --js-out)

Usage (from the ValuesCalc repo root):
  python3 scripts/gen_fiat_catalog.py
  python3 scripts/gen_fiat_catalog.py --js-out ../..//mini-apps/values-corrector/fiat-catalog.js
"""
from __future__ import annotations

import argparse
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
BEGIN = "// >>> BEGIN GENERATED CATALOG"
END = "// <<< END GENERATED CATALOG"


def load(path: Path) -> list[dict]:
    data = json.loads(path.read_text(encoding="utf-8"))
    seen = set()
    for row in data:
        code = row["code"]
        assert re.fullmatch(r"[A-Z]{3}", code), f"bad code {code}"
        assert code not in seen, f"duplicate code {code}"
        seen.add(code)
        for key in ("zh", "en", "py", "flag"):
            assert row.get(key), f"{code} missing {key}"
        assert isinstance(row.get("dp"), int) and 0 <= row["dp"] <= 4, f"{code} bad dp"
        assert isinstance(row.get("alias", []), list), f"{code} bad alias"
    return data


def js_block(rows: list[dict]) -> str:
    lines = [BEGIN, "  var FIAT_CATALOG = ["]
    for r in rows:
        alias = ", ".join(json.dumps(a, ensure_ascii=False) for a in r.get("alias", []))
        lines.append(
            "    { code: %s, zh: %s, en: %s, py: %s, alias: [%s], flag: %s, dp: %d },"
            % (
                json.dumps(r["code"]),
                json.dumps(r["zh"], ensure_ascii=False),
                json.dumps(r["en"], ensure_ascii=False),
                json.dumps(r["py"], ensure_ascii=False),
                alias,
                json.dumps(r["flag"], ensure_ascii=False),
                r["dp"],
            )
        )
    lines += ["  ];", END]
    return "\n".join(lines)


def swift_block(rows: list[dict]) -> str:
    lines = [BEGIN, "    public static let all: [FiatCurrency] = ["]
    for r in rows:
        alias = ", ".join(json.dumps(a, ensure_ascii=False) for a in r.get("alias", []))
        lines.append(
            '        FiatCurrency(code: "%s", zh: "%s", en: "%s", pinyin: "%s", aliases: [%s], flag: "%s", decimals: %d),'
            % (r["code"], r["zh"], r["en"], r["py"], alias, r["flag"], r["dp"])
        )
    lines += ["    ]", END]
    return "\n".join(lines)


def replace_block(text: str, block: str, path: Path) -> str:
    pattern = re.compile(re.escape(BEGIN) + r".*?" + re.escape(END), re.S)
    if not pattern.search(text):
        raise SystemExit(f"markers not found in {path}")
    return pattern.sub(lambda _: block, text, count=1)


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--source", default=str(ROOT / "scripts" / "fiat_catalog.json"))
    parser.add_argument("--swift-out", default=str(ROOT / "Sources" / "Models" / "FiatCatalog.swift"))
    parser.add_argument(
        "--js-out",
        default=str(ROOT.parent.parent / "mini-apps" / "values-corrector" / "fiat-catalog.js"),
    )
    args = parser.parse_args()

    rows = load(Path(args.source))
    swift_path = Path(args.swift_out)
    js_path = Path(args.js_out)

    swift_path.write_text(
        replace_block(swift_path.read_text(encoding="utf-8"), swift_block(rows), swift_path),
        encoding="utf-8",
    )
    js_path.write_text(
        replace_block(js_path.read_text(encoding="utf-8"), js_block(rows), js_path),
        encoding="utf-8",
    )
    print(f"{len(rows)} currencies -> {swift_path} + {js_path}")


if __name__ == "__main__":
    main()
