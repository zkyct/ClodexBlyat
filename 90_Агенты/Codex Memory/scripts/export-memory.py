"""Export Codex's built-in memory database to this repository's Markdown."""

from datetime import date
import os
from pathlib import Path
import sqlite3

root = Path(__file__).resolve().parents[1]
database = Path(os.environ.get("CODEX_MEMORY_DB", Path.home() / ".codex" / "memories_1.sqlite"))
target = root / "memory" / "CODEX_MEMORY.md"

if not database.exists():
    raise SystemExit(f"Codex memory database not found: {database}")

with sqlite3.connect(database) as connection:
    rows = connection.execute(
        "SELECT thread_id, raw_memory, rollout_summary FROM stage1_outputs ORDER BY generated_at"
    ).fetchall()

lines = ["# Built-in memory export", "", f"Exported: {date.today():%Y-%m-%d}", ""]
if not rows:
    lines.append("No saved Codex memory entries were present on this device at export time.")
else:
    for thread_id, memory, summary in rows:
        lines.extend([f"## {thread_id}", "", memory.strip(), ""])
        if summary.strip():
            lines.extend(["### Summary", "", summary.strip(), ""])

target.write_text("\n".join(lines).rstrip() + "\n", encoding="utf-8")
print(f"Exported {len(rows)} memory entries to {target}")
