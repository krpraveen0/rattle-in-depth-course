# 01 · Map the toolchain

## Learning objective

Trace a build from the `rattle` CLI to the source that checks the proof and the source that emits the executable. Distinguish a toolchain build from a program build.

## Read the data flow

The repository contains three toolchain projects. Cargo compiles the Rust implementation of AnTT. Rattle's Bazel rules orchestrate program compilation and verification, with a compiler that is itself written in Rattle. The x86 model has AnTT definitions used in proofs and a Lean implementation paired with a standalone runner. Each project has its own version pins and trust boundary.

Start at `compiler/cli/rattle/src/main.rt`. The dispatch selects operations on different intermediate artifacts. `Mir` lowers a program to machine-independent form. `Contracts`, `Theorem` and `Verdict` participate in the proof pipeline, with the verdict assembling a program-level claim. `Bodies`, `Export`, `Object` and `Link` support compilation workflows with different visibility across crate boundaries. For the proved executable path, follow the verdict to the backend's whole-program build.

The pattern generalizes to CI systems that promote immutable artifacts. A downstream job can only claim what its upstream artifact records. Keep the revision, target and build mode next to the artifact ID.

## Lab

From the repository root:

```bash
bash scripts/run-lab.sh 01
```

Read the real dispatch and follow these source files in the pinned checkout.

| Start at | Follow to |
| --- | --- |
| `rattle/compiler/cli/rattle/src/main.rt` | `Step::Verdict` and its call to `proofs::verdict` |
| `rattle/compiler/proving/prover/src/verdict.rt` | `program_theorem` and the statement it builds |
| `rattle/compiler/backend/refinement/linux/specs/Executable.antt` | `IsCompiledFrom` and the behavior it relates |

## Checkpoint

Which of the printed commands links checked claims across crates? Identify `Verdict`. Identify `Link` separately as an operation that combines object code. A command name is only the first clue. Follow its call graph before assigning any guarantee.

## Common pitfalls

- Commands run from the course root. Paths beginning with `rattle/` in the transcript are relative to the downloaded upstream root.
- If the toolchain probe fails, wait for Codespaces setup to finish or rerun `bash scripts/setup.sh`. The Rust nightly is pinned by AnTT, so a machine's globally installed compiler is irrelevant to the lab.

## Recorded terminal output

From the isolated Debian 13 x86-64 verification run. [Raw transcript](../verification/module-01.txt)

```text
System: Linux/x86_64
Pinned upstream: 3237c1496bb7566637d2bacf51c67d8c984d4e56
rustc 1.99.0-nightly (d453bdd8f 2026-08-14)

Top-level projects
antt
rattle
skills
x86-model

Build-tool pins
9.3.1
leanprover/lean4:v4.33.1

CLI dispatch
    match arguments.step {
        Step::Expand => expand::run(&arguments, &pool),
        Step::Logic => proofs::logic(&arguments),
        Step::Contracts => proofs::contracts(&arguments, &pool),
        Step::Theorem => proofs::theorem(&arguments, &pool),
        Step::Typing => proofs::typing(&arguments),
        Step::Verdict if arguments.image.is_some() => {
            proofs::conditional_verdict(&arguments, &pool)
        }
        Step::Verdict => proofs::verdict(&arguments, &pool),
        Step::Interpret => interpret::run(&arguments),
        Step::Build => {
            build::build(&arguments, &pool, &started, most)?;
            pool.end(started);
            Ok(())
        }
        Step::Bodies => bodies::bodies(&arguments, &pool),
        Step::Export => bodies::export(&arguments),
        Step::Object if !matches!(arguments.level(), Level::Baseline) => {
            bodies::object(&arguments, &pool)
        }
        Step::Interface
        | Step::CodegenInterface
        | Step::Shims
        | Step::Mir
        | Step::Object
        | Step::Imports
        | Step::Link => { cli::compile(&arguments, &pool) }
        Step::TestList => testing::list(&arguments, &pool),
    }

Proof and refinement entry points
rattle/compiler/proving/prover/src/verdict.rt:299:fn program_theorem<level l>(
rattle/compiler/backend/refinement/linux/specs/Executable.antt:370:pub record IsCompiledFrom (defaults : RuntimeConfig) (program : Program) (main : FunctionId)
```
