#!/usr/bin/env bash
set -euo pipefail

if [ $# -lt 1 ]; then
  echo "Usage: $0 <composition.yaml> [output-dir]"
  exit 1
fi

COMPOSITION_FILE="$1"
OUTPUT_DIR="${2:-generated/output}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

python3 "${SCRIPT_DIR}/generate.py" \
  --repo-root "${REPO_ROOT}" \
  --composition "${COMPOSITION_FILE}" \
  --output-dir "${OUTPUT_DIR}"