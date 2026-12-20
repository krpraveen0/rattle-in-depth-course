"""Generate AnTT projects whose imports point at the pinned upstream source."""
import argparse
import json
import os
from pathlib import Path
import shutil

UPSTREAM = Path(os.environ["RATTLE_UPSTREAM"])
COURSE = UPSTREAM.parent.parent
RATTLE = UPSTREAM / "rattle"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("module", choices=("02", "03", "04", "05", "07"))
    args = parser.parse_args()
    module = args.module
    original = COURSE / f"module-{module}"
    project = COURSE / ".lab-work" / f"module-{module}"
    src = project / "src"
    src.mkdir(parents=True, exist_ok=True)

    library = UPSTREAM / "antt" / "lib"
    config = {
        "name": "Lesson",
        "mounts": {"std": str(library), "native": str(library / "native")},
        "native-extensions": ["nat"],
    }

    if module in {"03", "07"}:
        reference = RATTLE / "reference"
        upstream_config = json.loads((reference / "antt-project.json").read_text())
        config["mounts"].update(
            {name: str((reference / path).resolve()) for name, path in upstream_config["mounts"].items()}
        )
        config["native-extensions"] = upstream_config["native-extensions"]
        inputs = {"good": "valid.rt", "bad": "malformed.rt"} if module == "03" else {"policy": "rattle-crate/src/lib.rt"}
        declarations = []
        for name, file in inputs.items():
            data = ", ".join(str(octet) for octet in (original / file).read_bytes())
            declarations.append(f"abbrev pub {name} : Text\n{name} = [ {data} ]\n")
        (src / "Inputs.antt").write_text(
            "from Rattle.base.specs.Text use Text\nfrom std.List use [], ◌∷◌\n\n" + "\n".join(declarations),
            encoding="utf-8",
        )
    if module == "07":
        shutil.copyfile(original / "rattle-crate/specs/Lib.antt", src / "BudgetSpec.antt")

    if module == "04":
        for name, path in {
            "RattleLanguage": RATTLE / "logic/semantics/language",
            "RattleIeee": RATTLE / "logic/semantics/ieee",
            "RattleIntegers": RATTLE / "logic/semantics/integers",
        }.items():
            config["mounts"][name] = str(path)
        shutil.copyfile(RATTLE / "tests/programs/separate/a/specs/Lib.antt", src / "MaxSpec.antt")

    if module == "05":
        x86 = UPSTREAM / "x86-model" / "x86" / "antt"
        upstream_library = UPSTREAM / "x86-model" / "antt.lib"
        if not upstream_library.exists():
            upstream_library.symlink_to(library, target_is_directory=True)
        config["mounts"]["X86"] = str(x86)

    for lesson in original.glob("*.antt"):
        shutil.copyfile(lesson, src / lesson.name)
    (project / "antt-project.json").write_text(json.dumps(config, indent=2) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
