#!/usr/bin/env python3
"""Validate code-patcher report data and render it into __README.html.

Usage:
    python3 render_report.py report.json OUT/__README.html [--bundle STAGING_DIR] [--template PATH]

report.json   Report data (schema in SKILL.md). Keep it outside the ZIP.
OUT           Where to write the rendered report, normally the ZIP staging root.
--bundle DIR  Cross-check the data against the staged ZIP contents: patch files,
              changed-files entries and the scripts to run.

Exit status: 0 when the report is valid (warnings may still be printed), 1 on errors.
Standard library only; Python 3.8 or newer.
"""
import argparse
import json
import os
import re
import sys

PLACEHOLDER = "__REPORT_DATA__"
TEMPLATE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "__README.html")
STATES = {"done", "incomplete", "blocked"}
LEVELS = {"required", "recommended", "info"}
PROBLEM_STATES = {"open", "limitation", "fixed"}
CHECK_RESULTS = {"passed", "failed", "skipped"}
CHANGES = {"added", "modified", "deleted", "renamed", "mode"}
MODES = {"100644", "100755"}
DATABASE_FOLDER = "database-upgrades"
VAGUE_FOLDERS = {"scripts", "script", "misc", "other", "extra", "extras", "files", "tools"}
FOLDER_RE = re.compile(r"^[a-z0-9]+(-[a-z0-9]+)*$")
SHELL_SUFFIXES = (".bat", ".cmd", ".ps1", ".sh")
TOP_KEYS = {"schema", "id", "title", "generated", "theme", "accent", "repositories", "status",
            "attention", "summary", "problems", "checks", "files", "commits"}
ITEM_KEYS = {
    "repositories": {"name", "baseline", "patch"},
    "attention": {"level", "text", "detail", "command"},
    "summary": {"label", "text"},
    "problems": {"state", "text", "resolution"},
    "checks": {"name", "result", "note"},
    "files": {"path", "change", "from", "added", "removed", "binary", "mode", "repo"},
    "commits": {"patch", "message", "repo"},
}
PLACEHOLDER_RE = re.compile(r"\{\{[^}]*\}\}|<[A-Z][A-Z_]{2,}>")
SUSPECT_RE = re.compile(r"\bTODO\b|\bTBD\b|lorem ipsum", re.IGNORECASE)
DASH_RE = re.compile(r"\s[—–]\s|—|\s--\s")


class Report:
    def __init__(self):
        self.errors, self.warnings = [], []

    def err(self, where, msg):
        self.errors.append(f"{where}: {msg}")

    def warn(self, where, msg):
        self.warnings.append(f"{where}: {msg}")


def is_text(v):
    return isinstance(v, str) and v.strip() != ""


def check_prose(r, where, value):
    """Light style checks on human-facing text. Inline `code` is ignored."""
    if not isinstance(value, str):
        return
    prose = re.sub(r"`[^`]*`", "", value)
    if PLACEHOLDER_RE.search(prose):
        r.err(where, f"looks like an unfilled placeholder: {value[:60]!r}")
    elif SUSPECT_RE.search(prose):
        r.warn(where, f"may be unfinished: {value[:60]!r}")
    if DASH_RE.search(prose):
        r.warn(where, "contains a dash used as a connector; use a period, comma or colon")
    if "**" in prose or prose.lstrip().startswith("#"):
        r.warn(where, "contains Markdown; the report renders plain text and `inline code` only")


LIST_LINE_RE = re.compile(r"^(\s|[-*+]\s|\d+[.)]\s)")
TRAILER_RE = re.compile(r"^[A-Za-z][\w-]*: \S")


def body_is_wrapped(lines):
    """True when a prose paragraph in a commit body continues on the next line."""
    para = []
    for line in lines + [""]:
        if line.strip():
            para.append(line)
            continue
        if len(para) > 1 and not all(TRAILER_RE.match(x) for x in para):
            if any(not LIST_LINE_RE.match(x) for x in para[1:]):
                return True
        para = []
    return False


