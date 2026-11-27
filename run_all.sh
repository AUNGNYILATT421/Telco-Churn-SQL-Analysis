#!/usr/bin/env bash
# Builds telco_churn.db from the CSV and writes every query result to results/.
# Requires: sqlite3 (3.33 or newer for markdown output)
set -euo pipefail
cd "$(dirname "$0")"

DB=telco_churn.db
rm -f "$DB"

sqlite3 "$DB" <<'SQL'
.read sql/01_schema.sql
.mode csv
.import data/telco_customer_churn.csv staging_raw
.read sql/02_load_clean.sql
SQL

mkdir -p results
for f in sql/03_data_quality.sql sql/04_analysis.sql; do
  out="results/$(basename "$f" .sql).md"
  # Print each query's leading comment as a heading, then its result table.
  python3 - "$f" "$DB" > "$out" <<'PY'
import sqlite3, sys, re
path, db = sys.argv[1], sys.argv[2]
con = sqlite3.connect(db)
text = open(path).read()
for block in re.split(r"\n(?=-- Q\d+\.)", text):
    if not re.match(r"-- Q\d+\.", block):
        continue
    head = []
    for l in block.splitlines():
        if not l.startswith("--"):
            break
        head.append(l[2:].strip())
    title = " ".join(head)
    sql = "\n".join(l for l in block.splitlines() if not l.strip().startswith("--")).strip()
    cur = con.execute(sql)
    cols = [d[0] for d in cur.description]
    print(f"### {title}\n")
    print("| " + " | ".join(cols) + " |")
    print("|" + "---|" * len(cols))
    for row in cur.fetchall():
        print("| " + " | ".join("" if v is None else str(v) for v in row) + " |")
    print()
PY
  echo "wrote $out"
done
