# 06 · Assurance boundaries

## Learning objective

Recheck an upstream proof without reading the AnTT result cache. Make a defensible claim about what the run establishes.

## Read the statement first

Rattle gives machine integer operations a mathematical interpretation. Its integer semantics include a lemma that under a positive modulus `n`, `modulo a n` is less than `n`. The same proof source includes identities for addition, subtraction and multiplication. A modular remainder property is useful when reasoning about wraparound representations and signed-to-unsigned relationships.

AnTT checks the theorem under its imported definitions, proof implementation and enabled extensions. A full Rattle claim also needs fault-free MIR, a linked program verdict and the backend refinement assumptions. An FFI boundary, external effects, memory exhaustion and real OS behavior each deserve explicit treatment in any review of a deployed artifact.

## Lab

```bash
bash scripts/run-lab.sh 06
```

The script runs `antt check --no-cache` on the original `rattle/logic/semantics/integers/src/Proofs/Modulo.antt`. It prints the theorem signatures after an accepted check. Read the quantified positive-modulus assumption above their definitions. Then compare the result with the claims and limits in the upstream threat model.

## Checkpoint

Write a three-line assurance note. Name the checked artifact, the mathematical property, and the boundary of the evidence. A strong statement mentions the pinned source and the AnTT kernel, and does not infer that a product binary or real CPU was checked.

## Common pitfalls

- Rerunning with the cache disabled is a deliberate check of the source. It can take longer than a repeat of a cached lab.
- A prerequisite failure from the full-compiler companion is a machine setup result. It provides no evidence about the proofs inside production compiler stages.

## Recorded terminal output

From the isolated Debian 13 x86-64 verification run. [Raw transcript](../verification/module-06.txt)

```text
$ antt check --no-cache src/Proofs/Modulo.antt
src/Proofs/Modulo.antt: 9 declaration(s) admitted, 0 rejected, 0 with holes; native code enabled (nat: "native-extensions" in the project file): it answered in the checks of 547 of the kernel item(s) this session admitted
exit=0

Shipped theorems in Proofs/Modulo.antt
20:  pub modulo-lt : (a : ℤ) → modulo a n < n
42:  pub modulo-add : (a b : ℤ) → modulo (a +ℤ b) n ≡ (modulo a n + modulo b n) % n
52:  pub modulo-sub : (a b : ℤ) → modulo (a -ℤ b) n ≡ (modulo a n + (n - modulo b n)) % n
56:  pub modulo-mul : (a b : ℤ) → modulo (a *ℤ b) n ≡ modulo a n * modulo b n % n
```

## Rechecking the bootstrap backend

The reference-compiler run in Module 07 also checks the upstream `rattle/bootstrap/proof/src/Theorem.antt` directly with AnTT. The following is the complete proof log from that run. The theorem is for the small bootstrap backend and assumes fault-free MIR. The tool's reported memory limit is a configured upper bound. [Complete raw proof log](../verification/stage0-backend-proof.txt)

```text
src/Compiled.antt: note: 258 note(s) or warning(s) in 119 imported module(s) aren't shown. `antt report src/Compiled.antt` lists them
src/Compiled.antt: 1 declaration(s) admitted, 0 rejected, 0 with holes; from the cache ON TRUST, neither elaborated nor checked again (--no-cache checks everything): 2380 of 2390 imported module(s) whole (112937 kernel item(s)), 1 module(s) in part (7 declaration group(s)); native code enabled (nat, char, string: "native-extensions" in the project file): it answered in the checks of 45 of the kernel item(s) this session admitted, and the items admitted on trust had no check in it; 1116 module(s) taken from the cache import an extension's module themselves: the runs that cached them, and those that cached what rests on them, checked with native code enabled; each task was allowed 400000000000 steps (--step-limit; the default is 50000000) and 256GiB of values (--memory-limit; the default is 8GiB)
```
