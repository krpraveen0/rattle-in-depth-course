# 5. Check a mathematical claim

**You build proofs for the balance rule and the batch counters.** Allow 35 minutes.

Your runtime tests exercise several examples. Now ask for something stronger about the mathematical rule. For *every* available balance and cost, should the remaining balance ever grow?

## Start with a specification

AnTT models the policy using natural numbers. Here is a section of [Lib.antt](../proof/Lib.antt). `leb` computes the comparison and `cond` picks a result from it.

```antt
abbrev pub after : ℕ → ℕ → ℕ
after available cost = cond (leb cost available) (available - cost) available

pub no_growth : (available cost : ℕ) → after available cost ≤ available
no_growth available cost = grind
```

Read the signature in words. For any pair of natural numbers, `after available cost` is at most `available`. `grind` searches for evidence of that claim and AnTT checks the resulting proof term.

Now combine that result with a premise about the input.

```antt
pub fits_byte : (available cost : ℕ) → available < 256 → after available cost < 256
fits_byte available cost below = omega (no_growth available cost, below)
```

The name `below` refers to the evidence that the input fits a byte. `omega` combines the two inequalities. This explicitly links a result about mathematical natural numbers to the range you use in the program.

## Where Rattle contracts fit

The original course contains this same rule written as a Rattle contract. Read the [crate and specification](../../module-07/rattle-crate/) together.

```rattle
#[total]
pub fn remaining(available: u8, cost: u8) -> u8
    ensures { result ≡ specs.left available cost }
{
    if cost <= available { available - cost } else { available }
}
```

`result` names the returned value. `specs.left` is the crate's mathematical model. An `ensures` clause expresses a postcondition and a `requires` clause supplies a premise a verified caller must establish.

## Mini-project · Read a goal and finish its proof

Create your own starter from the repository root. The command prints the file to edit and the exact practice command for that copy.

```bash
python3 learn-rattle/start-project.py 05
```

The starter already contains the named hole. Run it to inspect the goal, then edit the starter's `proof/Lib.antt`.

1. In your starter's `proof/Lib.antt`, find `?show_exact_debit` in `exact_debit`.
2. Run the practice command printed for your starter and read the displayed inputs, `enough` premise, and equality.
3. Find a counterexample to the equality when the premise is removed. Try available 9 and cost 10.
4. Write `exact_debit available cost enough = grind enough` and rerun until every declaration is admitted with zero holes.
5. Compare `approve_step` and `decline_step`. Name the number that decreases in both proofs and which counter increases in each.

**Worked answer.** Without the premise, the request costing 10 is refused, leaving 9. Adding the refused cost would give 19 rather than 9. The premise tells the proof that the approval branch applies. In both accounting lemmas `pending` decreases by one.

The exercise checks the mathematical model and its accounting lemmas. A full proved Rattle build checks the connection between an implementation and its stated contract.

## What an open goal looks like

This is the complete output from running the proof starter before filling its hole. Read the context above `⊢` first. The line beginning with `⊢` is the equality you owe. The check succeeds after the hole is filled.

```text
Quick runtime checks using rustc with overflow checks enabled
Quick project executable exit=0

Independent proof check using the pinned AnTT
src/Lib.antt:16:37: goal ?show_exact_debit in `exact_debit`
    available : ℕ
    cost : ℕ
    enough : cost ≤ available
  ⊢ after available cost + cost ≡ available  (unfolded: cond (is_le (compare cost available)) (available - cost) available + cost ≡ available)  (`is_le (compare cost available)` computes no further: `is_le` matches on `compare cost available`)
    (to paste this, add: from Prim.Native.Nat use compare; from native.Bool use is_le)
src/Lib.antt: 8 declaration(s) admitted, 0 rejected, 1 with holes; native code enabled (nat: "native-extensions" in the project file): it answered in the checks of 29 of the kernel item(s) this session admitted
```

## Check your understanding

**Which fact lets you select the approval branch?** The named premise `enough` tells you that cost is at most the available balance.

**Why can the Rattle function return a byte?** In the successful branch the subtraction is nonnegative and no larger than the old balance. In the refusal branch the original byte is returned.

[Next lesson · Put the policy together](06-capstone.md)
