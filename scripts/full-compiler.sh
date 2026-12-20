#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/toolchain.sh

memory_kib=$(awk '/^MemTotal:/ {print $2; exit}' /proc/meminfo)
printf 'Machine: %s/%s; logical CPUs: %s; MemTotal: %s KiB\n' \
    "$(uname -s)" "$(uname -m)" "$(nproc)" "$memory_kib"

# A 32 GiB VM normally reports slightly less than 32 GiB as usable guest memory.
if [[ "$memory_kib" -lt $((30 * 1024 * 1024)) ]]; then
    printf '%s\n' 'Full bootstrap needs a 32 GiB or larger x86-64 Linux machine.' >&2
    exit 2
fi
if ! rg -qm1 '\bavx2\b' /proc/cpuinfo; then
    printf '%s\n' 'Full bootstrap requires AVX2.' >&2
    exit 2
fi
if [[ ! -x "$ANTT" ]]; then
    printf '%s\n' 'Run bash scripts/setup.sh before bootstrapping.' >&2
    exit 2
fi
if ! command -v bazel >/dev/null; then
    printf '%s\n' 'Install Bazelisk as bazel on PATH before running the companion builds.' >&2
    exit 2
fi

(
    cd "$RATTLE_UPSTREAM/antt"
    rustup target add --toolchain "$RATTLE_NIGHTLY" x86_64-unknown-linux-musl
)

cd "$RATTLE_UPSTREAM/rattle"
if [[ ! -x build/rattle ]]; then
    ./bootstrap.sh
fi
printf 'hello\n' | bazel run //tests/programs/cat
bazel build //examples/exprc/cli
printf '1 2 add 7 mul neg\n' | bazel-bin/examples/exprc/cli/cli > build/course-exprc
chmod +x build/course-exprc
build/course-exprc

mkdir -p course_budget
cp -r "$course_root/module-07/rattle-crate/." course_budget/
bazel build //course_budget:tool_budget
