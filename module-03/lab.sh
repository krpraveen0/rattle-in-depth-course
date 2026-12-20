#!/usr/bin/env bash
set -euo pipefail
python3 scripts/lab_project.py 03
cd .lab-work/module-03
printf '%s\n' '$ antt nf --whole --no-cache src/Parse.antt good_parses'
antt nf --whole --no-cache src/Parse.antt good_parses | tee good.txt
grep -Fxq true good.txt
printf '\n%s\n' '$ antt nf --whole --no-cache src/Parse.antt bad_parses'
antt nf --whole --no-cache src/Parse.antt bad_parses | tee bad.txt
grep -Fxq false bad.txt
