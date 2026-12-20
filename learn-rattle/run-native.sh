#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/toolchain.sh

if [[ ! -x "$ANTT" ]]; then
    printf '%s\n' 'Run bash scripts/setup.sh first.' >&2
    exit 2
fi
if ! rg -qm1 '\bavx2\b' /proc/cpuinfo; then
    printf '%s\n' 'The reference executable requires x86-64 Linux with AVX2.' >&2
    exit 2
fi

stage=$(mktemp -d "$course_root/.lab-work/learning-native.XXXXXX")
printf 'core %s/rattle/library/core/src/lib.rt\napp %s/learn-rattle/src/main.rt core\n' \
    "$RATTLE_UPSTREAM" "$course_root" > "$stage/crates"
export JOBS=2 WORK="$stage/work" ANTT_CACHE_DIR="$stage/cache"
printf '%s\n' 'Building the learner projects with the upstream reference compiler in unproved mode.'
"$RATTLE_UPSTREAM/rattle/reference/stage0/stage0.sh" --unproved "$stage/crates" "$stage/learning-projects"
printf 'Executable: %s\n' "$stage/learning-projects"
readelf -h "$stage/learning-projects"
status=0
"$stage/learning-projects" || status=$?
printf 'Learner project executable exit=%s\n' "$status"
case "$status" in
    0) printf '%s\n' 'Passed cap, decisions, mutation and batch boundary examples.' ;;
    1) printf '%s\n' 'Cap examples failed.' >&2 ;;
    2) printf '%s\n' 'Decision examples failed.' >&2 ;;
    3) printf '%s\n' 'Wallet examples failed.' >&2 ;;
    4) printf '%s\n' 'Batch examples failed.' >&2 ;;
esac
exit "$status"
