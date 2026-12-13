# CarpatInk — Kindle Weather Station for Brașov

**A Kindle weather station with a view of Brașov.** An old Kindle Basic becomes a quiet, illustrated weather display: current conditions, six forecast stops, a pressure trend and a clock, all on one 800 × 600 e‑ink screen. The Kindle fetches weather directly from Open‑Meteo. No companion computer, local server, account or API key is needed.

[Română](README.ro.md) · [Install](#install) · [Agent install guide](INSTALL-AGENT.md) · [How it works](#how-it-works) · [Troubleshooting](#troubleshooting)

![Real Kindle framebuffer capture showing CarpatInk in Brașov at 16:06, with current weather, six hourly stops and a pressure sparkline](assets/screenshots/real-kindle.png)

*Real framebuffer capture from the tested Kindle Basic 2019, 13 December 2026. This is the running plugin, not a browser mockup.*

<details>
<summary>See the snow scene</summary>

![Snow preview rendered with the same grayscale atlas used by the Kindle plugin](assets/screenshots/snow-preview.png)

*Preview rendered from the plugin's grayscale atlas. Weather values are an example, not a live forecast.*

</details>

## The useful bits

- A single landscape screen designed around Brașov's skyline, the Black Church and Tâmpa.
- Temperature, feels like, condition, wind, humidity, sunset, battery and six two-hour forecast stops.
- Pressure in **mmHg**, with a seven-point trend covering roughly the previous six hours.
- The clock advances every minute while awake and every 15 minutes on the sleep screen; it corrects itself as soon as the Kindle wakes.
- A saved forecast remains visible during network outages. Touch the screen to retry; hold it to return to KOReader.
- Weather requests adapt to conditions and battery level. The normal daytime interval is one hour; approaching rain or snow uses ten minutes, nighttime uses three hours, and a low battery extends or stops automatic requests.

This is a forecast display. It does not measure local temperature or pressure with a sensor.

## Install

### Requirements

| Item | Tested setup |
| --- | --- |
| Kindle | Basic 2019 / KT4 / J9G29R, 600 × 800 display |
| Firmware | 5.18.1 |
| Runtime | KOReader KindleHF v2026.07.1 |
| Network | Saved Wi‑Fi network; the Kindle connects directly to Open‑Meteo |

The plugin checks for an 800 × 600 landscape canvas (the same 600 × 800 panel in portrait). Other Kindle models and resolutions have not been tested.

1. **Jailbreak your Kindle if needed.** Check your exact model and firmware with the [KindleModding jailbreak wizard](https://kindlemodding.org/jailbreaking/). The tested KT4 on firmware 5.18.1 used [SpiderCat](https://kindlemodding.org/jailbreaking/SpiderCat/). Follow that project's current instructions and post-jailbreak steps.
2. **Install KOReader.** If your jailbreak includes KPM, use the Kindle search commands `;kpm update`, `;kpm upgrade`, then `;kpm install koreader`. Otherwise follow [KOReader's Kindle installation guide](https://github.com/koreader/koreader/wiki/Installation-on-Kindle-devices) and choose the KindleHF package for firmware 5.16.3 or later. This project was tested with [KOReader v2026.07.1](https://github.com/koreader/koreader/releases/tag/v2026.07.1).
3. **Exit KOReader completely before USB file transfer.** Connect the Kindle to your computer. The USB root should contain `documents/` and `koreader/`.
4. **Copy the plugin.** Merge this repository's `koreader/plugins/brasov.koplugin/` into `<Kindle USB root>/koreader/plugins/brasov.koplugin/`. Do not replace the entire KOReader directory. On macOS or Linux, use the checked helper `./scripts/install.sh /path/to/Kindle` (add `--shortcut` only if your jailbreak supports library scriptlets). Agents can follow [the one-page runbook](INSTALL-AGENT.md).
5. **Eject the Kindle**, open KOReader, then open the top menu → **Tools → Meteo Brașov → Deschide panorama**. The first successful download fills the pressure chart.

If your jailbreak already supports `.sh` scriptlets in the Amazon library, you may also copy `documents/Meteo-Brasov.sh` into the Kindle's `documents/` folder. This adds a one-tap **Meteo Brașov** entry that opens KOReader and the panorama. The shortcut is optional; the plugin works from KOReader's menu without it.

### What goes where

```text
Kindle USB root/
├── documents/
│   └── Meteo-Brasov.sh           # optional Amazon-library shortcut
└── koreader/
    └── plugins/
        └── brasov.koplugin/      # copy this whole directory
```

KOReader must already be installed. Copying these files to an unmodified Amazon Kindle will not launch the plugin.

## Controls and power

| Action | Result |
| --- | --- |
| Tap the panorama | Request a fresh forecast |
| Hold the panorama | Return to KOReader |
| KOReader Tools → Meteo Brașov | Open the panorama, toggle automatic Wi‑Fi, rotate the image 180° |

The clock refreshes only its small screen region while the device is awake. During sleep it uses KOReader's wake timer at quarter-hour boundaries. Weather requests are independent of clock ticks: normally every 60 minutes by day, every 10 minutes for wet or imminent wet weather, every three hours between 23:00 and 06:00, every six hours below 15% battery, and paused at 5% or less while unplugged. A failed request retries later and keeps the last valid forecast.

KOReader's built-in SSH server is useful for developers but is **not required** for the station. A sleeping Kindle can drop Wi‑Fi, so SSH may become reachable only after waking and reconnecting the device. No SSH keys, passwords, private device files or cached forecasts are included in this repository.

## How it works

```text
Open‑Meteo HTTPS → JSON validation → weather model → grayscale sprite atlas → Kindle framebuffer
                         ↘ last valid forecast cached on the Kindle
```

| File | Job |
| --- | --- |
| `main.lua` | KOReader plugin, touch events, network requests, cache, sleep and battery scheduling |
| `weather.lua` | Open‑Meteo request, weather interpretation, Romanian time, mmHg conversion |
| `layout.lua` | Single-screen drawing instructions and pressure sparkline |
| `atlas.lua` + `sheet.gray` | Coordinates and pixels for pre-rendered text, icons and Brașov scenes |

The source is in [`koreader/plugins/brasov.koplugin/`](koreader/plugins/brasov.koplugin/). The optional launcher is [`documents/Meteo-Brasov.sh`](documents/Meteo-Brasov.sh). The atlas is committed, so installation does not require JavaScript, Python or a build step. Contributors can regenerate the ten day/night weather scenes with [`tools/build_scenes.py`](tools/build_scenes.py); that optional art workflow needs Python 3 and FFmpeg.

## Troubleshooting

| Symptom | Check |
| --- | --- |
| “Meteo Brașov” missing from Tools | Confirm the directory ends in `koreader/plugins/brasov.koplugin/`, then restart KOReader. |
| “Actualizare eșuată · Date salvate” | Connect the Kindle to Wi‑Fi, check its clock, tap once, and wait a few seconds. The old forecast remains on screen. |
| Pressure number but no graph | The old cache predates hourly pressure. Fetch a new forecast once; the graph needs at least two valid points. |
| Clock seems frozen while sleeping | It advances at 00, 15, 30 and 45 minutes. It updates immediately on resume and every minute while awake. |
| Kindle does not appear as a USB drive | Exit KOReader first, then reconnect the data cable. |
| SSH cannot connect | Wake the Kindle, reconnect Wi‑Fi, and check KOReader Tools → Network → SSH server. SSH is optional. |

For persistent problems, inspect `koreader/crash.log` on the Kindle and include the model, firmware, KOReader version and the visible error in an issue. Do not post passwords, private keys or a full device dump.

## Compatibility, credits and license

The tested device is a Kindle Basic 2019 on firmware 5.18.1. KOReader, its launchers and the jailbreak are separate projects; follow their current compatibility guidance before installing on another device. This repository contains the CarpatInk plugin and optional scriptlet, not KOReader or a jailbreak payload.

Weather data: [Open‑Meteo](https://open-meteo.com/), [CC BY 4.0](https://open-meteo.com/en/terms). Interface icons: [Lucide](https://lucide.dev/) under ISC (some Feather-derived icons under MIT). Typeface: [Roboto](https://github.com/googlefonts/roboto-3-classic) under Apache 2.0. Their notices are included beside the plugin assets. The Brașov artwork was generated from a user-provided reference photo and adapted for e-ink; the photo itself is not distributed. KOReader is distributed separately under its own license. A few KOReader source files used only by the integration tests retain their AGPL-3.0 license in `tests/support/`.

CarpatInk's original code and artwork are released under [MIT](LICENSE). Contributions are welcome; see [CONTRIBUTING.md](CONTRIBUTING.md). Agents working on this repository should read [AGENTS.md](AGENTS.md).
