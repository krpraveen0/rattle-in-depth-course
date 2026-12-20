#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
for module in 01 02 03 04 05 06 07; do
    bash scripts/run-lab.sh "$module"
done
