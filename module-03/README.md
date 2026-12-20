# 03 · Parse Rattle source

## Learning objective

Execute Rattle's formal reference grammar against good and bad source, and explain which questions belong to the parser.

## Syntax as a function

`Grammar.file` accepts a UTF-8 byte list and produces an optional AST for the top-level items. The formal grammar is executable in AnTT. `Grammar.body` handles a function body separately. A successful result establishes that the grammar recognized the file structure. Name resolution, type checking, borrow reasoning and the contract's actual meaning follow in later stages.

The lab takes the actual bytes of two files and passes them to `Grammar.file`. One contains a well-formed function signature. The other omits the closing parenthesis in that signature. The generated `Inputs.antt` spells both files as lists of decimal octets, preserving whitespace and line breaks.

```rattle
#[total]
pub fn ceiling(value: u8, maximum: u8) -> u8 {
    if value <= maximum { value } else { maximum }
}
```

This principle also applies to configuration validators and agent tool payloads. Passing a structural schema gives the next layer a typed shape to inspect. Domain rules such as a quota or resource assignment require a separate check.

## Lab

```bash
bash scripts/run-lab.sh 03
```

Compare the two normalized booleans. Read `rattle/compiler/syntax/specs/Grammar.antt` and the production compiler's `compiler/syntax/src` alongside the transcript. The lab runs the formal grammar shared with the AnTT reference front-end workflow.

## Checkpoint

Find which entry point reads top-level items and which reads a body. A successful file parse does not establish a well-typed body, a borrow-safe program or a true postcondition. Explain which of those needs the most semantic information.

## Common pitfalls

- If a negative fixture changes only a detail inside a braced body, file-level parsing can still recognize the item shape. Keep the malformed signature for a reliable file-level negative case.
- The module uses `--whole` to keep normalization output complete. A source import problem appears before either boolean.

## Recorded terminal output

From the isolated Debian 13 x86-64 verification run. [Raw transcript](../verification/module-03.txt)

```text
$ antt nf --whole --no-cache src/Parse.antt good_parses
src/Parse.antt: note: this answer rests on 3 native extension(s) enabled (--allow-native-ext, or the project file) (`antt report` has more, under `trust`)
true

$ antt nf --whole --no-cache src/Parse.antt bad_parses
src/Parse.antt: note: this answer rests on 3 native extension(s) enabled (--allow-native-ext, or the project file) (`antt report` has more, under `trust`)
false
```
