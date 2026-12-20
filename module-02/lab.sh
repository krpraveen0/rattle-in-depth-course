#!/usr/bin/env bash
set -euo pipefail
python3 scripts/lab_project.py 02
cd .lab-work/module-02
printf '%s\n' '$ antt check --no-cache src/Bounded.antt'
antt check --no-cache src/Bounded.antt
printf 'exit=0\n\n'
printf '%s\n' '$ antt check --no-cache src/Missing.antt'
set +e
antt check --no-cache src/Missing.antt 2>&1 | tee missing.txt
status=${PIPESTATUS[0]}
set -e
printf 'exit=%s\n' "$status"
test "$status" -eq 1
grep -Fq 'goal ?missing_bound' missing.txt
grep -Fq '⊢' missing.txt