def validate(d, r):
    if not isinstance(d, dict):
        r.err("root", "must be a JSON object")
        return
    for k in d:
        if k not in TOP_KEYS:
            r.warn("root", f"unknown key {k!r} is ignored by the template")
    if d.get("schema", 1) != 1:
        r.err("schema", "only schema 1 is supported")
    if not is_text(d.get("title")):
        r.err("title", "required, non-empty string")
    elif len(d["title"]) > 70:
        r.warn("title", "longer than 70 characters; the header shows one line")
    for k in ("generated", "id"):
        if k in d and not isinstance(d[k], str):
            r.err(k, "must be a string")
    if "generated" in d and isinstance(d["generated"], str) and not re.match(r"^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}", d["generated"]):
        r.warn("generated", "use an ISO 8601 timestamp such as 2026-12-13T09:30:00+01:00")
    if d.get("theme", "dark") not in ("dark", "light"):
        r.err("theme", "must be 'dark' or 'light'")
    if "accent" in d and not (isinstance(d["accent"], str) and re.match(r"^#[0-9a-fA-F]{3,8}$", d["accent"])):
        r.err("accent", "must be a hex color such as #8b9cff")

    st = d.get("status")
    if not isinstance(st, dict):
        r.err("status", "required object with 'state' and optional 'note'")
    else:
        if st.get("state") not in STATES:
            r.err("status.state", f"must be one of {sorted(STATES)}")
        if st.get("state") in ("incomplete", "blocked") and not is_text(st.get("note")):
            r.err("status.note", "required when the task is not done: say what remains or what blocks it")
        if "note" in st and not isinstance(st["note"], str):
            r.err("status.note", "must be a string")
        check_prose(r, "status.note", st.get("note"))

    lists = {}
    for name in ITEM_KEYS:
        v = d.get(name, [])
        if not isinstance(v, list):
            r.err(name, "must be an array")
            v = []
        lists[name] = v
        for i, item in enumerate(v):
            where = f"{name}[{i}]"
            if not isinstance(item, dict):
                r.err(where, "must be an object")
                continue
            for k in item:
                if k not in ITEM_KEYS[name]:
                    r.warn(where, f"unknown key {k!r} is ignored by the template")

    for i, a in enumerate(lists["attention"]):
        w = f"attention[{i}]"
        if not isinstance(a, dict):
            continue
        if a.get("level") not in LEVELS:
            r.err(w, f"level must be one of {sorted(LEVELS)}")
        if not is_text(a.get("text")):
            r.err(w, "text is required")
        for k in ("text", "detail"):
            check_prose(r, f"{w}.{k}", a.get(k))
        if "command" in a and not is_text(a["command"]):
            r.err(w, "command must be a non-empty string when present")
    texts = [a.get("text") for a in lists["attention"] if isinstance(a, dict)]
    if len(texts) != len(set(texts)):
        r.err("attention", "duplicate item text; merge them")

    if not lists["summary"]:
        r.err("summary", "give at least one item")
    elif len(lists["summary"]) > 6:
        r.warn("summary", "more than 6 items; merge related changes")
    for i, s in enumerate(lists["summary"]):
        if isinstance(s, dict):
            if not is_text(s.get("text")):
                r.err(f"summary[{i}]", "text is required")
            check_prose(r, f"summary[{i}].text", s.get("text"))

    for i, p in enumerate(lists["problems"]):
        if isinstance(p, dict):
            w = f"problems[{i}]"
            if p.get("state") not in PROBLEM_STATES:
                r.err(w, f"state must be one of {sorted(PROBLEM_STATES)}")
            if not is_text(p.get("text")):
                r.err(w, "text is required")
            for k in ("text", "resolution"):
                check_prose(r, f"{w}.{k}", p.get(k))

    for i, c in enumerate(lists["checks"]):
        if isinstance(c, dict):
            w = f"checks[{i}]"
            if c.get("result") not in CHECK_RESULTS:
                r.err(w, f"result must be one of {sorted(CHECK_RESULTS)}")
            if not is_text(c.get("name")):
                r.err(w, "name is required")
            if c.get("result") in ("failed", "skipped") and not is_text(c.get("note")):
                r.err(w, "note is required for failed or skipped checks: say why")
    if not lists["checks"]:
        r.warn("checks", "no checks recorded; add a 'limitation' problem explaining why nothing was verified")

    repo_names = [x.get("name") for x in lists["repositories"] if isinstance(x, dict)]
    for i, x in enumerate(lists["repositories"]):
        if isinstance(x, dict) and not is_text(x.get("name")):
            r.err(f"repositories[{i}]", "name is required")
    multi = len(repo_names) > 1

    seen_paths = set()
    for i, f in enumerate(lists["files"]):
        if not isinstance(f, dict):
            continue
        w = f"files[{i}]"
        path = f.get("path")
        if not is_text(path):
            r.err(w, "path is required")
            continue
        if path.startswith(("/", "\\")) or re.match(r"^[A-Za-z]:", path) or ".." in re.split(r"[\\/]", path) or "\\" in path:
            r.err(w, f"path must be repository-relative with forward slashes: {path!r}")
        if f.get("change") not in CHANGES:
            r.err(w, f"change must be one of {sorted(CHANGES)}")
        if f.get("change") == "renamed" and not is_text(f.get("from")):
            r.err(w, "renamed files need 'from'")
        if f.get("change") == "mode" and f.get("mode") not in MODES:
            r.err(w, "mode changes need 'mode' set to 100644 or 100755")
        if "mode" in f and f["mode"] not in MODES:
            r.err(w, "mode must be '100644' or '100755'")
        for k in ("added", "removed"):
            if k in f and not (isinstance(f[k], int) and not isinstance(f[k], bool) and f[k] >= 0):
                r.err(w, f"{k} must be a non-negative integer")
        if multi and f.get("repo") not in repo_names:
            r.err(w, "with several repositories, 'repo' must name one of them")
        ident = (f.get("repo"), path)
        if ident in seen_paths:
            r.err(w, f"duplicate path {path!r}")
        seen_paths.add(ident)

    if not lists["commits"]:
        r.err("commits", "give one commit message per patch")
    patches = []
    for i, c in enumerate(lists["commits"]):
        if not isinstance(c, dict):
            continue
        w = f"commits[{i}]"
        if not is_text(c.get("patch")):
            r.err(w, "patch filename is required")
        else:
            patches.append(c["patch"])
            if "/" in c["patch"] or "\\" in c["patch"] or not c["patch"].endswith(".patch"):
                r.err(w, "patch must be a bare filename ending in .patch")
        msg = c.get("message")
        if not is_text(msg):
            r.err(w, "message is required")
            continue
        lines = msg.replace("\r\n", "\n").split("\n")
        subject = lines[0]
        if subject != subject.strip() or not subject:
            r.err(w, "subject line must not be empty or padded with spaces")
        if len(subject) > 72:
            r.warn(w, f"subject is {len(subject)} characters; keep it at 72 or fewer")
        if len(lines) > 1 and lines[1].strip():
            r.err(w, "leave a blank line between subject and body")
        if re.search(r"\n[ \t]*\n\s*$", msg):
            r.warn(w, "trailing blank lines will be trimmed")
        if "```" in msg or re.match(r"^\s*(subject|commit|message)\s*:", subject, re.IGNORECASE):
            r.err(w, "message must be the bare commit text, without fences or labels")
        if subject.startswith(("\"", "'")) and subject.endswith(("\"", "'")):
            r.err(w, "do not wrap the subject in quotes")
        body = "\n".join(lines[2:])
        check_prose(r, f"{w}.message body", body)
        if body_is_wrapped(lines[2:]):
            r.err(w, "body paragraphs are hard-wrapped; put each paragraph on one line (lists and trailers may keep one item per line)")
    if len(patches) != len(set(patches)):
        r.err("commits", "each patch appears more than once")
    repo_patches = [x.get("patch") for x in lists["repositories"] if isinstance(x, dict) and x.get("patch")]
    for p in repo_patches:
        if p not in patches:
            r.err("repositories", f"patch {p!r} has no commit message")
    return lists, patches, multi


