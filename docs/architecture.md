# Rattle architecture and source map

**Upstream revision** [anthropics/rattle@3237c1496bb7566637d2bacf51c67d8c984d4e56](https://github.com/anthropics/rattle/tree/3237c1496bb7566637d2bacf51c67d8c984d4e56)

Rattle is a self-hosted, Rust-like systems language that checks contracts in AnTT, a Rust implementation of a proof assistant based on predicative Cartesian cubical type theory. The monorepo includes two Rattle front ends, the Rattle compiler's proof and code-generation paths, and models of x86-64 and its Linux process environment.

```mermaid
flowchart TD
    Source["Rattle source and contracts"] --> Front["CLI and front end"]
    Front --> MIR["MIR"]
    Front --> Goals["Derivations and proof goals"]
    Proofs["AnTT proofs and tactics"] --> Check["AnTT and Rattle logic checker"]
    Goals --> Check
    MIR --> Verdict["Linked program verdict"]
    Check --> Verdict
    Verdict --> Backend["MIR optimization and x86 code generation"]
    Backend --> ELF["Linux ELF"]
    Model["x86-64 and Linux semantics"] --> Relation["Backend refinement theorem"]
    MIR --> Relation
    ELF --> Relation
```

The diagram follows a proved build without foreign code. The refinement theorem relates a linked executable to the program's MIR in the stated machine model. It does not describe work done by an ELF at startup. The bootstrap and unproved compilation paths have separate assurance properties.

## Trace the implementation

| Question | Read in order | What to look for |
| --- | --- | --- |
| What does the command run? | [CLI main](https://github.com/anthropics/rattle/blob/3237c1496bb7566637d2bacf51c67d8c984d4e56/rattle/compiler/cli/rattle/src/main.rt), [driver](https://github.com/anthropics/rattle/tree/3237c1496bb7566637d2bacf51c67d8c984d4e56/rattle/compiler/driver) | Argument dispatch, worker pool, separate build, MIR, contracts, theorem, verdict, object and link operations |
| How does code become MIR? | [Compiler stages](https://github.com/anthropics/rattle/tree/3237c1496bb7566637d2bacf51c67d8c984d4e56/rattle/compiler), [reference front end](https://github.com/anthropics/rattle/blob/3237c1496bb7566637d2bacf51c67d8c984d4e56/rattle/reference/README.md) | Parsing and expansion, path resolution, trait and type solving, elaboration with explicit drops, borrow analysis and MIR lowering. The executable AnTT reference has its own implementations and acceptance limits. |
| Where do obligations come from? | [Proving](https://github.com/anthropics/rattle/tree/3237c1496bb7566637d2bacf51c67d8c984d4e56/rattle/compiler/proving), [derivation checker](https://github.com/anthropics/rattle/blob/3237c1496bb7566637d2bacf51c67d8c984d4e56/rattle/logic/checker/README.md) | Derivations describe ownership steps. AnTT checks which rules apply and exposes residual functional goals. Values and loans have distinct representations, and derivation lowering is checked against the function's MIR. |
| What does AnTT check? | [AnTT overview](https://github.com/anthropics/rattle/blob/3237c1496bb7566637d2bacf51c67d8c984d4e56/antt/docs/overview.md), [kernels](https://github.com/anthropics/rattle/tree/3237c1496bb7566637d2bacf51c67d8c984d4e56/antt/kernels) | The surface language elaborates terms and tactics, then checks core terms. Acceptance says a term inhabits its declared type under the selected imports, extensions and axioms. |
| What crosses crate boundaries? | [Backend pipeline](https://github.com/anthropics/rattle/blob/3237c1496bb7566637d2bacf51c67d8c984d4e56/rattle/compiler/backend/README.md), [verdict](https://github.com/anthropics/rattle/blob/3237c1496bb7566637d2bacf51c67d8c984d4e56/rattle/compiler/proving/prover/src/verdict.rt) | Interface, MIR bodies, reachable generic and inline exports, and object artifacts have different consumers. A proved executable is built whole from the verdict. |
| How does a claim reach the executable? | [MIR semantics](https://github.com/anthropics/rattle/blob/3237c1496bb7566637d2bacf51c67d8c984d4e56/rattle/logic/semantics/README.md), [refinement theorem](https://github.com/anthropics/rattle/blob/3237c1496bb7566637d2bacf51c67d8c984d4e56/rattle/compiler/backend/refinement/README.md), [x86 model](https://github.com/anthropics/rattle/blob/3237c1496bb7566637d2bacf51c67d8c984d4e56/x86-model/README.md) | `IsCompiledFrom` relates fair modeled executable runs to fair MIR runs under the theorem's assumptions and exceptions. The standalone runner is Lean, while the Rattle proofs consume AnTT model definitions. |

## Follow one function

The repository's `rattle/tests/programs/separate/a` crate offers a small complete trace. Its `max` implementation branches on two `u8` arguments. The postcondition compares the result with `specs.larger`, an AnTT function on mathematical natural numbers. The theorem generator supplies a `max-needs` record for the proof. The handwritten proof splits on the path fact for the branch and supplies each branch's equality. Source, mathematical specification, proof of the source's lowered behavior and the backend's refinement statement are four separate objects.

`requires` is a verified caller's obligation. `ensures` describes normal return. `#[total]` adds progress and absence of panics under the stated conditions. A reference's model exposes `now` for shared data and `old` and `new` around a mutable borrow. Ghost terms express invariants and ownership without executing with the program. Raw-pointer code may need separation logic to establish the right to access locations and to transfer that ownership.

## Toolchain and design trade-offs

- **Bootstrap.** Cargo builds AnTT with the pinned Rust nightly. AnTT executes the reference front end and a simple backend to produce a slow compiler without the prover. Later self-hosted stages add the full compiler, then produce two matching optimized builds. The [bootstrap](https://github.com/anthropics/rattle/blob/3237c1496bb7566637d2bacf51c67d8c984d4e56/rattle/bootstrap/README.md) relies on the Rust toolchain and AnTT, and no theorem covers the shipped product of the bootstrap.
- **Feedback vs. assurance.** Bazel rules expose incremental `.dev`, full proved builds and opt-out paths. Incremental checking helps solve local goals. A complete verdict checks the linked program. Unproved compilation has no Rattle proof guarantee.
- **Code sharing vs. specialization.** Baseline emits shared generic bodies. Dev specializes and folds within a budget. O3 adds rounds of MIR passes and lowers through two more IRs. The generators share an ABI and linker and can fall back to baseline.
- **Model boundary.** The end-to-end claim needs fault-free MIR and excludes foreign code. It allows some resource-exhaustion behavior and depends on fairness and the x86/Linux environment. The correctness of front-end translation and fidelity of the modeled host are assumptions. See the [threat model](https://github.com/anthropics/rattle/blob/3237c1496bb7566637d2bacf51c67d8c984d4e56/rattle/docs/THREAT_MODEL.md).
- **Practical scope.** The research preview targets x86-64 Linux. The upstream compiler bootstrap calls for 32 GiB of RAM and reports four to six hours on 12 cores. The language, library and package workflow are incomplete. Use the repository to study assurance for specific properties of parsers, arithmetic kernels and compilers. The upstream project bars deployment and verification of untrusted code.

## Design choices worth tracing

**Dependency-driven front end.** The driver's `Session` owns the crate's sources and derived results. A query key represents some output of the pipeline. Editing a file invalidates the dependent queries, largely grouped by batches of items from a file. Resolved items live outside the query engine and need their own invalidation tracking. This design rewards narrow dependency boundaries but makes query keys, stable identities and source-derived diagnostics part of correctness. [Driver source](https://github.com/anthropics/rattle/blob/3237c1496bb7566637d2bacf51c67d8c984d4e56/rattle/compiler/driver/src/lib.rt)

**Proof-producing analysis and checked evidence.** Borrow reasoning can generate an efficient derivation that records the work done on the implementation side. The formal checker consumes that derivation, tests its rules and reads functional obligations from it. The checker lowers the derivation to MIR and compares it with the function's own code. This pattern separates proof/search heuristics from the artifact on which the theorem relies. [Checker source map](https://github.com/anthropics/rattle/blob/3237c1496bb7566637d2bacf51c67d8c984d4e56/rattle/logic/checker/README.md)

**Representation changes with explicit consumers.** The proof flow reasons about typed MIR, while the execution path splits into different backend lowering strategies. In the proved pipeline, backend stages carry evidence about the MIR they read, and the final comparison checks that the emitted executable is the code of the expected MIR. In the unproved object workflow, export reachability lets an edit that changes no exposed generic or inline body avoid rebuilding downstream users. [Backend build design](https://github.com/anthropics/rattle/blob/3237c1496bb7566637d2bacf51c67d8c984d4e56/rattle/compiler/backend/build/README.md)

**Behavior is modeled at an interface.** MIR semantics represents calls and observable operations with trees. Specifications can constrain ownership, panic conditions or syscall events. The Linux process theorem accounts for runtime syscalls separately. This is a good boundary for an assurance review because a syscall trace and a statement about external files are different properties. [Program logic](https://github.com/anthropics/rattle/blob/3237c1496bb7566637d2bacf51c67d8c984d4e56/rattle/logic/README.md)

## Workload reading paths

| Workload | Start with upstream | Transferable technique |
| --- | --- | --- |
| Tiny code generator | `rattle/examples/exprc` | Specify behavior with a reference interpreter and write down the modeled execution observation, including I/O assumptions. |
| Performance-sensitive decoder | `rattle/examples/zlib` | Review the shared specification and separate proof of conformance from performance measurement on specific data and hardware. |
| Numeric, vectorized code | `rattle/examples/ray_tracer` and `rattle/logic/floats` | Track what changes between ideal arithmetic, finite-precision representation and the implementation's parallel execution. |
| Agent tool admission | Course capstone | Keep the pure policy small, spell out bounded arithmetic, and state what the storage layer needs to guarantee. |
