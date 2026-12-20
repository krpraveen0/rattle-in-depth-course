#!/usr/bin/env bash
set -euo pipefail
python3 scripts/lab_project.py 05
cd .lab-work/module-05
printf '%s\n' '$ antt nf --whole --no-cache --step-limit 2000000000 src/Lib.antt one_byte_encoding'
antt nf --whole --no-cache --step-limit 2000000000 src/Lib.antt one_byte_encoding | tee encode.txt
grep -Fxq true encode.txt
printf '\n%s\n' '$ antt nf --whole --no-cache --step-limit 2000000000 src/Lib.antt decodes_to_nop'
antt nf --whole --no-cache --step-limit 2000000000 src/Lib.antt decodes_to_nop | tee decode.txt
grep -Fxq true decode.txt

# The two computations above check exactly this input byte.
printf '\220' > nop.bin
printf '\n%s\n' '$ objdump -D -b binary -m i386:x86-64 nop.bin'
objdump -D -b binary -m i386:x86-64 nop.bin
printf '\n%s\n' '$ sha256sum nop.bin'
sha256sum nop.bin
