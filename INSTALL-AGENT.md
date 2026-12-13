# Install CarpatInk on a Kindle — agent runbook

Goal: get the Brașov panorama running on the Kindle itself. The host computer is needed only to copy files. CarpatInk fetches weather directly from Open-Meteo afterward.

For a different location, illustration or set of measurements, make the changes described in [CUSTOMIZE.md](CUSTOMIZE.md) before copying the plugin.

Before device changes, make sure the owner has read the responsibility and no-warranty note in [README.md](README.md#can-i-use-it). Use the current jailbreak and KOReader instructions for their exact model and firmware.

## 1. Identify the device

Read **Settings → Device Options → Device Info** on the Kindle and record the model/generation and firmware version. Do not copy the full serial number into logs or issues. The tested device is **Kindle Basic 2019 / KT4 / J9G29R, firmware 5.18.1**, with a **600 × 800** display and **KOReader KindleHF v2026.07.1**. Other 600 × 800 Kindles may fit the layout but are untested. For example, [WP63GW is a 7th-generation Kindle Basic with a 6-inch screen](https://www.ifixit.com/Device/Kindle_7th_Generation); its firmware and KOReader setup still need checking. “7th generation” does not mean 7 inches.

Check whether **KOReader opens**. If it does, continue with step 2. If the Kindle only has Amazon software, use the current [KindleModding device/firmware wizard](https://kindlemodding.org/jailbreaking/) to choose the jailbreak, complete its device-specific steps, then install KOReader using [KOReader's Kindle guide](https://github.com/koreader/koreader/wiki/Installation-on-Kindle-devices). The plugin files alone cannot jailbreak a Kindle or start in the Amazon reader. Do not guess a jailbreak from the model name; firmware and device variant matter.

## 2. Copy the plugin over USB

Exit KOReader completely, connect a USB data cable, and wait for the Kindle storage volume. The volume root must contain `documents/`, `koreader/reader.lua`, and `koreader/plugins/`. From this repository root, run:

```sh
./scripts/install.sh "/Volumes/Kindle"
```

Replace `/Volumes/Kindle` with the actual USB mount path. The script refuses an unprepared destination and copies only the plugin directory. It preserves KOReader, other plugins, books and the existing forecast cache. On a jailbreak that supports `.sh` entries in the Amazon library, use `./scripts/install.sh "/Volumes/Kindle" --shortcut` to add the optional one-tap entry.

Eject the Kindle cleanly before unplugging it. Do not connect USB storage while KOReader is running.

## 3. Start and verify

Open KOReader → top menu → **Tools → Meteo Brașov → Deschide panorama**. Confirm that the entire screen fits without scrolling, the clock advances after a minute, and a short tap refreshes the forecast. Hold the panorama to return to KOReader. The device needs a saved Wi-Fi network and a correct clock for HTTPS. If the shortcut was installed, you can also open **Meteo Brașov** from the Amazon library.

For a sleep check, leave the panorama open and let the Kindle sleep. On the tested Kindle, the clock should change at the next 15-minute mark. Check the actual e-ink screen; a log entry or framebuffer buffer alone does not prove that the glass refreshed. A weather check needs at least an hour on battery: the Kindle briefly wakes for Wi-Fi, fetches directly from Open-Meteo, then sleeps again. SSH may be unreachable during deep sleep even when this works correctly.

If the page says **„Actualizare eșuată · Date salvate”**, check Wi-Fi and the Kindle clock, tap once, and wait. A successful old forecast remains visible offline. If the plugin is absent from Tools, inspect the path `koreader/plugins/brasov.koplugin/main.lua` on the USB volume and restart KOReader.

## Optional: install over an already configured SSH connection

Use this only when KOReader's SSH server is already active and the host has an authorized login and verified host key. First confirm that `/mnt/us/koreader/reader.lua` exists and that the Kindle has `koreader/plugins/`. Copy the contents of `koreader/plugins/brasov.koplugin/` into `/mnt/us/koreader/plugins/brasov.koplugin/`, then restart KOReader so it loads the new code. Do not place an SSH private key or host-specific address in the repository. USB remains the repeatable default.

## Handoff

Report the model, firmware, KOReader version, installation path, whether the panorama opened, and whether a fresh forecast appeared. Report any untested device as untested even if it runs successfully once; longer battery and sleep behavior may differ.
