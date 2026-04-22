#!/usr/bin/env bash
set -euo pipefail

if [ $# -lt 1 ]; then
  echo "Usage: $0 <composition.yaml>"
  exit 1
fi

COMPOSITION_FILE="$1"

python3 - <<'PY' "$COMPOSITION_FILE"
import sys
from pathlib import Path
import yaml

composition_path = Path(sys.argv[1])
if not composition_path.exists():
    raise SystemExit(f"Composition file not found: {composition_path}")

with composition_path.open("r", encoding="utf-8") as f:
    composition = yaml.safe_load(f)

required = ["profile", "context", "environment"]
missing = [k for k in required if k not in composition]
if missing:
    raise SystemExit(f"Missing keys in composition: {missing}")

print("Composition file is valid at basic level.")
PY