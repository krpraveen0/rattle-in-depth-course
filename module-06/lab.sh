#!/usr/bin/env bash
set -euo pipefail
cd "$RATTLE_UPSTREAM/rattle/logic/semantics/integers"
printf '%s\n' '$ antt check --no-cache src/Proofs/Modulo.antt'
antt check --no-cache src/Proofs/Modulo.antt
printf 'exit=0\n'
printf '\n%s\n' 'Shipped theorems in Proofs/Modulo.antt'
rg -n '^  pub (modulo-lt|modulo-add|modulo-sub|modulo-mul)' src/Proofs/Modulo.antt
