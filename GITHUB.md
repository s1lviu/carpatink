# Publishing notes

**Repository name:** `carpatink`

**Description:** Turn a jailbroken Kindle into a serverless Brașov weather station: illustrated e-ink panorama, live clock, forecast, pressure trend and battery-aware updates.

**Suggested topics:** `kindle`, `koreader`, `eink`, `weather-station`, `brasov`, `open-meteo`, `lua`, `jailbreak`

Choose `README.md` as the GitHub front page; it links to the Romanian version and shows a real device capture first. Upload the whole repository directory, including `.github/`, `assets/`, `tests/`, `tools/`, `scripts/`, the license and `AGENTS.md`. The project is source and assets only: it does not redistribute Kindle firmware, jailbreak payloads, or KOReader binaries. A full KOReader device bundle, if provided separately, is not part of this source repository.

For an agent installing onto a Kindle, point it to [INSTALL-AGENT.md](INSTALL-AGENT.md). For another location, illustration or set of information, start with the copy-and-paste request in [README.md](README.md#make-it-yours) and [CUSTOMIZE.md](CUSTOMIZE.md). The shortest path for a device that already runs KOReader is `./scripts/install.sh "/Volumes/Kindle"`, followed by ejecting and opening the panorama in KOReader.
