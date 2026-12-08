"""Builds placement.db and prints the result of every query."""
import os, sqlite3, subprocess, sys

here = os.path.dirname(os.path.abspath(__file__))
os.chdir(here)
subprocess.run([sys.executable, "generate_data.py"], check=True)
if os.path.exists("placement.db"):
    os.remove("placement.db")
db = sqlite3.connect("placement.db")
for f in ("schema.sql", "data.sql"):
    db.executescript(open(f).read())

for block in open("queries.sql").read().split(";"):
    if not block.strip():
        continue
    print("\n" + block.strip().splitlines()[0])
    cur = db.execute(block)
    print(" | ".join(c[0] for c in cur.description))
    for row in cur:
        print(" | ".join(str(v) for v in row))
db.close()
