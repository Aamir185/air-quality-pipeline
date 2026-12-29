"""Run one .sql file, or an exercise by its number, and print the result."""

import sys
from pathlib import Path

import duckdb

wanted = sys.argv[1] if len(sys.argv) == 2 else ""
numbered = list(Path("exercises").glob(f"{wanted}_*.sql")) if wanted.isdigit() else []
file = numbered[0] if numbered else Path(wanted)
if not file.is_file():
    sys.exit("Tell me which exercise or file to run, e.g. make sql f=1")
if not Path("warehouse.duckdb").exists():
    sys.exit("There are no tables yet. Run 'make run' first.")

query = file.read_text(encoding="utf-8")
code = [line for line in query.splitlines() if not line.strip().startswith("--")]
if any("____" in line for line in code):
    sys.exit("There is still a ____ to fill in. Edit the file, save it and try again.")

try:
    duckdb.connect("warehouse.duckdb", read_only=True).sql(query).show(max_rows=30)
except duckdb.Error as error:
    sys.exit(f"The database did not understand that:\n{error}")
