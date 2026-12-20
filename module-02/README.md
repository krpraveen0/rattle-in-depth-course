# 02 · Read a proof goal

## Learning objective

Read a typed proof goal and supply the hypothesis that prevents an unsigned-byte increment from exceeding its range.

## Contracts and evidence

A proposition appears as a type in AnTT. A proof is a term inhabiting that type. The signature below says that for any natural number `x`, evidence of `x < 255` implies evidence that `x + 1 < 256`. The implication is a function type. `omega` finds a term for this linear arithmetic obligation. The kernel checks the resulting term. Rattle uses the same distinction between a generated obligation and evidence when it verifies arithmetic.

```antt
from Prim.Native.Nat use ℕ, ◌+◌, ◌<◌

pub increment_fits : (x : ℕ) → x < 255 → x + 1 < 256
increment_fits x below = omega below
```

A runtime validation layer can reject a bad input or use checked arithmetic. An internal caller of a verified primitive can instead carry the argument bound through its own contract. Choose a contract that fits the interface and explicitly test the boundary where the two paths meet.

## Lab

```bash
bash scripts/run-lab.sh 02
```

The script checks `Bounded.antt` and then deliberately checks `Missing.antt`, where `x < 256` supplies one fewer bit of information about the upper boundary. Read the hypotheses and the goal after `⊢`. The lab passes only if the first check accepts and the second exits with AnTT's refusal status.

## Checkpoint

Give a witness that satisfies the weaker input bound and violates the conclusion. At `x = 255`, the premise holds and the mathematical sum is 256. The needed instruction is a different operation or a stronger caller precondition. Editing the proof alone cannot make that statement true.

## Common pitfalls

- AnTT's math on `ℕ` is not u8 arithmetic. The point of the conclusion is to prove representability in the machine type.
- A named hole is a debugging tool. Keep strict checking for the passing case. An import or Unicode token error is a different failure from the intended open obligation.

## Recorded terminal output

From the isolated Debian 13 x86-64 verification run. [Raw transcript](../verification/module-02.txt)

```text
$ antt check --no-cache src/Bounded.antt
src/Bounded.antt: 1 declaration(s) admitted, 0 rejected, 0 with holes; native code enabled (nat: "native-extensions" in the project file): it answered in the checks of 2 of the kernel item(s) this session admitted
exit=0

$ antt check --no-cache src/Missing.antt
src/Missing.antt:4:32: goal ?missing_bound in `increment_fits`
    x : ℕ
    within_byte : x < 256
  ⊢ x + 1 < 256  (unfolded: suc (x + 1) ≤ 256)
    (to paste this, add: from Prim.Native.Nat use suc, ◌≤◌)
src/Missing.antt: 0 declaration(s) admitted, 0 rejected, 1 with holes; native code enabled (nat: "native-extensions" in the project file): it answered in none of the checks by which this session admitted an item
exit=1
```
