# 6. Put the policy together

**You build a capped tool-budget gate.** Allow 40 minutes, plus an optional native rebuild.

Your application receives tool requests with an identical debit per request. Each processed request needs an explicit decision. The caller wants a summary of approvals, refusals, and remaining credits.

```mermaid
flowchart TD
    Inputs["Starting budget and request count"] --> Cap["Cap the request count"]
    Cap --> Batch["Process each allowed request"]
    Batch --> Wallet["Apply the wallet decision"]
    Wallet --> Report["Return counts and remaining balance"]
```

Start with a balance of 9, a cost of 4, and four requests. Predict the report before you open [main.rt](../src/main.rt). Explain which function makes the decision and which function updates the wallet.

## Mini-project · Add the cap at the caller boundary

Create your own starter from the repository root. The command prints the file to edit and the exact practice command for that copy.

```bash
python3 learn-rattle/start-project.py 06
```

The starter has a `run_capped` stub and all three checks already in `src/main.rt`. Run it once, then replace the current uncapped forwarding with the completed policy.

1. In your starter's `src/batch.rt`, find the `run_capped` function. Its four parameters are initial budget, per-request cost, requested count, and cap.
2. Compute the allowed count using the cap from Lesson 1.
3. Pass that count into `run_batch` and return its report.
4. Compare your results with these cases. The supplied checks use status 4 for a mismatch.

| Initial | Cost | Requested | Cap | Approved | Declined | Remaining |
| --- | --- | --- | --- | --- | --- | --- |
| 9 | 4 | 4 | 3 | 2 | 1 | 1 |
| 9 | 4 | 4 | 0 | 0 | 0 | 9 |
| 0 | 0 | 255 | 2 | 2 | 0 | 0 |

Only processed requests enter the result counters. When the limit is zero, the budget remains intact because nothing runs.

**Worked answer.** Replace the stub with this version after trying the exercise.

```rattle
pub fn run_capped(initial: u8, cost: u8, requests: u8, limit: u8) -> Report {
    let allowed = crate::cap::cap(requests, limit);
    run_batch(initial, cost, allowed)
}
```

## Run it in two ways

```bash
bash learn-rattle/run-practice.sh
bash learn-rattle/run-native.sh
```

Run the printed command against your starter after edits. The commands above exercise the reference sources in the repository. The quick runner uses the shared language subset via Rust with overflow checking and separately checks the AnTT model. The native runner asks the upstream Rattle reference compiler to build and run the actual `.rt` files in unproved mode. It emits an ELF and prints the exit status. Rebuilding can take tens of minutes.

## Explain what you built

You are ready for the internals course when you can point to the guard that prevents an invalid subtraction, explain why a refusal leaves the balance unchanged, and state the invariant that connects all three loop counters. Explain which statements the proofs check and which concrete cases the executable tests.

A deployed tool gateway would also need an atomic wallet update and a stable request identifier to prevent duplicate charges after retries. Those belong to the storage and request handling layer.

[Continue into the compiler internals](../../README.md#modules)

## Recorded native result

The upstream Rattle reference compiler produced a Linux x86-64 executable. It returned status 0 after the cap, approval, wallet, and batch boundary checks in the reference harness. The capped-entry-point exercise has its own quick-runner checks. [Native transcript](../verification/native.txt) · [Native ELF](../verification/learning-projects.elf)
