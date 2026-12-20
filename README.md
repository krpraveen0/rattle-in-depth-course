# Rattle In Depth

**New to Rattle?** Start with [Learn Rattle by Building](learn-rattle/). Six guided lessons take you from a credit cap to a tool-budget gate, with worked examples, mini-projects, and quick checks. [Notion lessons](https://app.notion.com/p/43cc633ae23a813e9112c98d60b04598?pvs=204)

A hands-on EngineeringCoders course for software and AI engineers. Follow Anthropic's Rattle research preview from source parsing and contracts through AnTT, MIR and x86-64. Finish by specifying and testing a bounded agent tool-budget policy.

[![Launch in Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new/krpraveen0/rattle-in-depth-course)

[Notion course](https://app.notion.com/p/43cc633ae23a81b5908ef0d8df1cdf63?pvs=204) · [Architecture](docs/architecture.md) · [Curriculum](docs/curriculum.md)

The Notion edition uses workspace permissions. This repository contains the same course material for all learners.

## Start here

1. Open the repository in Codespaces and wait for **postCreateCommand** in the creation log to finish. It downloads the pinned upstream tree, installs the pinned Rust nightly, and builds AnTT. The setup handles the first toolchain build. It needs outbound access to GitHub and Rust distribution and crate servers.
2. In the terminal, work through the module READMEs in order. Run the complete course from the repository root with:

   ```bash
   bash scripts/run-all.sh
   ```
3. For a rerun after an interrupted setup, run `bash scripts/setup.sh` in the repository root. Lab output goes to `.lab-work/logs/`. The first proof in a fresh cache can take longer than later runs.

Local learners need x86-64 Linux, Bash, GNU coreutils, curl, ripgrep, Python 3, a C toolchain and binutils. Run the same setup and lab scripts. The labs use no API keys.

## Modules

| Module | What you do |
| --- | --- |
| [01 · Map the toolchain](module-01/) | Identify the dispatcher, build stages and theorem entry points |
| [02 · Read a proof goal](module-02/) | Check a bound and inspect a deliberate open obligation |
| [03 · Parse Rattle source](module-03/) | Run the formal reference grammar on two .rt files |
| [04 · From contracts to MIR](module-04/) | Check the mathematical spec behind a shipped contract |
| [05 · From MIR to x86](module-05/) | Check an encode/decode pair and inspect its artifact |
| [06 · Assurance boundaries](module-06/) | Recheck the repository's modular-arithmetic proofs |
| [07 · Capstone](module-07/) | Specify and exercise a bounded tool-budget policy |

## Full-compiler companion

For a machine with AVX2, at least 32 GiB of RAM, a C toolchain and Bazelisk installed as `bazel`, run `bash scripts/full-compiler.sh`. This uses the upstream bootstrap and exercises the verified `cat` and expression-compiler targets. Upstream quotes four to six hours for the compiler bootstrap on 12 cores. See [upstream setup](https://github.com/anthropics/rattle/blob/3237c1496bb7566637d2bacf51c67d8c984d4e56/rattle/README.md#building-from-source).

## Upstream

The course downloads [Anthropic's Rattle repository](https://github.com/anthropics/rattle/tree/3237c1496bb7566637d2bacf51c67d8c984d4e56) at a fixed revision. Its license and notices stay with that checkout. Rattle and AnTT are research previews. Use the documented, trusted course inputs on an isolated host.

## Verification

All seven main labs passed in an isolated Debian 13 x86-64 environment. A second run built the pinned devcontainer Dockerfile and passed the same seven labs as the `vscode` user with four CPUs and 8 GiB of RAM. The module pages embed the complete per-lab stdout and stderr from the first run. Timings reflect the recorded host. [Devcontainer verification](https://github.com/krpraveen0/rattle-in-depth-course/actions/runs/50584773219)

[Complete lab run](verification/run-all.txt) · [Toolchain setup log](verification/setup.txt) · [Full-bootstrap prerequisite check](verification/full-compiler.txt) · [Module 05 raw instruction](verification/nop.bin)

The reference-compiler companion lowered the Module 03 and 07 fixtures to MIR, generated a Linux ELF, and ran its native checks successfully. [Native transcript](verification/stage0.txt) · [ELF artifact](verification/stage0-demo.elf)

The full-bootstrap prerequisite check exited 2 because this verification host had 10,206,448 KiB of physical memory. The bootstrap, the Bazel demos and the capstone crate's compiled Rattle proofs require the companion's larger machine. They were outside this run.
