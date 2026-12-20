#!/usr/bin/env bash
set -euo pipefail
python3 scripts/lab_project.py 07
(
    cd .lab-work/module-07
    printf '%s\n' '$ antt check --no-cache src/Lib.antt'
    antt check --no-cache src/Lib.antt
    printf 'exit=0\n'
    printf '\n%s\n' '$ antt nf --whole --no-cache src/Lib.antt parses_policy'
    antt nf --whole --no-cache src/Lib.antt parses_policy | tee policy.txt
    grep -Fxq true policy.txt
)
printf '\n%s\n' '$ time python3 module-07/budget.py'
time python3 module-07/budget.py
