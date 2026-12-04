# LECH OS – pokyny pre Claude

LECH OS je vlastný operačný systém pre telefóny postavený na AOSP (Android 17), so zameraním na súkromie
a bezpečnosť. Vízia a plán: `docs/01` až `docs/16`, rozhodnutia `docs/adr/`. **Aktuálny stav a ďalšie kroky:
[docs/stav-prace.md](docs/stav-prace.md) – prečítať ako prvé.**

## Používateľ

- Stanislav (vlastník projektu, firma Lechstav s. r. o.) – **píše a čaká odpovede po slovensky**, nie je programátor.
- Od 3. 12. 2026 pracuje na **zostavovacom serveri `lech-server`** (Ubuntu 24.04 natívne, Ryzen 9 9900X, 64 GB;
  Claude Code beží priamo na ňom v `~/Lech-OS`). Príkazy so `sudo` spúšťa vlastník v samostatnom termináli (Ctrl+Alt+T).
  Tailscale: `lech-server` 100.98.70.24, notebook vlastníka `desktop-87qgcgn` 100.89.61.103. Notebook **LECHSPA**
  (WSL) už nepoužíva – má ho dcéra.
- Telefón: **Pixel 9 (tokay)**, LECH OS so **zamknutým bootloaderom** a kľúčom AVB LECH OS → nové zostavy len ako
  aktualizácia OTA (`tools/etapa2/11-pixel.sh aktualizovat`), nie fastboot. Kábel do portu USB-A (ľavý USB-C je
  poškodený). Na serveri natívny `adb` (zadný USB port servera).

## Ako s ním pracovať

- Krátko, vecne, krok za krokom; vždy napísať, či príkaz patrí do **Ubuntu** alebo do **PowerShell (správca)**.
- Odporúčanie namiesto zoznamu možností; nehádať – ak niečo nie je overené, povedať to. Nepredlžovať čakanie
  zbytočnými testami; šetriť kredit (neopakovať veľké výpisy, nečítať zbytočne súbory).
- Pred dlhým meraním alebo testom overiť predpoklady (napr. internet cez prístupový bod).
- **Po každej zostave a aktualizácii telefónu hneď aktualizovať `docs/stav-prace.md`** (verzia v telefóne, čo je
  v nej, čo čaká na ďalšiu zostavu) a pushnúť. Ďalší príkaz na zostavu vždy s verziou vyššou, než je v telefóne.
- **Nehádať názvy aktivít, akcií a zdrojov Androidu.** Overiť ich v zdrojovom kóde Androidu 17 (napr. manifest
  Settings: `https://raw.githubusercontent.com/GrapheneOS/platform_packages_apps_Settings/17/AndroidManifest.xml`)
  alebo v telefóne (`adb … shell cmd package resolve-activity …`). Žiadne tiché náhrady (napr. celé Nastavenia):
  keď cieľ chýba, ukázať hlásenie. (11. 11. 2026: položka Heslá otvárala celé Nastavenia.)

## Repozitár a postup

- Vetva `claude/lech-os-vision-tudkiw` – commit a push po každej ucelenej zmene; PR len na požiadanie.
- Zmeny AOSP sú záplaty v `patches/<projekt>/` (ADR-0010, `tools/etapa2/aplikuj-zaplaty.sh`), prehľad
  `patches/README.md`. Bezpečnostné opravy z bulletinov: `bezpecnost/`, `tools/etapa2/14-bezpecnost.sh`.
- Produkt `vendor/lech` (Pixel: `vendor/lech/products/lech_tokay.mk`), projekty GrapheneOS `manifests/lech-pixel.xml`.
- Zostava a aktualizácia telefónu (Ubuntu): `cd ~/Lech-OS && git pull && tools/etapa2/12-zostav-pixel.sh --ota
  --verzia <nová verzia> && tools/etapa2/11-pixel.sh aktualizovat` (verzia musí byť vyššia ako v telefóne).
- Postupy a záznam: `docs/11-etapa-2-cuttlefish.md` (časti 4i–4m), audity `audit/README.md`.
- Komentáre v kóde a správy commitov po anglicky, dokumentácia po slovensky.
- **Nikdy** do repozitára ani do správ: podpisové kľúče (`~/lech-keys`), heslá, e-mail používateľa.
