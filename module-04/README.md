# 04 · From contracts to MIR

## Learning objective

Follow the upstream `max` from an executable branch to a mathematical spec and a generated proof obligation.

## The four representations

| Representation | What it expresses |
| --- | --- |
| Rattle `max(x, y)` | Which input its u8 branch returns |
| AnTT `larger x y` | The mathematical function on two naturals |
| `needs.max-needs` | Generated obligations, including one for the returned value |
| MIR and derivation certificate | Lowered values and control flow, plus evidence for typing and ownership steps |

`ensures` names the expected result on return. The upstream proof splits on the recorded branch choice. On the true path, its evidence gives `x < y`. On the other path, the proof knows that this comparison failed. Branch selection, values and borrow state enter at different layers. The checked derivation connects the path evidence to the MIR that the backend consumes.

The lab imports a byte-for-byte copy of the upstream mathematical spec into the temporary AnTT project. You will prove a new property of that imported specification and observe where the original source-to-MIR proof lives. This split is useful in industrial verification, where a strong implementation proof can still encode the wrong product requirement. Review and interrogate the spec itself.

## Lab

```bash
bash scripts/run-lab.sh 04
```

Read the printed original contract and proof. The second half checks the course lemma that both inputs are bounded above by the result of `larger`, and one concrete boundary example. Read `rattle/logic/checker/README.md` next to the original proof.

## Checkpoint

What property did the new AnTT check establish? It established a fact about `larger` under its imported definitions. The upstream Rattle build, with its generated `needs`, is what can prove that the corresponding compiled function implements that spec.

## Common pitfalls

- Preserve the module name that the generated project expects. `MaxSpec.antt` is populated by the lab helper from the pinned checkout.
- `this_target` in a generated proof is a compiler-provided target context. The standalone mathematical lemma has no dependency on that generated context.

## Recorded terminal output

From the isolated Debian 13 x86-64 verification run. [Raw transcript](../verification/module-04.txt)

```text
Upstream contract and body
pub fn max(x: u8, y: u8) -> u8
    ensures { result ≡ specs.larger x y }
{
    if x < y { y } else { x }
}

Upstream generated-record proof
pub max {𝓁} : needs.max-needs {𝓁}
max = record { returns = λ known. elim known.if-x-y.branch [ inl way ↦ grind_qf | inr way ↦ grind_qf ] }

Executable operator definitions in MIR
rattle/logic/semantics/language/src/Syntax.antt:74:pub data Operand : Type 0 where

$ antt check --no-cache src/Lib.antt
src/Lib.antt: 2 declaration(s) admitted, 0 rejected, 0 with holes; native code enabled (nat: "native-extensions" in the project file): it answered in the checks of 20 of the kernel item(s) this session admitted
exit=0
```
