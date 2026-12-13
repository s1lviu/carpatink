#!/bin/sh
# Install CarpatInk into an existing KOReader tree on a mounted Kindle.
set -eu

usage() {
    echo "Usage: $0 /path/to/Kindle [--shortcut]" >&2
    exit 2
}

[ "$#" -ge 1 ] && [ "$#" -le 2 ] || usage
kindle_root=$1
if [ "$#" -eq 2 ] && [ "$2" != "--shortcut" ]; then usage; fi

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
repo_root=$(CDPATH= cd -- "$script_dir/.." && pwd)
plugin_source="$repo_root/koreader/plugins/brasov.koplugin"
plugin_target="$kindle_root/koreader/plugins/brasov.koplugin"

if [ ! -d "$kindle_root/documents" ] || [ ! -f "$kindle_root/koreader/reader.lua" ] || [ ! -d "$kindle_root/koreader/plugins" ]; then
    echo "The destination must be a mounted Kindle with KOReader already installed." >&2
    echo "Expected documents/, koreader/reader.lua and koreader/plugins/." >&2
    exit 1
fi
if [ ! -f "$plugin_source/main.lua" ] || [ ! -f "$plugin_source/sheet.gray" ]; then
    echo "CarpatInk plugin files are missing beside this installer." >&2
    exit 1
fi

mkdir -p "$plugin_target"
cp -R "$plugin_source/." "$plugin_target/"
if [ "${2:-}" = "--shortcut" ]; then
    cp "$repo_root/documents/Meteo-Brasov.sh" "$kindle_root/documents/Meteo-Brasov.sh"
fi
sync
echo "CarpatInk installed at $plugin_target"
echo "Eject the Kindle, start KOReader, then Tools → Meteo Brașov → Deschide panorama."
