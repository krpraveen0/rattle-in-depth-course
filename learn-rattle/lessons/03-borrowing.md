# 3. Update a wallet through a borrow

**You build a mutable credit wallet.** Allow 30 minutes.

The first request spends 4 of 9 credits. When the second request arrives, it should see 5 credits. The wallet stores that state and applies the pure decision from Lesson 2.

## Follow the owner and the borrow

A struct groups named fields. `Wallet { available: 9 }` creates a wallet with an initial balance. Taking a `Wallet` parameter by value would transfer ownership to the callee. Passing `&mut Wallet` gives the callee exclusive access during the borrow. A shared `&Wallet` gives a caller read access for something like displaying a balance.

Find [wallet.rt](../src/wallet.rt) and follow its import of the decision function.

```rattle
pub fn charge(wallet: &mut Wallet, cost: u8) -> bool {
    match decide(wallet.available, cost) {
        Decision::Approved(remaining) => {
            wallet.available = remaining;
            true
        }
        Decision::Declined(_) => false,
    }
}
```

Trace `charge(&mut purse, 4)` from an initial balance of 9.

1. Copy the current byte value into `decide`.
2. Match the approved variant and bind its payload to `remaining`.
3. Write that payload through the mutable reference and return `true`.
4. Back in the caller, read the updated wallet after the borrow ends.

The decline arm has no assignment. The wildcard inside `Declined(_)` means this caller does not use the balance carried by that variant.

## Mini-project · Apply two requests in sequence

Create your own starter from the repository root. The command prints the file to edit and the exact practice command for that copy.

```bash
python3 learn-rattle/start-project.py 03
```

Complete `charge` in the starter's `src/wallet.rt`. Verify the baseline, then add the two-call case in that copy's `src/main.rt`.

Start a fresh wallet of 9 in your starter's `src/main.rt`. Submit charges of 4 and then 6. Check both the boolean result and the stored balance after each call. Follow the harness convention of status 3 for a wallet failure.

**Hint.** Begin with `let mut purse = wallet::Wallet { available: 9 };`. Reuse that binding and pass `&mut purse` each time.

**Worked answer.** Expect `(true, 5)` followed by `(false, 5)`. A caller that silently reset to the original balance would approve the second charge. Run the practice command printed for your starter. Then try removing `mut` from the binding, observe the quick compiler's diagnostic, and restore it.

## Check your understanding

**Who owns the wallet after the call?** The original caller. The function borrowed access and copied out a byte for its pure decision.

[Next lesson · Process a batch of requests](04-loops.md)
