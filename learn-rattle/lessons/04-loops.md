# 4. Process a batch of requests

**You build a batch meter.** Allow 30 minutes.

Start at 9 credits and process four requests that each cost 4. Predict the balance, approvals, refusals, and pending requests after each iteration.

| Processed | Available | Approved | Declined | Pending |
| --- | --- | --- | --- | --- |
| 0 | 9 | 0 | 0 | 4 |
| 1 | 5 | 1 | 0 | 3 |
| 2 | 1 | 2 | 0 | 2 |
| 3 | 1 | 2 | 1 | 1 |
| 4 | 1 | 2 | 2 | 0 |

## Read the loop as a state transition

Find this loop in [batch.rt](../src/batch.rt). It applies one request to the wallet, updates exactly one outcome counter, then decrements the number pending.

```rattle
while pending > 0 {
    if charge(&mut wallet, cost) {
        approved = approved + 1;
    } else {
        declined = declined + 1;
    }
    pending = pending - 1;
}
```

**Progress.** The guard establishes that `pending` is positive. It decreases even when a charge is declined.

**Accounting.** At each loop boundary, `approved + declined + pending = requests` over the mathematical natural numbers. Each iteration moves one pending request to one result counter. At the start of an iteration, each result counter is at most 254, since at least one request is pending and the total fits in a byte. That gives you a reason the next increment fits.

## Mini-project · Hit the byte boundaries

Create your own starter from the repository root. The command prints the file to edit and the exact practice command for that copy.

```bash
python3 learn-rattle/start-project.py 04
```

Reconstruct the missing loop in the starter's `src/batch.rt`. After it passes, add the exact-depletion case in that copy's `src/main.rt`.

Look for the three boundary cases in the starter's `src/main.rt`. Predict their reports before reading the assertions.

| Initial | Cost | Requests | What it exercises |
| --- | --- | --- | --- |
| 9 | 4 | 0 | A loop that runs zero times |
| 0 | 0 | 255 | All requests are approved at the maximum count |
| 0 | 1 | 255 | All requests are refused at the maximum count |

Add a fourth case with initial 255, cost 85, and four requests. Make an incorrect result return status 4. Run the practice command printed for your starter.

**Worked answer.** Three requests use the whole budget, and the fourth is declined. The report contains three approvals, one refusal, and zero remaining credits.

## Check your understanding

**Where would the loop get stuck if you decremented `pending` only on approval?** Once the wallet could no longer cover a positive cost, every iteration would refuse the request and leave the same number of requests pending.

[Next lesson · Check a mathematical claim](05-contracts.md)
