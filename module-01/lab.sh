#!/usr/bin/env bash
set -euo pipefail
printf 'System: %s/%s\n' "$(uname -s)" "$(uname -m)"
printf 'Pinned upstream: %s\n' "$RATTLE_REVISION"
rustc +"$RATTLE_NIGHTLY" --version
cd "$RATTLE_UPSTREAM"
printf '\n%s\n' 'Top-level projects'
find . -mindepth 1 -maxdepth 1 -type d -printf '%f\n' | sort
printf '\n%s\n' 'Build-tool pins'
cat rattle/.bazelversion x86-model/lean-toolchain
printf '\n%s\n' 'CLI dispatch'
sed -n '/^    match arguments.step/,/^    }/p' rattle/compiler/cli/rattle/src/main.rt
printf '\n%s\n' 'Proof and refinement entry points'
rg -n '^pub record IsCompiledFrom|^fn program_theorem' \
    rattle/compiler/backend/refinement/linux/specs/Executable.antt \
    rattle/compiler/proving/prover/src/verdict.rt
