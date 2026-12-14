#!/usr/bin/env bash
# Writes the "Trash" launcher pinned to the noctalia dock, with the empty or
# full icon. Run by trash-launcher.service: the file is generated, so it is not
# stowed.
set -euo pipefail

data="${XDG_DATA_HOME:-$HOME/.local/share}"
target="$data/applications/trash.desktop"

icon=user-trash
[ -n "$(ls -A "$data/Trash/files" 2>/dev/null)" ] && icon=user-trash-full

mkdir -p "$data/applications"
new="[Desktop Entry]
Type=Application
Name=Trash
Name[it]=Cestino
Icon=$icon
Exec=nautilus trash:///"

[ -f "$target" ] && [ "$(<"$target")" = "$new" ] && exit 0
printf '%s\n' "$new" >"$target"
