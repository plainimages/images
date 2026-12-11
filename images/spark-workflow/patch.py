"""Inject overrides.txt into a pyproject.toml as [tool.uv] override-dependencies.

Usage: uv run --no-project --with tomlkit patch.py <pyproject.toml> <overrides.txt>

Entries upstream already defines are kept unless overrides.txt names the same package,
in which case ours wins.
"""

import re
import sys

import tomlkit


def name(req: str) -> str:
    return re.split(r"[\s<>=!~;\[@]", req.strip(), maxsplit=1)[0].lower().replace("_", "-")


def main(pyproject: str, overrides: str) -> None:
    with open(overrides) as f:
        ours = [line.split("#", 1)[0].strip() for line in f]
    ours = [r for r in ours if r]

    with open(pyproject) as f:
        doc = tomlkit.parse(f.read())

    uv = doc.setdefault("tool", tomlkit.table()).setdefault("uv", tomlkit.table())
    ours_names = {name(r) for r in ours}
    theirs = [r for r in uv.get("override-dependencies", []) if name(r) not in ours_names]
    merged = tomlkit.array()
    merged.extend(theirs + ours)
    uv["override-dependencies"] = merged.multiline(True)

    with open(pyproject, "w") as f:
        f.write(tomlkit.dumps(doc))


if __name__ == "__main__":
    main(*sys.argv[1:])