def check_bundle(r, root, lists, patches, multi):
    if not os.path.isdir(root):
        r.err("--bundle", f"not a directory: {root}")
        return
    on_disk = sorted(n for n in os.listdir(root) if n.endswith(".patch") and os.path.isfile(os.path.join(root, n)))
    for p in patches:
        if p not in on_disk:
            r.err("bundle", f"commit refers to {p!r}, which is not at the ZIP root")
    for p in on_disk:
        if p not in patches:
            r.err("bundle", f"{p!r} is in the ZIP but has no commit message")

    cf_root = os.path.join(root, "changed-files")
    actual = set()
    if os.path.isdir(cf_root):
        for dirpath, _, names in os.walk(cf_root):
            for n in names:
                actual.add(os.path.relpath(os.path.join(dirpath, n), cf_root).replace(os.sep, "/"))
    expected = set()
    for f in lists["files"]:
        if not isinstance(f, dict) or not is_text(f.get("path")):
            continue
        if f.get("change") == "deleted":
            continue
        rel = (f.get("repo") + "/" if multi and f.get("repo") else "") + f["path"]
        expected.add(rel)
    for p in sorted(expected - actual):
        r.err("bundle", f"changed-files/{p} is listed in the report but missing from the ZIP")
    for p in sorted(actual - expected):
        r.err("bundle", f"changed-files/{p} is in the ZIP but missing from the report's file list")

    todos = [a for a in lists["attention"] if isinstance(a, dict)]
    folders = sorted(n for n in os.listdir(root) if n != "changed-files" and os.path.isdir(os.path.join(root, n)))
    for folder in folders:
        database = folder == DATABASE_FOLDER
        if not database and (not FOLDER_RE.match(folder) or folder in VAGUE_FOLDERS):
            r.err("bundle", f"folder {folder!r} must say what its scripts are for, such as settings-migration")
        levels = {"required"} if database else {"required", "recommended"}
        todo_text = [" ".join(str(a.get(k, "")) for k in ("text", "detail", "command"))
                     for a in todos if a.get("level") in levels]
        for dirpath, _, names in os.walk(os.path.join(root, folder)):
            for n in names:
                rel = os.path.relpath(os.path.join(dirpath, n), root).replace(os.sep, "/")
                if database and n.lower().endswith(SHELL_SUFFIXES):
                    r.err("bundle", f"{rel} is not a database script; put it in a folder named after its purpose")
                if not any(rel in t or n in t for t in todo_text):
                    r.err("bundle", f"{rel} needs a {' or '.join(sorted(levels, reverse=True))} to-do item that names it and says when to run it")
    allowed = {"__README.html", "changed-files"} | set(folders) | set(on_disk)
    for n in os.listdir(root):
        if n not in allowed:
            r.warn("bundle", f"unexpected entry at ZIP root: {n!r}")


