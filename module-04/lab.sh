#!/usr/bin/env bash
set -euo pipefail
printf '%s\n' 'Upstream contract and body'
sed -n '/^pub fn max(/,/^}/p' "$RATTLE_UPSTREAM/rattle/tests/programs/separate/a/src/lib.rt"
printf '\n%s\n' 'Upstream generated-record proof'
sed -n '/^pub max /,+1p' "$RATTLE_UPSTREAM/rattle/tests/programs/separate/a/proofs/Lib.antt"
printf '\n%s\n' 'Executable operator definitions in MIR'
rg --no-heading -n -m 5 '^pub data (BinOp|Operand|Instruction)|^pub record (Body|Instruction)' \
    "$RATTLE_UPSTREAM/rattle/logic/semantics/language/src" | sed "s|$RATTLE_UPSTREAM/||"
python3 scripts/lab_project.py 04
cd .lab-work/module-04
printf '\n%s\n' '$ antt check --no-cache src/Lib.antt'
antt check --no-cache src/Lib.antt
printf 'exit=0\n'
