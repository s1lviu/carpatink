# Adapt CarpatInk to another place

CarpatInk is a Brașov edition, not a city selector. An agent can make a personal edition by changing the source and artwork in a copy of this repository. The public README has a [copy-and-paste request](README.md#make-it-yours) for the Kindle owner.

## First, check the Kindle

Record the exact model, firmware, screen resolution and whether KOReader already opens. The current drawing and runtime check require a 600 × 800 panel used in landscape. A different resolution needs a layout and atlas redesign, not merely a resized picture. Use [INSTALL-AGENT.md](INSTALL-AGENT.md) for the device-specific installation path. Do not claim a new model is supported until tested on that model.

## What to change

| Need | Where | Important detail |
| --- | --- | --- |
| Place and forecast | `koreader/plugins/brasov.koplugin/weather.lua` | Update latitude, longitude and IANA timezone in `W.url`, plus the timezone check in `W.model`. Preserve the direct HTTPS request from the Kindle. |
| Local clock and dates | `weather.lua` | `W.localTime` currently implements Romanian EET/EEST rules. Replace it for the target zone, including daylight-saving transitions; a URL change alone leaves the clock wrong. Translate day, month, condition and alert text if requested. |
| Units and information | `weather.lua`, `layout.lua` | Current values use °C, km/h and mmHg. Update conversion, labels and available screen space together. Preserve clear attribution to Open-Meteo. |
| Other useful information | `weather.lua`, `layout.lua`, `main.lua` as needed | Identify its source, permission or API needs, refresh cost and privacy impact. Explain any limitation to the owner before introducing a new service. Keep the no-server design unless the owner explicitly asks to change it. |
| Place name and interface | `layout.lua`, `_meta.lua`, `main.lua`, optional `documents/Meteo-Brasov.sh` | The default and live views both say Brașov. Some error messages and menu labels do too. Only rename the plugin directory if all launch paths and tests are updated. |
| Illustration | `assets/art/`, `tools/build_scenes.py`, `sheet.gray` | Supply your own or properly licensed landmark art. The script makes ten 550 × 219 day/night weather scenes from a master and cloudy study. Run `python3 tools/build_scenes.py` with FFmpeg on `PATH`, then include the regenerated atlas. |
| New letters or language | `atlas.lua`, `sheet.gray`, `layout.lua` | Text is drawn from pre-rendered glyphs. `build_scenes.py` changes scenery only; it does **not** make new font glyphs. Add glyphs to the atlas when needed. Missing glyphs or text that overflows must be fixed, not ignored. |
| Tests and examples | `tests/fixtures/forecast.json`, `tests/integration.lua`, README screenshots | Replace Brașov-specific fixture values and expected dates/times. Keep the forecast, layout, power, network and daylight-saving checks meaningful. Label local previews as previews, not real Kindle captures. |

If the customized edition is installed over the Brașov edition, make sure an old Brașov forecast cannot appear as the new place's data. Validate the cached location or use a location-specific cache; do not remove books or unrelated files.

## Finish the edition

1. Run `luajit tests/integration.lua` from the repository root. Run `sh tests/install.sh` if the installer changed.
2. Inspect a full 800 × 600 preview for normal, long and error text. Check the artwork in daylight and at night. A preview is not a device test.
3. Install on the actual Kindle using [INSTALL-AGENT.md](INSTALL-AGENT.md), then confirm a fresh forecast, local clock, weather scenes, battery behavior and a clean return to KOReader.
4. Report exactly what was tested and what remains untested. Keep SSH keys, serial numbers, cached forecasts and personal reference photos out of a public repository.
