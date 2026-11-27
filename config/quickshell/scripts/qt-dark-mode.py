#!/usr/bin/env python3
"""Apply and restore dark palettes for qt6ct and KDE apps."""

import argparse
import fcntl
import json
import os
from pathlib import Path
import re
from shutil import which
import tempfile


PALETTE_KEYS = ("color_scheme_path", "custom_palette", "icon_theme")
ENTRY = re.compile(r"^\s*([^=]+?)\s*=(.*)$")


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


def palette_section(content, section, keys):
    lines = content.splitlines(keepends=True)
    heading = f"[{section}]"
    start = next((i + 1 for i, line in enumerate(lines) if line.strip() == heading), None)
    if start is None:
        if lines and not lines[-1].endswith("\n"):
            lines[-1] += "\n"
        lines.append(heading + "\n")
        start = len(lines)
    end = next((i for i in range(start, len(lines)) if lines[i].lstrip().startswith("[")), len(lines))
    entries = {}
    for i in range(start, end):
        if match := ENTRY.match(lines[i]):
            key, value = match.groups()
            if key in keys:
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


def plan_change(config, section, keys, saved, forced):
    try:
        content = config.read_text(encoding="utf-8")
    except FileNotFoundError:
        content = ""
    lines, end, entries = palette_section(content, section, keys)
    current = {key: entries.get(key, (None, None))[1] for key in keys}
    previous = current.copy()
    # Compare each setting with the last value we applied. Older state files
    # have no icon theme, and a user can change one setting independently.
    if saved:
        for key, value in saved["forced"].items():
            if key in current and current[key] == value:
                previous[key] = saved["previous"][key]
    if forced is not None:
        next_state = {"previous": {key: previous[key] for key in forced}, "forced": forced}
        values = previous | forced
    else:
        next_state = None
        values = previous
    change = (config, lines, end, entries, values) if values != current else None
    return next_state, change


def apply_kde_palette(config, breeze, icons):
    if breeze is None and icons is None:
        config.unlink(missing_ok=True)
        return

    # KConfig reads this file through Hyprland's XDG_CONFIG_DIRS. Lock only the
    # colour groups so existing user colours cannot override the session palette.
    lines = []
    if icons:
        lines.extend(["[Icons]\n", f"Theme[$i]={icons}\n"])
    if breeze:
        lines.extend(["\n[UiSettings]\n", "ColorScheme=BreezeDark\n"])
        copy_group = False
        for line in breeze.read_text(encoding="utf-8").splitlines():
            if line.startswith("["):
                copy_group = line.startswith(("[Colors:", "[ColorEffects:"))
                if copy_group:
                    lines.append(f"\n{line}[$i]\n")
            elif copy_group and line and not line.startswith("#"):
                lines.append(line + "\n")
    config.parent.mkdir(parents=True, exist_ok=True)
    atomic_write(config, "".join(lines))


def set_dark(enabled):
    home = Path.home()
    config_dir = Path(os.environ.get("XDG_CONFIG_HOME") or home / ".config")
    qt_config = (config_dir / "qt6ct/qt6ct.conf").resolve()
    dolphin_config = (config_dir / "dolphinrc").resolve()
    state = Path(os.environ.get("XDG_STATE_HOME") or home / ".local/state") / "rice/qt6ct-palette.json"
    kde_config = state.parent / "kde-theme/kdeglobals"
    if not enabled and not state.is_file() and not kde_config.is_file():
        return
    state.parent.mkdir(parents=True, exist_ok=True)
    with state.with_suffix(".lock").open("a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        saved = json.loads(state.read_text(encoding="utf-8")) if state.is_file() else None
        qt_forced = None
        dolphin_forced = None
        breeze = None
        icons = None
        if enabled:
            data_dirs = (os.environ.get("XDG_DATA_DIRS") or "/usr/local/share:/usr/share").split(":")
            share = [Path(d) for d in data_dirs if d]
            palettes = (directory / "qt6ct/colors/darker.conf" for directory in share)
            dark = next((path for path in palettes if path.is_file()), None)
            if dark is None:
                raise FileNotFoundError("qt6ct's darker.conf palette was not found")
            qt_forced = {"color_scheme_path": str(dark), "custom_palette": "true"}
            user_data = Path(os.environ.get("XDG_DATA_HOME") or home / ".local/share")
            icon_dirs = [home / ".icons", *(directory / "icons" for directory in [user_data, *share])]
            icons = next((theme for theme in ("Papirus-Dark", "breeze-dark", "Qogir-Dark") if any(
                (directory / theme / "index.theme").is_file() for directory in icon_dirs
            )), None)
            if icons:
                qt_forced["icon_theme"] = icons
            schemes = (
                directory / "color-schemes/BreezeDark.colors"
                for directory in [user_data, *share]
            )
            breeze = next((path for path in schemes if path.is_file()), None)
            if breeze is not None and which("dolphin"):
                dolphin_forced = {"ColorScheme": "BreezeDark"}

        qt_state, qt_change = plan_change(qt_config, "Appearance", PALETTE_KEYS, saved, qt_forced)
        dolphin_saved = saved.get("dolphin") if saved else None
        dolphin_state, dolphin_change = dolphin_saved, None
        if dolphin_forced is not None or (not enabled and dolphin_saved):
            dolphin_state, dolphin_change = plan_change(
                dolphin_config, "UiSettings", ("ColorScheme",), dolphin_saved, dolphin_forced,
            )
        if enabled:
            if dolphin_state:
                qt_state["dolphin"] = dolphin_state
            if qt_state != saved:
                atomic_write(state, json.dumps(qt_state))
        for change in (qt_change, dolphin_change):
            if change is not None:
                change[0].parent.mkdir(parents=True, exist_ok=True)
                write_palette(*change)
        apply_kde_palette(kde_config, breeze, icons)
        if not enabled:
            state.unlink(missing_ok=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("mode", choices=("on", "off"))
    args = parser.parse_args()
    try:
        set_dark(args.mode == "on")
    except (OSError, ValueError) as error:
        parser.exit(1, f"qt-dark-mode: {error}\n")
