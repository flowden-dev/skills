"""Runs a script in a real terminal (tmux), presses keys and takes pictures.

    from terminal import Terminal, picture
    t = Terminal("./setup.sh", 120, 30)
    t.wait("Which domain")
    t.shot("Question")
    t.keys("Enter", *"my-site.org", "Down", "Escape", "C-c")
    t.wait("Close", 60)
    t.shot("Result")
    picture(t, "result.png")

wait() raises an error with the visible text when the text does not appear in time.
"""

import html
import re
import shutil
import subprocess
import tempfile
import time
from pathlib import Path

PALETTE = "#0c0c0c #c50f1f #13a10e #c19c00 #0037da #881798 #3a96dd #cccccc #767676 #e74856 #16c60c #f9f1a5 #3b78ff #b4009e #61d6d6 #f2f2f2".split()


def tmux(*arguments):
    return subprocess.run(["tmux", "-L", "script-builder", *arguments], capture_output=True, text=True).stdout


class Terminal:
    def __init__(self, command, width=120, height=30, env="COLORTERM=truecolor LC_ALL=C.UTF-8"):
        self.width, self.height, self.shots = width, height, []
        tmux("kill-server")
        time.sleep(0.3)
        tmux("-f", "/dev/null", "new-session", "-d", "-x", str(width), "-y", str(height), f"env {env} {command}; echo EXIT=$?; sleep 600")
        tmux("set", "-g", "status", "off")
        tmux("set", "-as", "terminal-features", ",*:RGB")

    def text(self):
        return tmux("capture-pane", "-p")

    def wait(self, text, seconds=30):
        end = time.time() + seconds
        while time.time() < end:
            if text in self.text():
                return
            time.sleep(0.1)
        raise TimeoutError(f"{text!r} did not appear:\n{self.text()}")

    def keys(self, *keys):
        for key in keys:
            tmux("send-keys", "Space" if key == " " else key)
            time.sleep(0.15)

    def resize(self, width, height):
        tmux("resize-window", "-x", str(width), "-y", str(height))

    def shot(self, name):
        time.sleep(0.2)
        self.shots.append((name, tmux("capture-pane", "-e", "-p")))

    def close(self):
        tmux("kill-server")


def color(number):
    if number < 16:
        return PALETTE[number]
    if number > 231:
        return f"rgb({8 + 10 * (number - 232)},{8 + 10 * (number - 232)},{8 + 10 * (number - 232)})"
    number -= 16
    return "rgb({},{},{})".format(*(55 + 40 * x if x else 0 for x in (number // 36, number // 6 % 6, number % 6)))


def to_html(text):
    front = back = None
    bold = inverse = False
    out = []
    for part in re.split(r"(\x1b\[[0-9;]*m)", text):
        match = re.fullmatch(r"\x1b\[([0-9;]*)m", part)
        if not match:
            one, two = front or "#f2f2f2", back
            if inverse:
                one, two = back or "#0c0c0d", one
            style = f"color:{one};" + (f"background:{two};" if two else "") + ("font-weight:700" if bold else "")
            cells = "".join(html.escape(c) if ord(c) < 128 or "─" <= c <= "▟" else f"<i>{html.escape(c)}</i>" for c in part)
            out.append(f'<span style="{style}">{cells}</span>')
            continue
        codes = [int(x or 0) for x in match[1].split(";")]
        while codes:
            code = codes.pop(0)
            if code == 0:
                front = back = None
                bold = inverse = False
            elif code == 1:
                bold = True
            elif code in (7, 27):
                inverse = code == 7
            elif code in (38, 48):
                kind = codes.pop(0)
                value = "rgb({},{},{})".format(*[codes.pop(0) for _ in range(3)]) if kind == 2 else color(codes.pop(0))
                front, back = (value, back) if code == 38 else (front, value)
            elif 30 <= code <= 37 or 90 <= code <= 97:
                front = PALETTE[code - 30 if code < 40 else code - 82]
            elif 40 <= code <= 47:
                back = PALETTE[code - 40]
            elif code == 39:
                front = None
            elif code == 49:
                back = None
    return "".join(out)


def picture(terminal, target, columns=2):
    """Writes all pictures as one PNG, or as HTML when no Chrome or Chromium is there."""
    width, height = terminal.width, terminal.height
    page = (
        "<!doctype html><meta charset=utf-8><style>body{margin:14px;background:#26262a;display:grid;gap:14px;"
        f"grid-template-columns:repeat({columns},max-content)}}figure{{margin:0}}figcaption{{font:14px sans-serif;color:#ddd;padding-bottom:6px}}"
        "pre{margin:0;padding:10px;background:#0c0c0d;font:14px/17px 'Cascadia Mono','DejaVu Sans Mono',monospace;font-variant-ligatures:none;"
        f"width:{width}ch;height:{height * 17}px;overflow:hidden}}i{{font-style:normal;display:inline-block;width:1ch}}</style>"
    )
    page += "".join(f"<figure><figcaption>{html.escape(name)}</figcaption><pre>{to_html(text)}</pre></figure>" for name, text in terminal.shots)
    target = Path(target).resolve()
    source = target.with_suffix(".html")
    source.write_text(page, encoding="utf-8")
    names = ("google-chrome", "chromium", "chromium-browser", "chrome")
    browser = next((path for path in map(shutil.which, names) if path), None)
    if not browser:
        print(f"No Chrome found, open {source}")
        return
    rows = -(-len(terminal.shots) // columns)
    size = f"{columns * (int(width * 8.5) + 40) + 20},{rows * (height * 17 + 62) + 20}"
    with tempfile.TemporaryDirectory() as profile:
        subprocess.run([browser, "--headless", "--no-sandbox", "--hide-scrollbars", f"--user-data-dir={profile}", f"--window-size={size}", f"--screenshot={target}", source.as_uri()], capture_output=True, timeout=60)
    source.unlink()
    print(target)
