# CarpatInk — weather on an old Kindle

Turn a Kindle into a small weather station with a view of **Brașov**. The screen shows today's weather, the next few hours, a pressure trend and a clock. The Kindle gets the forecast itself over Wi-Fi; no server or computer needs to stay on.

[Română](README.ro.md) · [Install](#install-it) · [Make it yours](#make-it-yours) · [Agent install guide](INSTALL-AGENT.md)

![CarpatInk running on a Kindle, with the Black Church, Tâmpa and the Brașov forecast](assets/screenshots/real-kindle.png)

*Captured from the tested Kindle Basic 2019 on 13 December 2026. This is the running app.*

<details>
<summary>See the snow scene</summary>

![Snow preview made with the same artwork used on the Kindle](assets/screenshots/snow-preview.png)

*Artwork preview with example weather values.*

</details>

## What you get

- One easy-to-read screen, with no scrolling. The picture changes with the weather and time of day.
- Temperature, feels-like temperature, wind, humidity, sunset, battery and six forecast stops.
- Pressure in **mmHg**, plus a small graph showing its recent direction.
- A clock that updates every minute while the Kindle is awake and every 15 minutes on the sleep screen of the tested setup.
- While asleep, the Kindle briefly wakes for a weather update, then returns to sleep. These network wakes are at least one hour apart on battery; the clock uses a small screen refresh without Wi-Fi.
- The last good forecast stays visible if Wi-Fi is unavailable. Tap to try again; press and hold to return to KOReader.
- Fewer weather downloads when conditions are steady or the battery is low.

Keeping a live screen uses more battery than leaving a Kindle asleep normally, especially when Wi-Fi cannot connect. At 5% battery or below, automatic weather downloads pause until charging.

These are online forecast estimates for Brașov, not readings from a sensor in your home.

## Can I use it?

You need a Kindle that can run **KOReader** and connect to Wi-Fi. CarpatInk is made for a **600 × 800 pixel screen**, turned sideways. It has been tested on a **Kindle Basic 2019 (KT4 / J9G29R), firmware 5.18.1**, with KOReader KindleHF v2026.07.1. Other models have not been tested.

If KOReader already opens on your Kindle, use the three steps below. If you have only Amazon's software, check your exact model and firmware with the [KindleModding guide](https://kindlemodding.org/jailbreaking/), then follow [KOReader's Kindle guide](https://github.com/koreader/koreader/wiki/Installation-on-Kindle-devices). Copying CarpatInk by itself cannot add KOReader or jailbreak the device.

**Your device, your decision.** Jailbreaking and installing third-party software can affect how a Kindle works, its data or battery life. CarpatInk is an independent project, unaffiliated with Amazon, and is provided **as is, without any warranty**. You are solely responsible for the jailbreak, installation, use and any consequences on your device. Read the instructions for your exact model before proceeding.

## Install it

1. Exit KOReader completely. Connect the Kindle with a USB data cable. Its storage should contain `documents/` and `koreader/`.
2. On macOS or Linux, from this repository folder, run `./scripts/install.sh "/Volumes/Kindle"`, replacing `/Volumes/Kindle` with your Kindle's actual mount path. On Windows, copy the whole `koreader/plugins/brasov.koplugin/` folder into the Kindle's `koreader/plugins/` folder.
3. Eject the Kindle. Open KOReader, then **Tools → Meteo Brașov → Deschide panorama**. Save a Wi-Fi network and set the Kindle clock correctly so it can get a forecast.

The optional `--shortcut` flag adds a **Meteo Brașov** entry to the Amazon library on jailbreaks that support `.sh` scriptlets. The app works without it. For device checks and less common setups, use the [agent install guide](INSTALL-AGENT.md).

## Make it yours

The included edition is for Brașov. Another town, landmark, language or set of measurements needs changes to a copy of the project. Give a coding agent the text below after filling in the brackets. Attach a photo only if you own it or have permission to use it. The [customization guide](CUSTOMIZE.md) tells the agent exactly which files to change.

```text
Please adapt https://github.com/s1lviu/carpatink for my Kindle.
Read AGENTS.md, CUSTOMIZE.md and INSTALL-AGENT.md before changing anything.

My Kindle: [model and firmware; say whether KOReader already opens]
My location: [town, region, country]
Illustration: [landmark and visual style; I will attach a photo I may use, if any]
Show on screen: [weather details, other useful information, and what to omit]
Language and units: [for example English, °C, km/h, mmHg]
Battery/update preference: [for example balanced, as in the original]
Connection for installation: [USB or already-configured SSH]

Make a personal edition for this location and screen. Keep the forecast on
Kindle with no server. Check local time, daylight-saving changes, text fitting,
and artwork for day and night. Show me a preview, run the tests, install it if
my Kindle is ready, and verify a fresh forecast on the device. Tell me which
steps I must perform on the Kindle and what you could not test. If a requested
item needs a new data source, explain the options before adding one. Do not put
private keys, personal files or my reference photo in a public repository.
```

## Use and help

| On the weather screen | What happens |
| --- | --- |
| Tap | Ask for a new forecast |
| Press and hold | Return to KOReader |
| Tools → Meteo Brașov | Open the screen or change Wi-Fi/rotation options |

If you see **“Actualizare eșuată · Date salvate”**, check Wi-Fi and the Kindle clock, then tap once. The saved forecast remains on screen. If **Meteo Brașov** is missing from Tools, check that `koreader/plugins/brasov.koplugin/main.lua` is on the Kindle, then restart KOReader. More checks are in [INSTALL-AGENT.md](INSTALL-AGENT.md).

## Credits and project files

Forecast data comes from [Open-Meteo](https://open-meteo.com/) under [CC BY 4.0](https://open-meteo.com/en/terms). The interface uses [Lucide](https://lucide.dev/) icons and [Roboto](https://github.com/googlefonts/roboto-3-classic); their license notices are in the plugin folder. The Brașov artwork was generated from a user-provided reference photo and adapted for e-ink. The photo itself is not included.

CarpatInk's original code and generated artwork are under [MIT](LICENSE). KOReader and jailbreak tools are separate projects. Developers can read [AGENTS.md](AGENTS.md) and [CUSTOMIZE.md](CUSTOMIZE.md); contributions are explained in [CONTRIBUTING.md](CONTRIBUTING.md).
