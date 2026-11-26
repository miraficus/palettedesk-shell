#!/usr/bin/env bash
set -euo pipefail

if fc-list --format '%{family[0]}\n' | grep -Fx 'JetBrainsMono Nerd Font' >/dev/null; then
    exit 0
fi

font_dir="${XDG_DATA_HOME:-$HOME/.local/share}/fonts/JetBrainsMonoNerd"
download_dir="$(mktemp -d)"
trap 'rm -rf "$download_dir"' EXIT
archive="$download_dir/JetBrainsMono.tar.xz"
curl --fail --location --silent --show-error --retry 2 -o "$archive" \
    https://github.com/ryanoasis/nerd-fonts/releases/download/v3.4.0/JetBrainsMono.tar.xz
printf '%s  %s\n' ef552a3e638f25125c6ad4c51176a6adcdce295ab1d2ffacf0db060caf8c1582 "$archive" | sha256sum --check --status
tar -xJf "$archive" -C "$download_dir" --wildcards 'JetBrainsMonoNerdFont-*.ttf'
install -d "$font_dir"
install -m 0644 "$download_dir"/*.ttf "$font_dir/"
fc-cache -f "$font_dir"