def embed(data):
    text = json.dumps(data, ensure_ascii=False, indent=1)
    for a, b in (("&", "\\u0026"), ("<", "\\u003c"), (">", "\\u003e"), ("\u2028", "\\u2028"), ("\u2029", "\\u2029")):
        text = text.replace(a, b)
    return text


def render(data, bundle=None, template=TEMPLATE):
    """Return the finished HTML and the collected errors and warnings. HTML is None on errors."""
    r = Report()
    result = validate(data, r)
    if result and bundle:
        check_bundle(r, str(bundle), *result)
    with open(template, "r", encoding="utf-8") as fh:
        text = fh.read()
    if text.count(PLACEHOLDER) != 1:
        r.err("template", f"expected exactly one {PLACEHOLDER} token")
    return (None if r.errors else text.replace(PLACEHOLDER, embed(data))), r


def use_utf8_output():
    """Windows consoles and pipes often use a code page that cannot print every file name."""
    for stream in (sys.stdout, sys.stderr):
        stream.reconfigure(encoding="utf-8", errors="backslashreplace")


def main():
    use_utf8_output()
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("data")
    ap.add_argument("out")
    ap.add_argument("--bundle")
    ap.add_argument("--template", default=TEMPLATE)
    a = ap.parse_args()

    try:
        with open(a.data, "r", encoding="utf-8-sig") as fh:
            data = json.load(fh)
    except (OSError, ValueError) as e:
        print(f"ERROR data: {e}", file=sys.stderr)
        return 1
    html, r = render(data, a.bundle, a.template)
    for w in r.warnings:
        print(f"WARN  {w}", file=sys.stderr)
    for e in r.errors:
        print(f"ERROR {e}", file=sys.stderr)
    if html is None:
        print(f"{len(r.errors)} error(s); report not written.", file=sys.stderr)
        return 1

    os.makedirs(os.path.dirname(os.path.abspath(a.out)), exist_ok=True)
    with open(a.out, "w", encoding="utf-8", newline="\n") as fh:
        fh.write(html)
    print(f"Wrote {a.out} ({len(r.warnings)} warning(s)).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
