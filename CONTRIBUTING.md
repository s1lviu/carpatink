# Contributing

Issues with a device model, firmware, KOReader version and a photo or screenshot of the visible problem are useful. Remove personal data before posting logs. The tested setup and installation steps are in [README.md](README.md); Romanian instructions are in [README.ro.md](README.ro.md).

For code changes, read [AGENTS.md](AGENTS.md), keep the plugin installable by copying just `koreader/plugins/brasov.koplugin/`, and run `luajit tests/integration.lua` from the repository root. To adapt another location or illustration, follow [CUSTOMIZE.md](CUSTOMIZE.md). Add a short note describing what changed and how it was checked. For artwork, include the updated atlas and an accurate preview or real Kindle screenshot.

The interface is tailored to Brașov and a 600 × 800 panel. Please open an issue before a change that would add a server dependency, change the resolution, or alter the battery schedule; that will help keep installation simple and the behavior predictable.
