# CarpatInk — vremea pe un Kindle mai vechi

Transformă un Kindle într-o mică stație meteo cu vedere spre **Brașov**. Pe ecran vezi vremea de azi, orele următoare, tendința presiunii și ceasul. Kindle-ul ia prognoza singur, prin Wi-Fi; nu trebuie să ții pornit un server sau calculator.

[English](README.md) · [Instalare](#instalare) · [Personalizează-l](#personalizează-l) · [Ghid pentru agent](INSTALL-AGENT.md)

![CarpatInk pe Kindle, cu Biserica Neagră, Tâmpa și prognoza pentru Brașov](assets/screenshots/real-kindle.png)

*Captură de pe Kindle Basic 2019 testat, 13 decembrie 2026. Așa arată aplicația în funcțiune.*

<details>
<summary>Vezi și varianta cu ninsoare</summary>

![Previzualizare cu ninsoare, creată din ilustrația folosită pe Kindle](assets/screenshots/snow-preview.png)

*Previzualizare a ilustrației, cu valori meteo de exemplu.*

</details>

## Ce afișează

- Un singur ecran, fără derulare. Peisajul se schimbă după vreme și momentul zilei.
- Temperatura, cum se simte, vântul, umiditatea, apusul, bateria și șase repere ale prognozei.
- Presiunea în **mmHg**, cu un grafic mic al direcției recente.
- Ceas actualizat la fiecare minut când Kindle-ul este treaz și la 15 minute pe ecranul de repaus al configurației testate.
- În repaus, Kindle-ul se trezește scurt pentru prognoză, apoi adoarme singur. Pe baterie, aceste treziri prin Wi-Fi sunt la cel puțin o oră distanță; ceasul schimbă doar o mică parte a ecranului, fără Wi-Fi.
- Ultima prognoză bună rămâne vizibilă când nu merge Wi-Fi-ul. Atingi ecranul ca să reîncerci; ții apăsat ca să revii în KOReader.
- Mai puține descărcări când vremea este stabilă sau bateria este aproape goală.

Un ecran mereu actualizat consumă mai mult decât repausul obișnuit al Kindle-ului, mai ales când Wi-Fi-ul nu se poate conecta. La cel mult 5% baterie, descărcările meteo automate se opresc până la încărcare.

Sunt estimări meteo pentru Brașov, nu măsurători făcute de un senzor din locuință.

## Merge pe Kindle-ul meu?

Ai nevoie de un Kindle pe care funcționează **KOReader** și Wi-Fi. CarpatInk este făcut pentru un **ecran de 600 × 800 pixeli**, ținut pe orizontală. A fost testat pe **Kindle Basic 2019 (KT4 / J9G29R), firmware 5.18.1**, cu KOReader KindleHF v2026.07.1. Alte modele nu au fost testate.

Dacă KOReader se deschide deja, urmează cei trei pași de mai jos. Dacă ai doar software-ul Amazon, verifică modelul și firmware-ul exact în [ghidul KindleModding](https://kindlemodding.org/jailbreaking/), apoi urmează [ghidul KOReader pentru Kindle](https://github.com/koreader/koreader/wiki/Installation-on-Kindle-devices). Simpla copiere a CarpatInk nu instalează KOReader și nu face jailbreak.

**Kindle-ul tău, decizia ta.** Jailbreak-ul și instalarea unui software extern pot afecta funcționarea, datele sau autonomia dispozitivului. CarpatInk este un proiect independent, fără legătură cu Amazon, oferit **ca atare, fără nicio garanție**. Îți asumi integral răspunderea pentru jailbreak, instalare, folosire și consecințele asupra dispozitivului. Citește instrucțiunile pentru modelul tău înainte să începi.

## Instalare

1. Ieși complet din KOReader. Conectează Kindle-ul cu un cablu USB de date. Pe unitatea lui trebuie să vezi `documents/` și `koreader/`.
2. Pe macOS sau Linux, din dosarul acestui proiect, rulează `./scripts/install.sh "/Volumes/Kindle"`, înlocuind `/Volumes/Kindle` cu calea reală a Kindle-ului. Pe Windows, copiază tot dosarul `koreader/plugins/brasov.koplugin/` în `koreader/plugins/` de pe Kindle.
3. Ejectează Kindle-ul. Deschide KOReader, apoi **Tools → Meteo Brașov → Deschide panorama**. Salvează o rețea Wi-Fi și verifică ora Kindle-ului pentru a primi prognoza.

Opțiunea `--shortcut` adaugă **Meteo Brașov** în Biblioteca Amazon dacă jailbreak-ul permite scriptleturi `.sh`. Aplicația funcționează și fără scurtătură. Pentru verificări pe dispozitiv și configurații mai puțin obișnuite, vezi [ghidul pentru agent](INSTALL-AGENT.md).

## Personalizează-l

Versiunea inclusă este pentru Brașov. Pentru alt oraș, alt reper, altă limbă sau alte informații pe ecran, un agent poate modifica o copie a proiectului. Completează parantezele de mai jos și trimite textul unui agent de programare. Atașează o fotografie doar dacă îți aparține sau ai dreptul să o folosești. [Ghidul de personalizare](CUSTOMIZE.md) îi arată agentului ce fișiere trebuie schimbate.

```text
Adaptează https://github.com/s1lviu/carpatink pentru Kindle-ul meu.
Citește mai întâi AGENTS.md, CUSTOMIZE.md și INSTALL-AGENT.md.

Kindle-ul meu: [modelul și firmware-ul; spune dacă KOReader pornește deja]
Localitatea: [orașul, regiunea, țara]
Ilustrația: [reperul și stilul dorit; pot atașa o fotografie pe care am dreptul să o folosesc]
Ce să afișeze: [informații meteo, alte informații utile și ce să lipsească]
Limba și unitățile: [de exemplu română, °C, km/h, mmHg]
Bateria și actualizările: [de exemplu echilibrat, ca în varianta originală]
Conectare pentru instalare: [USB sau SSH deja configurat]

Creează o variantă personală pentru localitatea și ecranul meu. Păstrează
prognoza direct pe Kindle, fără server. Verifică ora locală, schimbările de
oră, încadrarea textului și ilustrația pentru zi și noapte. Arată-mi întâi
o previzualizare, rulează testele, instalează dacă dispozitivul este pregătit
și verifică pe Kindle o prognoză nouă. Spune-mi ce pași trebuie să fac eu pe
dispozitiv și ce nu ai putut testa. Nu publica chei, fișiere personale sau
fotografia mea de referință într-un repository public. Dacă o informație cerută
are nevoie de altă sursă de date, explică-mi opțiunile înainte să o adaugi.
```

## Folosire și ajutor

| Pe ecranul meteo | Ce se întâmplă |
| --- | --- |
| Atingere scurtă | Cere o prognoză nouă |
| Apăsare lungă | Revine în KOReader |
| Tools → Meteo Brașov | Deschide stația sau schimbă opțiunile Wi-Fi și orientarea |

Dacă vezi **„Actualizare eșuată · Date salvate”**, verifică Wi-Fi-ul și ora Kindle-ului, apoi atinge ecranul o dată. Prognoza salvată rămâne vizibilă. Dacă **Meteo Brașov** lipsește din Tools, verifică dacă pe Kindle există `koreader/plugins/brasov.koplugin/main.lua`, apoi repornește KOReader. Alte verificări sunt în [INSTALL-AGENT.md](INSTALL-AGENT.md).

## Credite și fișierele proiectului

Prognoza vine de la [Open-Meteo](https://open-meteo.com/) sub [CC BY 4.0](https://open-meteo.com/en/terms). Interfața folosește pictograme [Lucide](https://lucide.dev/) și fontul [Roboto](https://github.com/googlefonts/roboto-3-classic); notificările de licență sunt în dosarul pluginului. Ilustrația Brașovului a fost generată pornind de la o fotografie furnizată de utilizator și adaptată pentru e-ink. Fotografia nu este inclusă.

Codul și ilustrația originale CarpatInk au licență [MIT](LICENSE). KOReader și uneltele de jailbreak sunt proiecte separate. Pentru dezvoltare, vezi [AGENTS.md](AGENTS.md) și [CUSTOMIZE.md](CUSTOMIZE.md); pentru contribuții, vezi [CONTRIBUTING.md](CONTRIBUTING.md).
