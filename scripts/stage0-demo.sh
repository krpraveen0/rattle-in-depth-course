#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/toolchain.sh

if [[ ! -x "$ANTT" ]]; then
    printf '%s\n' 'Run bash scripts/setup.sh first.' >&2
    exit 2
fi
if ! rg -qm1 '\bavx2\b' /proc/cpuinfo; then
    printf '%s\n' 'Reference executable requires an AVX2-capable x86-64 host.' >&2
    exit 2
fi

stage=$(mktemp -d "$PWD/.lab-work/stage0.XXXXXX")
mkdir -p "$stage/src"
cp module-03/valid.rt "$stage/src/ceiling.rt"
cp module-07/rattle-crate/src/lib.rt "$stage/src/budget.rt"
cat > "$stage/src/main.rt" <<'RATTLE'
mod budget;
mod ceiling;

fn main() -> u8 {
    if budget::remaining(9, 4) == 5
        && budget::remaining(9, 10) == 9
        && ceiling::ceiling(250, 7) == 7
    {
        0
    } else {
        1
    }
}
RATTLE
printf 'core %s/rattle/library/core/src/lib.rt\napp src/main.rt core\n' "$RATTLE_UPSTREAM" > "$stage/crates"
printf '%s\n' 'Compiling trusted course sources with the upstream AnTT reference front end.'
printf '%s\n' 'The reference front end does not check the source program contracts.'
export JOBS=2 WORK="$stage/work" ANTT_CACHE_DIR="$stage/cache"
"$RATTLE_UPSTREAM/rattle/reference/stage0/stage0.sh" --unproved "$stage/crates" "$stage/course-demo"
readelf -h "$stage/course-demo"
"$stage/course-demo"
printf 'exit=0\n'
sha256sum "$stage/course-demo"
