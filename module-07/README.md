# 07 · Capstone · Bounded tool budgets

## Learning objective

Specify a deterministic update for an agent's remaining tool budget, then collect separate evidence for the spec, source syntax and an executable reference implementation.

## Policy

Inputs are two unsigned bytes. When the tool call costs at most the available budget, deduct the cost. When it costs more, preserve the prior budget. The return value is the updated budget. A real tool broker needs a separate accept/refuse signal and an atomic storage update around this pure rule before it can safely authorize concurrent calls.

```rattle
#[total]
pub fn remaining(available: u8, cost: u8) -> u8
    ensures { result ≡ specs.left available cost }
{
    if cost <= available { available - cost } else { available }
}
```

The AnTT model proves the balance never increases and preserves the u8 range when the prior balance fits. The checked project imports the same spec used by the Rattle crate. Two closed computation examples cover charge and refusal. They complement a direct run of the reference grammar against `rattle-crate/src/lib.rt`. The Python reference checks all 65,536 input pairs, with a separate assertion for accepted and refused cases.

## Lab

```bash
bash scripts/run-lab.sh 07
```

Work through zero, exact budget and one-over cases. Then read the finite-domain result and check why the number of admissible pairs is the sum from 1 through 256.

## Checkpoint

Write the next two properties you would ask the project to prove. For the remaining-balance function, a useful next property is that the accepted case subtracts precisely the authorized cost. For the caller, require that the same tool-call ID cannot be charged twice, including across retries. Making that a storage invariant extends beyond this single-process function.

## Common pitfalls

- The AnTT theorem is about the mathematical definition. The parser checks the submitted Rattle syntax. The executable test is of the Python implementation. A compiled Rattle verdict connecting all three is outside this lab's evidence.
- Do not treat an unchanged balance as a refusal signal. A valid zero-cost request also preserves the amount.

## Recorded terminal output

From the isolated Debian 13 x86-64 verification run. [Raw transcript](../verification/module-07.txt)

```text
$ antt check --no-cache src/Lib.antt
src/Lib.antt: 5 declaration(s) admitted, 0 rejected, 0 with holes; native code enabled (nat, char, string: "native-extensions" in the project file): it answered in the checks of 1052 of the kernel item(s) this session admitted
exit=0

$ antt nf --whole --no-cache src/Lib.antt parses_policy
src/Lib.antt: note: this answer rests on 3 native extension(s) enabled (--allow-native-ext, or the project file) (`antt report` has more, under `trust`)
true

$ time python3 module-07/budget.py
available=  0 cost=  0 remaining=  0
available=  9 cost=  4 remaining=  5
available=  9 cost=  9 remaining=  0
available=  9 cost= 10 remaining=  9
available=255 cost=255 remaining=  0
checked=65536 accepted=32896 refused=32640

real	0m0.029s
user	0m0.018s
sys	0m0.007s
```
