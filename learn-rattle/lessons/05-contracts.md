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

1. In [Lib.antt](../proof/Lib.antt), temporarily replace the proof body of `exact_debit` with `?show_exact_debit`.
2. Run `bash learn-rattle/run-practice.sh` and read the displayed inputs, `enough` premise, and equality.
3. Find a counterexample to the equality when the premise is removed. Try available 9 and cost 10.
4. Restore `exact_debit available cost enough = grind enough` and rerun until every declaration is admitted with zero holes.
5. Compare `approve_step` and `decline_step`. Name the number that decreases in both proofs and which counter increases in each.

**Worked answer.** Without the premise, the request costing 10 is refused, leaving 9. Adding the refused cost would give 19 rather than 9. The premise tells the proof that the approval branch applies. In both accounting lemmas `pending` decreases by one.

The exercise checks the mathematical model and its accounting lemmas. A full proved Rattle build checks the connection between an implementation and its stated contract.

[Next lesson · Put the policy together](06-capstone.md)
