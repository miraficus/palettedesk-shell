#!/usr/bin/env python3
"""Choose qt6ct's dark palette and restore the previous Qt palette when disabled."""

import argparse
import fcntl
import json
import os
from pathlib import Path
import re
import tempfile


PALETTE_KEYS = ("color_scheme_path", "custom_palette")
ENTRY = re.compile(r"^\s*(color_scheme_path|custom_palette)\s*=(.*)$")


def atomic_write(path, content):
    with tempfile.NamedTemporaryFile(
        mode="w", encoding="utf-8", dir=path.parent, delete=False,
    ) as file:
        temporary = Path(file.name)
        file.write(content)
    try:
        temporary.replace(path)
    finally:
        temporary.unlink(missing_ok=True)


def palette_section(content):
    lines = content.splitlines(keepends=True)
    start = next((i + 1 for i, line in enumerate(lines) if line.strip() == "[Appearance]"), None)
    if start is None:
        if lines and not lines[-1].endswith("\n"):
            lines[-1] += "\n"
        lines.append("[Appearance]\n")
        start = len(lines)
    end = next((i for i in range(start, len(lines)) if lines[i].lstrip().startswith("[")), len(lines))
    entries = {}
    for i in range(start, end):
        if match := ENTRY.match(lines[i]):
            key, value = match.groups()
            entries[key] = (i, value)
    return lines, end, entries


def write_palette(config, lines, end, entries, values):
    for key, value in values.items():
        if key in entries:
            lines[entries[key][0]] = "" if value is None else f"{key}={value}\n"
        elif value is not None:
            if end > 0 and not lines[end - 1].endswith("\n"):
                lines[end - 1] += "\n"
            lines.insert(end, f"{key}={value}\n")
            end += 1
    atomic_write(config, "".join(lines))


def set_dark(enabled):
    home = Path.home()
    config = (Path(os.environ.get("XDG_CONFIG_HOME") or home / ".config") / "qt6ct/qt6ct.conf").resolve()
    state = Path(os.environ.get("XDG_STATE_HOME") or home / ".local/state") / "rice/qt6ct-palette.json"
    if not enabled and not state.is_file():
        return
    state.parent.mkdir(parents=True, exist_ok=True)
    with state.with_suffix(".lock").open("a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        saved = json.loads(state.read_text(encoding="utf-8")) if state.is_file() else None
        if not enabled and not saved:
            return
        lines, end, entries = palette_section(config.read_text(encoding="utf-8"))
        current = {key: entries.get(key, (None, None))[1] for key in PALETTE_KEYS}
        if enabled:
            data_dirs = (os.environ.get("XDG_DATA_DIRS") or "/usr/local/share:/usr/share").split(":")
            palettes = (Path(d) / "qt6ct/colors/darker.conf" for d in data_dirs if d)
            dark = next((path for path in palettes if path.is_file()), None)
            if dark is None:
                raise FileNotFoundError("qt6ct's darker.conf palette was not found")
            forced = {"color_scheme_path": str(dark), "custom_palette": "true"}
            if saved and current == saved["forced"]:
                if current != forced:
                    atomic_write(state, json.dumps({"previous": saved["previous"], "forced": forced}))
                    write_palette(config, lines, end, entries, forced)
                return
            atomic_write(state, json.dumps({"previous": current, "forced": forced}))
            if current != forced:
                write_palette(config, lines, end, entries, forced)
        else:
            # Leave later changes made directly in qt6ct alone.
            if current == saved["forced"]:
                write_palette(config, lines, end, entries, saved["previous"])
            state.unlink()


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("mode", choices=("on", "off"))
    args = parser.parse_args()
    try:
        set_dark(args.mode == "on")
    except (OSError, ValueError) as error:
        parser.exit(1, f"qt-dark-mode: {error}\n")
