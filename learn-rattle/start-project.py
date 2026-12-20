"""Create an editable, isolated copy with one project left for the learner."""
import argparse
from pathlib import Path
import shutil
from tempfile import mkdtemp

LESSONS = Path(__file__).resolve().parent
WORK = LESSONS.parent / ".lab-work"

STEPS = {
    "01": (
        "cap.rt",
        "    if value > limit { limit } else { value }",
        "    // TODO: return the smaller of value and limit.\n    let _ = limit;\n    value",
    ),
    "02": (
        "decision.rt",
        """    if cost <= available {
        Decision::Approved(available - cost)
    } else {
        Decision::Declined(available)
    }""",
        """    // TODO: decide if the cost fits and return the correct variant.
    let _ = cost;
    Decision::Declined(available)""",
    ),
    "03": (
        "wallet.rt",
        """    match decide(wallet.available, cost) {
        Decision::Approved(remaining) => {
            wallet.available = remaining;
            true
        }
        Decision::Declined(_) => false,
    }""",
        """    // TODO: call decide and update the wallet only on approval.
    let _ = (wallet, cost);
    false""",
    ),
    "04": (
        "batch.rt",
        """    while pending > 0 {
        if charge(&mut wallet, cost) {
            approved = approved + 1;
        } else {
            declined = declined + 1;
        }
        pending = pending - 1;
    }""",
        """    // TODO: process exactly one pending request per iteration.
    let _ = (cost, pending);""",
    ),
}
CAPSTONE = """
pub fn run_capped(initial: u8, cost: u8, requests: u8, limit: u8) -> Report {
    // TODO: use the cap before forwarding the request count.
    let _ = limit;
    run_batch(initial, cost, requests)
}
"""
CAPSTONE_CHECKS = """
    let capped = batch::run_capped(9, 4, 4, 3);
    if capped.approved != 2 || capped.declined != 1 || capped.remaining != 1 {
        return 4;
    }
    let zero = batch::run_capped(9, 4, 4, 0);
    if zero.approved != 0 || zero.declined != 0 || zero.remaining != 9 {
        return 4;
    }
    let free = batch::run_capped(0, 0, 255, 2);
    if free.approved != 2 || free.declined != 0 || free.remaining != 0 {
        return 4;
    }
"""


def replace_once(file: Path, target: str, replacement: str) -> None:
    source = file.read_text(encoding="utf-8")
    if source.count(target) != 1:
        raise ValueError(f"Expected one editable region in {file}")
    file.write_text(source.replace(target, replacement, 1), encoding="utf-8")


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("lesson", choices=("01", "02", "03", "04", "05", "06"))
    lesson = parser.parse_args().lesson
    WORK.mkdir(exist_ok=True)
    project = Path(mkdtemp(prefix=f"project-{lesson}.", dir=WORK))
    shutil.copytree(LESSONS / "src", project / "src")
    shutil.copytree(LESSONS / "proof", project / "proof")

    if lesson in STEPS:
        file, target, replacement = STEPS[lesson]
        edited = project / "src" / file
        replace_once(edited, target, replacement)
    elif lesson == "05":
        edited = project / "proof" / "Lib.antt"
        replace_once(edited, "exact_debit available cost enough = grind enough",
                     "exact_debit available cost enough = ?show_exact_debit")
    else:
        edited = project / "src" / "batch.rt"
        with edited.open("a", encoding="utf-8") as file:
            file.write(CAPSTONE)
        replace_once(project / "src" / "main.rt", "\n    0\n}\n",
                     CAPSTONE_CHECKS + "    0\n}\n")

    relative = project.relative_to(LESSONS.parent)
    print(f"Edit {edited.relative_to(LESSONS.parent)}")
    print(f"Run bash learn-rattle/run-practice.sh {relative}")


if __name__ == "__main__":
    main()
