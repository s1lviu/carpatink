# CarpatInk — Stație meteo pe Kindle pentru Brașov

**Stația meteo Kindle cu vedere spre Brașov.** Un Kindle Basic mai vechi devine un tablou meteo ilustrat: vremea de acum, șase repere orare, tendința presiunii și ceasul, toate pe un singur ecran e‑ink de 800 × 600 pixeli. Kindle-ul ia prognoza direct de la Open‑Meteo. Nu ai nevoie de server, calculator pornit permanent, cont sau cheie API.

[English](README.md) · [Instalare](#instalare) · [Ghid pentru agent](INSTALL-AGENT.md) · [Cum funcționează](#cum-funcționează) · [Probleme frecvente](#probleme-frecvente)

![Captură reală a ecranului Kindle cu vremea din Brașov, prognoza orară și graficul presiunii](assets/screenshots/real-kindle.png)

*Captură directă din framebufferul Kindle Basic 2019 testat, 13 decembrie 2026. Este aplicația în funcțiune, nu o machetă din browser.*

<details>
<summary>Vezi și varianta cu ninsoare</summary>

![Previzualizare cu ninsoare desenată cu același atlas grafic folosit pe Kindle](assets/screenshots/snow-preview.png)

*Previzualizare desenată cu atlasul aplicației. Valorile meteo sunt un exemplu.*

</details>

## Ce arată

- Temperatura, cum se simte, starea vremii, vântul, umiditatea, apusul și bateria.
- Șase repere ale prognozei, din două în două ore, cu șansa de precipitații.
- Presiunea în **mmHg** și un grafic scurt al evoluției din ultimele aproximativ șase ore.
- Ora actualizată la fiecare minut când Kindle-ul este activ, la fiecare 15 minute în repaus și imediat după trezire.
- Ultima prognoză validă când lipsește internetul. Atingi ecranul ca să reîncerci; ții apăsat ca să revii în KOReader.

Aceasta este o prognoză pentru Brașov, nu o măsurătoare făcută de senzori locali.

## Instalare

### Ce îți trebuie

| Componentă | Configurația testată |
| --- | --- |
| Kindle | Basic 2019 / KT4 / J9G29R, ecran 600 × 800 |
| Firmware | 5.18.1 |
| Aplicație gazdă | KOReader KindleHF v2026.07.1 |
| Internet | Rețea Wi‑Fi salvată pe Kindle |

Pluginul acceptă panoul de 600 × 800 pixeli, folosit în orientare peisaj. Nu am testat alte rezoluții sau modele Kindle.

1. **Fă jailbreak dacă Kindle-ul nu îl are deja.** Verifică modelul și versiunea exactă în [asistentul KindleModding](https://kindlemodding.org/jailbreaking/). Pe dispozitivul testat am folosit [SpiderCat](https://kindlemodding.org/jailbreaking/SpiderCat/). Urmează instrucțiunile actuale ale proiectului respectiv, inclusiv pașii de după jailbreak.
2. **Instalează KOReader.** Dacă jailbreak-ul include KPM, caută pe Kindle, pe rând: `;kpm update`, `;kpm upgrade`, `;kpm install koreader`. Altfel urmează [ghidul oficial KOReader pentru Kindle](https://github.com/koreader/koreader/wiki/Installation-on-Kindle-devices). Pentru firmware 5.16.3 sau mai nou, alege pachetul KindleHF. Noi am testat [v2026.07.1](https://github.com/koreader/koreader/releases/tag/v2026.07.1).
3. **Ieși complet din KOReader înainte de conectarea USB.** În rădăcina unității Kindle trebuie să vezi dosarele `documents/` și `koreader/`.
4. **Copiază pluginul.** Pune dosarul `koreader/plugins/brasov.koplugin/` din acest repository în `<rădăcina Kindle>/koreader/plugins/brasov.koplugin/`. Copiază fișierele în dosarul existent; nu înlocui întregul KOReader. Pe macOS sau Linux folosește `./scripts/install.sh /cale/către/Kindle` (adaugă `--shortcut` doar dacă jailbreak-ul permite scriptleturi în bibliotecă). Agenții pot urma [ghidul scurt](INSTALL-AGENT.md).
5. **Ejectează Kindle-ul**, pornește KOReader și alege meniul de sus → **Tools → Meteo Brașov → Deschide panorama**. După prima descărcare reușită apare și graficul presiunii.

Dacă jailbreak-ul tău știe să pornească fișiere `.sh` din Biblioteca Amazon, poți copia opțional `documents/Meteo-Brasov.sh` în dosarul `documents/` de pe Kindle. Vei avea o scurtătură **Meteo Brașov** care deschide KOReader direct la stație. Pluginul funcționează și fără scurtătură, din meniul KOReader.

```text
rădăcina unității Kindle/
├── documents/
│   └── Meteo-Brasov.sh           # scurtătură opțională
└── koreader/
    └── plugins/
        └── brasov.koplugin/      # copiază tot dosarul
```

Este necesar KOReader deja instalat. Fișierele copiate pe un Kindle cu software Amazon nemodificat nu pot porni singure.

## Folosire și baterie

| Gest | Rezultat |
| --- | --- |
| Atingere scurtă | Cere o prognoză nouă |
| Apăsare lungă | Revine în KOReader |
| Tools → Meteo Brașov | Deschide stația, configurează Wi‑Fi automat și rotește imaginea cu 180° |

În timpul zilei, aplicația verifică vremea de regulă o dată pe oră. Când ploaia sau ninsoarea sunt prezente ori apropiate, intervalul scade la zece minute. Între 23:00 și 06:00 verifică la trei ore. Sub 15% baterie, fără alimentare, intervalul devine șase ore; la 5% sau mai puțin, actualizările meteo automate se opresc. Ceasul are programul lui separat și nu descarcă prognoza la fiecare minut.

SSH-ul integrat în KOReader este opțional și util pentru dezvoltare. Când Kindle-ul doarme, Wi‑Fi-ul se poate deconecta; SSH revine după trezire și reconectare. Repository-ul nu conține chei SSH, parole, fișiere personale sau prognoza salvată pe dispozitiv.

## Cum funcționează

```text
Open‑Meteo prin HTTPS → validare JSON → model meteo → atlas grafic → ecran Kindle
                             ↘ ultima prognoză validă rămâne salvată local
```

Codul este în [`koreader/plugins/brasov.koplugin/`](koreader/plugins/brasov.koplugin/): `main.lua` gestionează KOReader, rețeaua și repausul; `weather.lua` interpretează datele; `layout.lua` aranjează ecranul; `atlas.lua` și `sheet.gray` conțin textul și desenele pregătite pentru e‑ink. Atlasul este inclus, așa că instalarea nu cere JavaScript, Python sau compilare. Pentru a modifica cele zece scene meteo, contribuitorii pot rula [`tools/build_scenes.py`](tools/build_scenes.py) cu Python 3 și FFmpeg.

## Probleme frecvente

| Simptom | Ce verifici |
| --- | --- |
| Nu apare Meteo Brașov în Tools | Calea trebuie să se termine în `koreader/plugins/brasov.koplugin/`; repornește KOReader. |
| „Actualizare eșuată · Date salvate” | Conectează Wi‑Fi, verifică ora Kindle-ului, atinge ecranul și așteaptă câteva secunde. |
| Apare mmHg, dar nu și graficul | Actualizează prognoza. Un cache vechi nu are punctele orare de presiune. |
| Ceasul pare oprit în repaus | Avansează la minutele 00, 15, 30 și 45; după trezire se corectează imediat. |
| Kindle-ul nu apare în Finder/Explorer | Ieși complet din KOReader, apoi reconectează cablul de date. |
| SSH nu răspunde | Trezește Kindle-ul, reconectează Wi‑Fi și verifică Tools → Network → SSH server. |

Dacă problema persistă, verifică `koreader/crash.log` și menționează modelul, firmware-ul, versiunea KOReader și mesajul vizibil într-un issue. Nu publica parole sau chei private.

## Credite și licențe

Date meteo: [Open‑Meteo](https://open-meteo.com/), [CC BY 4.0](https://open-meteo.com/en/terms). Pictograme: [Lucide](https://lucide.dev/) sub ISC, unele derivate din Feather sub MIT. Font: [Roboto](https://github.com/googlefonts/roboto-3-classic) sub Apache 2.0. Notificările de licență sunt lângă fișierele pluginului. Ilustrația Brașovului a fost generată pornind de la o fotografie furnizată de utilizator și adaptată pentru e-ink; fotografia nu este distribuită. KOReader, lansatorul și jailbreak-ul sunt proiecte separate. Câteva fișiere KOReader folosite numai de testele de integrare își păstrează licența AGPL-3.0 în `tests/support/`.

Codul și ilustrația originale CarpatInk sunt publicate sub [MIT](LICENSE). Pentru contribuții, vezi [CONTRIBUTING.md](CONTRIBUTING.md). Agenții care lucrează în acest repository trebuie să citească [AGENTS.md](AGENTS.md).
