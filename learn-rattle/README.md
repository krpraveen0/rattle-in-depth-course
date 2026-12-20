# Learn Rattle by Building a Tool Budget

You're building a small policy that decides whether an AI application can charge credits for a tool request. Start with a function that caps a number. Add explicit approval and refusal, mutate a wallet through a borrow, and handle a batch. Then state and check mathematical properties of the policy.

Use one lesson at a time. Predict the answer before running a program, make one change, and check the case that could disprove your prediction. Allow roughly three hours of study, plus initial setup and an optional native build.

## Get ready

Open the [course repository in Codespaces](https://codespaces.new/krpraveen0/rattle-in-depth-course) and wait for setup. In a supported local x86-64 Linux environment run `bash scripts/setup.sh` from the root.

```bash
bash learn-rattle/run-practice.sh
```

## Work in a starter copy

Start the first mini-project and follow the printed path and command.

```bash
python3 learn-rattle/start-project.py 01
```

Choose `01` through `06` for the corresponding lesson. Each copy has one incomplete mini-project and working earlier pieces. Run the supplied tests before filling the missing work. The default reference sources are available for comparison, and a fresh starter copy always starts from the same baseline.

The quick runner translates two small pieces of entry-point scaffolding for Rust, then runs the examples with overflow checks enabled. The function bodies come from the same `.rt` files. It also checks the AnTT mathematical model with the pinned AnTT tool. A failure in the runtime suite returns 1 for the cap, 2 for decisions, 3 for the wallet, or 4 for batches.

| Lesson | Mini-project | What you'll learn |
| --- | --- | --- |
| [1. Read and change your first program](lessons/01-first-program.md) | Credit cap | Function signatures, `u8`, tail expressions, branches |
| [2. Return a decision with the balance](lessons/02-decisions.md) | Single-request authorizer | Enums, payloads, `match`, zero and exact-cost boundaries |
| [3. Update a wallet through a borrow](lessons/03-borrowing.md) | Mutable credit wallet | Structs, ownership, `&mut`, local state changes |
| [4. Process a batch of requests](lessons/04-loops.md) | Batch meter | Loops, initialization, progress, counting invariants |
| [5. Check a mathematical claim](lessons/05-contracts.md) | No-growth proof | AnTT, contracts, premises, postconditions, proof obligations |
| [6. Put the policy together](lessons/06-capstone.md) | Tool-budget gate | End-to-end cases, native execution, evidence and its scope |

Each mini-project has a worked solution and a separate change for you to try. Read the prompt, attempt the change in the indicated file, and then look at the solution. The default files form the capstone reference implementation.

## Run the native Rattle build

```bash
bash learn-rattle/run-native.sh
```

This uses the upstream **Rattle reference compiler** in unproved mode and executes its Linux ELF on an AVX2-capable host. A fresh run can take tens of minutes. In this mode a successful run is evidence for the cases in the harness. AnTT checks the separate mathematical model in Lesson 5. Checking Rattle contracts against compiled implementations requires the full self-hosted compiler described in the [course README](../README.md#full-compiler-companion).

The [original module sequence](../README.md#modules) continues from this beginner path into the grammar, MIR, backend, and processor model.

[Recorded quick-check terminal output](verification/practice.txt)

The checked reference program also ran as a native Linux x86-64 ELF. [Native transcript](verification/native.txt) · [Native ELF](verification/learning-projects.elf) · [Starter check results](verification/starter-checks.txt)
