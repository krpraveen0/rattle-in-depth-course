# 05 · From MIR to x86

## Learning objective

Check a concrete encoded instruction with the upstream AnTT machine model, then distinguish that calculation from the compiler's refinement theorem.

## Bytes, dialect and refinement

Decoding depends on CPU features and operating mode. The lab builds a 64-bit baseline dialect, encodes a `nop` instruction, checks that the result is a one-byte sequence containing `0x90`, and decodes that sequence under the same dialect. `objdump` gives an independent inspection of those bytes.

Rattle normally starts at MIR, then chooses baseline, dev or O3 code generation. Dev and O3 specialize at different times and with different budgets. The backend assembles and links the result into Linux ELF. The repository's theorem connects the observable behavior of that full executable to MIR in its x86/Linux model, subject to the model's conditions. An instruction codec calculation only probes the encoding boundary.

## Lab

```bash
bash scripts/run-lab.sh 05
```

Read both booleans, then note the address and mnemonic in the disassembly. The raw instruction artifact is `.lab-work/module-05/nop.bin`. Its digest is printed in the transcript. The file contains a single verified-by-evaluation example byte. It is a disassembly input, not a loadable program.

Read `rattle/compiler/backend/README.md` and then `rattle/compiler/backend/refinement/README.md` in the upstream checkout. Compare that refinement statement with the narrower encoder and decoder calculations.

## Checkpoint

What extra objects must a backend proof relate beyond a single instruction? Identify the compiled program, the MIR program, and the modeled host and observable behavior for the run.

## Common pitfalls

- Preserve the explicit x86-64 architecture passed to `objdump`. The input is raw bytes, so it has no ELF header to advertise its architecture.
- The encoder can choose among variants. A differently configured dialect or instruction can produce a different legal encoding.

## Recorded terminal output

From the isolated Debian 13 x86-64 verification run. [Raw transcript](../verification/module-05.txt)

```text
$ antt nf --whole --no-cache --step-limit 2000000000 src/Lib.antt one_byte_encoding
src/Lib.antt: note: this answer rests on 1 native extension(s) enabled (--allow-native-ext, or the project file) (`antt report` has more, under `trust`)
true

$ antt nf --whole --no-cache --step-limit 2000000000 src/Lib.antt decodes_to_nop
src/Lib.antt: note: this answer rests on 1 native extension(s) enabled (--allow-native-ext, or the project file) (`antt report` has more, under `trust`)
true

$ objdump -D -b binary -m i386:x86-64 nop.bin

nop.bin:     file format binary


Disassembly of section .data:

0000000000000000 <.data>:
   0:	90                   	nop

$ sha256sum nop.bin
9e076ceaf246b6003d9c2680a2b4cf0bffd069805902b0b5edeebf49039fe4bd  nop.bin
```
