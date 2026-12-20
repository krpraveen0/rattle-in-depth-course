#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/toolchain.sh

case "${1:-}" in
    01|02|03|04|05|06|07) module="$1" ;;
    *) printf '%s\n' 'Usage: bash scripts/run-lab.sh 01|02|03|04|05|06|07' >&2; exit 2 ;;
esac

if [[ ! -x "$ANTT" || ! -d "$RATTLE_UPSTREAM" ]]; then
    printf '%s\n' 'Toolchain missing. Run bash scripts/setup.sh first.' >&2
    exit 2
fi

mkdir -p .lab-work/logs
exec 9>".lab-work/module-$module.lock"
flock 9
export ANTT_CACHE_DIR="$course_root/.lab-work/cache-$module"
printf '$ bash scripts/run-lab.sh %s\n' "$module"
bash "module-$module/lab.sh" 2>&1 | tee ".lab-work/logs/module-$module.txt"
