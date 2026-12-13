#!/bin/sh
set -eu

repo_root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
fake_root=$(mktemp -d "${TMPDIR:-/tmp}/carpatink install.XXXXXX")
trap 'rm -rf "$fake_root"' EXIT HUP INT TERM
mkdir -p "$fake_root/documents" "$fake_root/koreader/plugins/brasov.koplugin" "$fake_root/koreader/plugins/another.koplugin"
: > "$fake_root/koreader/reader.lua"
printf 'saved forecast\n' > "$fake_root/koreader/plugins/brasov.koplugin/ultima-prognoza.json"
printf 'other plugin\n' > "$fake_root/koreader/plugins/another.koplugin/main.lua"

"$repo_root/scripts/install.sh" "$fake_root" --shortcut
cmp "$repo_root/koreader/plugins/brasov.koplugin/main.lua" "$fake_root/koreader/plugins/brasov.koplugin/main.lua"
cmp "$repo_root/koreader/plugins/brasov.koplugin/sheet.gray" "$fake_root/koreader/plugins/brasov.koplugin/sheet.gray"
cmp "$repo_root/documents/Meteo-Brasov.sh" "$fake_root/documents/Meteo-Brasov.sh"
test "$(cat "$fake_root/koreader/plugins/brasov.koplugin/ultima-prognoza.json")" = 'saved forecast'
test "$(cat "$fake_root/koreader/plugins/another.koplugin/main.lua")" = 'other plugin'

mkdir -p "$fake_root/empty"
if "$repo_root/scripts/install.sh" "$fake_root/empty" >/dev/null 2>&1; then
    echo 'Installer accepted a destination without KOReader' >&2
    exit 1
fi
echo 'OK: installer copies plugin and optional shortcut, preserves device files, rejects unprepared volumes'
