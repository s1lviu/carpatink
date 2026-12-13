# Working on CarpatInk

CarpatInk is a KOReader plugin that turns a 600 × 800 Kindle panel into one 800 × 600 Brașov weather screen. The Kindle requests Open-Meteo data directly over HTTPS. Keep installation independent of a computer, local server, account, API key, or separate sensor.

For a device installation, follow [INSTALL-AGENT.md](INSTALL-AGENT.md) first. To adapt the location, artwork or displayed information, follow [CUSTOMIZE.md](CUSTOMIZE.md). This file is the contributor guide.

## Repository map

- `koreader/plugins/brasov.koplugin/` is the complete installable plugin. `main.lua` owns KOReader integration, Wi-Fi, cache, gestures and power timers; `weather.lua` validates and interprets Open-Meteo data; `layout.lua` draws the one-screen layout; `atlas.lua` and `sheet.gray` contain sprite coordinates and pixels.
- `documents/Meteo-Brasov.sh` is an optional shortcut for Kindle jailbreaks with scriptlet support. KOReader's Tools menu is the primary way to open the plugin.
- `assets/art/` contains the generated Brașov artwork used by `tools/build_scenes.py`. The user's original reference photo is deliberately absent.
- `assets/screenshots/real-kindle.png` is a real Kindle framebuffer capture. The snow image is a local render and must remain labelled as a preview.
- `tests/integration.lua` uses KOReader runtime source under `tests/support/` and a fixed Open-Meteo fixture.

## Invariants

1. Keep the 800 × 600 landscape scene fully visible without scrolling. The image may rotate 180° for the physical Kindle orientation.
2. Keep the request on the Kindle and the last valid forecast cached locally. Never require a Mac, server or background host process.
3. Keep clock refresh separate from forecast refresh. The clock moves every minute while awake and every 15 minutes on the sleep screen, repainting before the RTC callback returns. Weather requests adapt to conditions and battery level; on battery, sleep-state network wakes stay at least one hour apart and return the device to sleep after fetching.
4. Preserve honest labels: forecast data is not a local sensor reading, and the precipitation strip is not an official ANM alert.
5. Do not silently change the tested device claim: Basic 2019 / KT4 / J9G29R, firmware 5.18.1, KOReader KindleHF v2026.07.1. Test other devices before claiming compatibility.
6. Never add keys, passwords, serial numbers, cached forecasts, crash logs, personal books or the user's reference photograph to the repository.
7. Never edit or redistribute Kindle firmware, jailbreak payloads, or KOReader binaries as part of this source repository.

## Workflow

- Run `luajit tests/integration.lua` from the repository root after changing Lua code, timing, layout, or the atlas. The test checks WMO variants, bounds, clock pixels, suspend/resume and network failure recovery.
- If changing art, edit the generated art under `assets/art/`, then run `python3 tools/build_scenes.py`. FFmpeg must be on `PATH`. Commit the updated `sheet.gray` alongside art changes; installation itself has no build step.
- Check the README screenshots and captions after visual changes. Do not present previews as device captures.
- For an install check without a real Kindle, create a temporary directory with `documents/`, `koreader/reader.lua`, and `koreader/plugins/`, then run `scripts/install.sh` against it.
- Do not overwrite another KOReader plugin, global KOReader settings, or files outside `brasov.koplugin/` when installing or updating.
- Update both `README.md` and `README.ro.md` when changing setup or controls.

## Licensing

Original CarpatInk code and generated artwork are MIT licensed. Open-Meteo, Roboto, Lucide/Feather and KOReader have separate terms described in the README and notice files. KOReader source vendored solely for tests under `tests/support/` remains AGPL-3.0; do not move it into the installable plugin.
