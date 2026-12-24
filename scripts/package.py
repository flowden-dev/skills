#!/usr/bin/env python3
"""Pack every skill into dist/<name>.zip for upload to the Claude app or a GitHub release."""
import re
import sys
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def check(folder):
    text = (folder / "SKILL.md").read_text(encoding="utf-8")
    head = re.match(r"---\n(.*?)\n---\n", text, re.S)
    if not head:
        sys.exit(f"{folder.name}: SKILL.md has no frontmatter")
    fields = dict(re.findall(r"(?m)^([a-z-]+): *(.*)$", head[1]))
    if fields.get("name") != folder.name:
        sys.exit(f"{folder.name}: the name in SKILL.md must match the folder")
    if not 0 < len(fields.get("description", "")) <= 1024:
        sys.exit(f"{folder.name}: the description must have 1 to 1024 characters")
    for link in re.findall(r"\]\((?!https?:|#)([^)]+)\)", text):
        if not (folder / link).is_file():
            sys.exit(f"{folder.name}: broken link in SKILL.md: {link}")


def main():
    out = ROOT / "dist"
    out.mkdir(exist_ok=True)
    for folder in sorted(p.parent for p in (ROOT / "skills").glob("*/SKILL.md")):
        check(folder)
        target = out / f"{folder.name}.zip"
        with zipfile.ZipFile(target, "w", zipfile.ZIP_DEFLATED) as archive:
            for path in sorted(folder.rglob("*")):
                if path.is_file() and "__pycache__" not in path.parts:
                    archive.write(path, path.relative_to(folder.parent).as_posix())
        print(f"Wrote {target.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
