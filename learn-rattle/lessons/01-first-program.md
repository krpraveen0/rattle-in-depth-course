# 1. Read and change your first Rattle program

**You build a credit cap.** Allow 20 minutes.

Imagine a tool request can use at most 10 credits. Someone requests 3, someone requests 10, and someone requests 255. Write down what the cap should return for each before opening the source.

## Work through the function

Open [cap.rt](../src/cap.rt).

```rattle
pub fn cap(value: u8, limit: u8) -> u8 {
    if value > limit { limit } else { value }
}
```

Read the header first. `fn` defines a function, `pub` makes it available to other modules, and `-> u8` says the returned value must fit in an unsigned byte. A `u8` can represent 0 through 255.

Now read the body. An `if` can produce a value. The true branch produces `limit` and the false branch produces `value`. Both are bytes. The `if` is the last expression inside the function, so its value becomes the return value. Adding a semicolon after the `if` discards that value.

| Call | Is the condition true? | Result |
| --- | --- | --- |
| `cap(3, 10)` | No | 3 |
| `cap(10, 10)` | No | 10 |
| `cap(255, 10)` | Yes | 10 |

At equality both sides would give you the same number. That observation helps later when you test decisions where two branches also appear to give the same balance.

## Mini-project · Check a zero limit

Create your own starter from the repository root. The command prints the file to edit and the exact practice command for that copy.

```bash
python3 learn-rattle/start-project.py 01
```

Restore the branch in the starter's `src/cap.rt` so it returns the smaller input. Run the checks once before the change and once after. Then add the two zero-limit checks to the same copy.

1. In your starter's `src/main.rt`, find the initial `if` that returns status 1 on a failure.
2. Predict `cap(7, 0)` and `cap(0, 0)`.
3. Add both cases to the guard using `||`, which means *or*. The guard returns 1 if any answer is wrong.
4. Run the practice command printed for your starter.


**Hint.** `cap::cap(7, 0) != 0` is true when the result differs from the expected value. The first `cap` is the module name.

**Worked answer.** Use the `if` expression from the walkthrough to finish `cap`. Both results for a zero limit should be 0. Add `|| cap::cap(7, 0) != 0 || cap::cap(0, 0) != 0`. To see a failure once, deliberately expect 1 in the first case. Run, observe status 1, then restore the expected zero.

## Check your understanding

**Why can 255 be an input even though adding 1 to it is a problem?** The input fits in a byte. The mathematical sum 256 lies beyond that range. When you add debit arithmetic in Lesson 2, look for the condition that makes it safe.

[Next lesson · Return a decision with the balance](02-decisions.md)
