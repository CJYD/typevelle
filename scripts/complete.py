"""Update TASKS.md after a verified milestone."""
import argparse
from pathlib import Path

parser = argparse.ArgumentParser()
parser.add_argument("task")
parser.add_argument("evidence")
args = parser.parse_args()
path = Path(__file__).resolve().parents[1] / "TASKS.md"
lines = path.read_text().splitlines()
index, = [i for i, line in enumerate(lines) if line.startswith(f"- [ ] {args.task} ")]
lines[index] = lines[index].replace("[ ]", "[x]") + "\n  - " + args.evidence
path.write_text("\n".join(lines)+"\n")
