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

## Native reference build

The upstream stage-0 reference front end and small bootstrap backend can compile both course fixtures into a Linux x86-64 ELF without building the full self-hosted toolchain. This companion uses AVX2 and may take tens of minutes. Start from a workspace where the main setup has completed.

```bash
bash scripts/stage0-demo.sh
```

The generated executable returns zero when the two budget cases and the ceiling case match their expected results. The reference front end skips contract verification. It reports unused core constructs it cannot translate and proceeds when the executable does not need them. The `DYN` header identifies the position-independent ELF format used by this build. [Complete raw transcript](../verification/stage0.txt) · [Verified ELF artifact](../verification/stage0-demo.elf)

```text
Compiling trusted course sources with the upstream AnTT reference front end.
The reference front end does not check the source program contracts.
syntax: 61 batches
names: core
names: app
MIR: 543 batches
skipped 12607 core::num::elementary::lanes::of_wide: mismatched types
skipped 12783 core::num::elementary::narrow::_::exp_m1: a macro declares a variable outside a block
skipped 12784 core::num::elementary::narrow::_::sinh: a macro declares a variable outside a block
skipped 12785 core::num::elementary::narrow::_::cosh: a macro declares a variable outside a block
skipped 12786 core::num::elementary::narrow::_::tanh: a macro declares a variable outside a block
skipped 12787 core::num::elementary::narrow::_::ln: a macro declares a variable outside a block
skipped 12788 core::num::elementary::narrow::_::log2: a macro declares a variable outside a block
skipped 12789 core::num::elementary::narrow::_::log10: a macro declares a variable outside a block
skipped 12790 core::num::elementary::narrow::_::ln_1p: a macro declares a variable outside a block
skipped 12791 core::num::elementary::narrow::_::asinh: a macro declares a variable outside a block
skipped 12792 core::num::elementary::narrow::_::acosh: a macro declares a variable outside a block
skipped 12793 core::num::elementary::narrow::_::atanh: a macro declares a variable outside a block
skipped 12794 core::num::elementary::narrow::_::sin: a macro declares a variable outside a block
skipped 12795 core::num::elementary::narrow::_::cos: a macro declares a variable outside a block
skipped 12796 core::num::elementary::narrow::_::tan: a macro declares a variable outside a block
skipped 12797 core::num::elementary::narrow::_::asin: a macro declares a variable outside a block
skipped 12798 core::num::elementary::narrow::_::acos: a macro declares a variable outside a block
skipped 12799 core::num::elementary::narrow::_::atan: a macro declares a variable outside a block
skipped 12800 core::num::elementary::narrow::_::cbrt: a macro declares a variable outside a block
skipped 12810 core::num::elementary::narrow::_::atan2: a macro declares a variable outside a block
skipped 12811 core::num::elementary::narrow::_::hypot: a macro declares a variable outside a block
skipped 12812 core::num::elementary::narrow::any_power: a macro declares a variable outside a block
skipped 12814 core::num::elementary::narrow::_::powf: a macro declares a variable outside a block
skipped 12816 core::num::elementary::narrow::_::atan2_nearest: a macro declares a variable outside a block
skipped 12817 core::num::elementary::narrow::_::hypot_nearest: a macro declares a variable outside a block
skipped 12838 core::num::elementary::nearest::_::exp_nearest: a macro declares a variable outside a block
skipped 12839 core::num::elementary::nearest::_::ln_nearest: a macro declares a variable outside a block
skipped 12840 core::num::elementary::nearest::_::exp_m1_nearest: a macro declares a variable outside a block
skipped 12841 core::num::elementary::nearest::_::ln_1p_nearest: a macro declares a variable outside a block
skipped 12842 core::num::elementary::nearest::_::tanh_nearest: a macro declares a variable outside a block
skipped 12843 core::num::elementary::nearest::_::atanh_nearest: a macro declares a variable outside a block
skipped 12844 core::num::elementary::nearest::_::asin_nearest: a macro declares a variable outside a block
skipped 12845 core::num::elementary::nearest::_::acos_nearest: a macro declares a variable outside a block
skipped 12846 core::num::elementary::nearest::_::atan_nearest: a macro declares a variable outside a block
skipped 12912 core::num::nonzero::casts::_: its header is refused
skipped 12913 core::num::nonzero::casts::_::Error: its header is refused
skipped 12914 core::num::nonzero::casts::_::try_from: its header is refused
skipped 1446 core::any::outline::_: a bound stays undecided
skipped 1447 core::any::outline::table: a bound is ambiguous
skipped 1628 core::array::tuples::_: its header is refused
skipped 1629 core::array::tuples::_::from: its header is refused
skipped 1630 core::array::tuples::_: its header is refused
skipped 1631 core::array::tuples::_::from: its header is refused
skipped 1632 core::array::tuples::_: its header is refused
skipped 1633 core::array::tuples::_::from: its header is refused
skipped 1634 core::array::tuples::_: its header is refused
skipped 1635 core::array::tuples::_::from: its header is refused
skipped 1636 core::array::tuples::_: its header is refused
skipped 1637 core::array::tuples::_::from: its header is refused
skipped 1638 core::array::tuples::_: its header is refused
skipped 1639 core::array::tuples::_::from: its header is refused
skipped 1640 core::array::tuples::_: its header is refused
skipped 1641 core::array::tuples::_::from: its header is refused
skipped 1642 core::array::tuples::_: its header is refused
skipped 1643 core::array::tuples::_::from: its header is refused
skipped 1644 core::array::tuples::_: its header is refused
skipped 1645 core::array::tuples::_::from: its header is refused
skipped 1646 core::array::tuples::_: its header is refused
skipped 1647 core::array::tuples::_::from: its header is refused
skipped 1648 core::array::tuples::_: its header is refused
skipped 1649 core::array::tuples::_::from: its header is refused
skipped 1650 core::array::tuples::_: its header is refused
skipped 1651 core::array::tuples::_::from: its header is refused
skipped 1652 core::array::tuples::_: its header is refused
skipped 1653 core::array::tuples::_::from: its header is refused
skipped 1654 core::array::tuples::_: its header is refused
skipped 1655 core::array::tuples::_::from: its header is refused
skipped 1656 core::array::tuples::_: its header is refused
skipped 1657 core::array::tuples::_::from: its header is refused
skipped 1658 core::array::tuples::_: its header is refused
skipped 1659 core::array::tuples::_::from: its header is refused
skipped 1660 core::array::tuples::_: its header is refused
skipped 1661 core::array::tuples::_::from: its header is refused
skipped 1662 core::array::tuples::_: its header is refused
skipped 1663 core::array::tuples::_::from: its header is refused
skipped 1664 core::array::tuples::_: its header is refused
skipped 1665 core::array::tuples::_::from: its header is refused
skipped 1666 core::array::tuples::_: its header is refused
skipped 1667 core::array::tuples::_::from: its header is refused
skipped 1668 core::array::tuples::_: its header is refused
skipped 1669 core::array::tuples::_::from: its header is refused
skipped 1670 core::array::tuples::_: its header is refused
skipped 1671 core::array::tuples::_::from: its header is refused
skipped 1672 core::array::tuples::_: its header is refused
skipped 1673 core::array::tuples::_::from: its header is refused
skipped 1674 core::array::tuples::_: its header is refused
skipped 1675 core::array::tuples::_::from: its header is refused
skipped 17060 core::lang::rust::impls::_::eq: a bound doesn't hold
skipped 17063 core::lang::rust::impls::_::partial_cmp: a bound doesn't hold
skipped 17065 core::lang::rust::impls::_::cmp: a bound doesn't hold
skipped 17067 core::lang::rust::impls::_::hash: a bound doesn't hold
skipped 2896 core::future::references::_::poll: no such method
skipped 3815 core::iter::traits::_::next: elaboration wrote a body that isn't well formed
skipped 3816 core::iter::traits::_::size_hint: mismatched types
skipped 3817 core::iter::traits::_::nth: elaboration wrote a body that isn't well formed
skipped 3822 core::iter::traits::_::next_back: elaboration wrote a body that isn't well formed
skipped 3823 core::iter::traits::_::nth_back: elaboration wrote a body that isn't well formed
skipped 3827 core::iter::traits::_::len: mismatched types
skipped 8607 core::option::deref::_::to_target: nothing to dereference
skipped 8610 core::option::deref::_::to_target: nothing to dereference
skipped 8622 core::option::deref::_::to_target: nothing to dereference
survey: 490 items
survey: 1 items
survey: 2 items
0 functions aren't compiled, and overflow if they are called; /workspace/scratch/411bb5f0377e/rattle-in-depth-course/.lab-work/stage0.wW7L0o/work/stubs lists them
code: 13 pieces
ELF Header:
  Magic:   7f 45 4c 46 02 01 01 00 00 00 00 00 00 00 00 00 
  Class:                             ELF64
  Data:                              2's complement, little endian
  Version:                           1 (current)
  OS/ABI:                            UNIX - System V
  ABI Version:                       0
  Type:                              DYN (Shared object file)
  Machine:                           Advanced Micro Devices X86-64
  Version:                           0x1
  Entry point address:               0x16000
  Start of program headers:          64 (bytes into file)
  Start of section headers:          1024 (bytes into file)
  Flags:                             0x0
  Size of this header:               64 (bytes)
  Size of program headers:           56 (bytes)
  Number of program headers:         7
  Size of section headers:           64 (bytes)
  Number of section headers:         4
  Section header string table index: 3
exit=0
70b5da992f684ef59cd9f36082f9c0832da784e4009b3a2da0ceba7f5443aee4  /workspace/scratch/411bb5f0377e/rattle-in-depth-course/.lab-work/stage0.wW7L0o/course-demo
```
