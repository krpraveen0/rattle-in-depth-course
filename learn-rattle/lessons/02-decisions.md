# 2. Return a decision with the balance

**You build a single-request authorizer.** Allow 25 minutes.

A wallet has 9 credits. A request costing zero succeeds and leaves 9. A request costing 10 fails and also leaves 9. How could your caller distinguish those results?

## Give each result a name

An enum lists the possible shapes of a value. Each variant in [decision.rt](../src/decision.rt) carries a balance, and its name tells the caller which decision was made.

```rattle
#[derive(Drop)]
pub enum Decision {
    Approved(u8),
    Declined(u8),
}

pub fn decide(available: u8, cost: u8) -> Decision {
    if cost <= available {
        Decision::Approved(available - cost)
    } else {
        Decision::Declined(available)
    }
}
```

Pause at `available - cost`. The condition above it gives you a reason the subtraction stays in range. The same condition allows a request costing exactly the available balance. In plain Rattle, the toolchain can derive permission to discard this enum from its fields through `#[derive(Drop)]`.

Now read the check in the caller. A `match` considers both the variant and the number inside it. The wildcard handles every other result. The expected arm evaluates to unit, written `()`, and execution continues.

```rattle
match decision::decide(9, 9) {
    decision::Decision::Approved(0) => (),
    _ => return 2,
};
```

## Mini-project · Distinguish unchanged balances

Create your own starter from the repository root. The command prints the file to edit and the exact practice command for that copy.

```bash
python3 learn-rattle/start-project.py 02
```

Fill in the branch in the starter's `src/decision.rt` and run the checks. Then add two matches in that copy's `src/main.rt`.

Make the wildcard return status 2 in each new check, then rerun the command printed for your starter.

| Call | Expected pattern |
| --- | --- |
| `decide(9, 0)` | Predict the variant and payload |
| `decide(0, 1)` | Predict the variant and payload |

**Hint.** Trace `cost <= available` independently for each call. The number inside the variant can stay the same regardless of the decision.

**Worked answer.** Use `cost <= available` to select the two variants. The additional check patterns are `decision::Decision::Approved(9)` and `decision::Decision::Declined(0)`. A switch from `<=` to `<` would also break the original `decide(9, 9)` check.

## Check your understanding

**Where does the stored wallet change in this function?** It computes a decision from two byte values. The caller can apply that decision to stored state, which you will build next.

[Next lesson · Update a wallet through a borrow](03-borrowing.md)
