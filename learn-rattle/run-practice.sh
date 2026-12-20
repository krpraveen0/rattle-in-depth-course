#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/toolchain.sh
project=${1:-learn-rattle}
if [[ "$#" -gt 1 || ! -f "$project/src/main.rt" || ! -f "$project/proof/Lib.antt" ]]; then
    printf '%s\n' 'Usage: bash learn-rattle/run-practice.sh [project-directory]' >&2
    exit 2
fi

if [[ ! -x "$ANTT" ]]; then
    printf '%s\n' 'Run bash scripts/setup.sh first.' >&2
    exit 2
fi

practice=$(mktemp -d "$course_root/.lab-work/learning-practice.XXXXXX")
trap 'rm -rf -- "$practice"' EXIT
mkdir -p "$practice/runtime" "$practice/formal/src"
for source in "$project"/src/*.rt; do
    name=${source##*/}
    # The examples use a shared Rust syntax subset. Rattle handles Drop with its own marker.
    sed '/^#\[derive(Drop)\]$/d' "$source" > "$practice/runtime/${name%.rt}.rs"
done

# Rust converts the same u8 status through its standard termination type.
sed -i 's/^fn main() -> u8 {/fn run_examples() -> u8 {/' "$practice/runtime/main.rs"
cat >> "$practice/runtime/main.rs" <<'RUST'

fn main() -> std::process::ExitCode {
    std::process::ExitCode::from(run_examples())
}
RUST

printf '%s\n' 'Quick runtime checks using rustc with overflow checks enabled'
rustc +"$RATTLE_NIGHTLY" --edition 2024 -C overflow-checks=yes \
    "$practice/runtime/main.rs" -o "$practice/runtime/projects"
status=0
"$practice/runtime/projects" || status=$?
printf 'Quick project executable exit=%s\n' "$status"
if [[ "$status" != 0 ]]; then
    printf '%s\n' 'Exit codes 1–4 identify cap, decisions, wallet or batch failures, respectively.' >&2
    exit "$status"
fi

printf '\n%s\n' 'Independent proof check using the pinned AnTT'
cp "$project/proof/Lib.antt" "$practice/formal/src/Lib.antt"
python3 - "$practice/formal/antt-project.json" "$RATTLE_UPSTREAM" <<'PY'
import json
import sys
from pathlib import Path

library = Path(sys.argv[2]) / "antt" / "lib"
config = {
    "name": "LearningRattle",
    "mounts": {"std": str(library), "native": str(library / "native")},
    "native-extensions": ["nat"],
}
Path(sys.argv[1]).write_text(json.dumps(config) + "\n", encoding="utf-8")
PY
(
    cd "$practice/formal"
    antt check --no-cache src/Lib.antt
)
