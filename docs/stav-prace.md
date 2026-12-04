# Stav práce (12. 11. 2026)

## Hotové

- **Etapa 2 a brána 1 – Overený základ: splnená** ([docs/08](08-plan-etap.md)): LECH OS na Pixeli 9 so zamknutým
  bootloaderom a vlastným kľúčom, 3 OTA aktualizácie s návratom po chybnej, generálka mesačnej aktualizácie,
  0 neznámych spojení pri prvom štarte aj počas 24 h (meranie mimo telefónu, `tools/etapa2/13-meranie-mimo.sh`).
- **Telefón: LECH OS 0.5.9-dev** (OTA 13. 11. 2026 ~09:00 do slotu _b). Ďalšia zostava **0.5.10-dev**. **Overené 13. 11.:** Mapy
  prepodpísané v systéme sa otvoria (po zmene podpisu ostal starý priečinok `/storage/emulated/0/Android/data/
  app.organicmaps` cudzieho UID → „Permission denied“ pri sťahovaní mapy; zmazaný cez adb, sťahovanie ide – len tento
  telefón, nová inštalácia to nemá); klávesnica LatinIME navrhuje slovenské slová (slovník funguje). Prepínač **„Prediktívny text“** je na
  prvej obrazovke nastavení klávesnice (podržať čiarku → Nastavenia klávesnice Android (AOSP)) – overené. Ikona Máp nová – overené.
  **Neoverené:** GPS vonku. **Čaká na 0.5.10-dev:** názov „Klávesnica“ namiesto „Klávesnica Android (AOSP)“
  (`patches/packages/inputmethods/LatinIME` 0002). V 0.5.9-dev: ikona Máp, Mapy prepodpísané v systéme, slovenský slovník,
  prepínač Prediktívny text, bez HeliBoard, GPS s PSDS z kópie GrapheneOS.
- **Predtým 0.5.7-dev** (OTA 12. 11. 2026 ~21:40 do slotu _b): Organic Maps mimo systému, názov „Mapy“
  a „Obchod aplikácií“ – **overené v telefóne** (13. 11.): názvy, nová ikona Obchodu, Mapy sa otvárajú (kópia v /data). Ďalšia zostava **0.5.8-dev**: **ikona Máp** (obrázok vlastníka 13. 11. → `branding/ikony/mapy`,
  vrstvy `ic_mapy`, tematická ikona = špendlík; cez `lech.os.ikony`). **Mapy znova súčasťou systému** (vlastník: po obnovení výrobných
  nastavení nesmú zmiznúť): Organic Maps overená z F-Droid a **prepodpísaná zostavou** (`default_dev_cert`, v podpísanom
  vydaní kľúč LECH OS) – Soong uloží knižnice nezbalené, Android ich načíta z APK. Aktualizácie Máp prídu s LECH OS,
  nie z F-Droid. Kópia v /data s podpisom F-Droid sa po aktualizácii nahradí systémovou. Overiť: Mapy sa otvoria.
  **GPS:** bez PSDS telefón vonku polohu nenašiel – `frameworks/base` 0009
  teraz berie PSDS z kópie GrapheneOS `samsung.psds.grapheneos.org` (ako GrapheneOS), SUPL ostáva vypnutý – **až v 0.5.9-dev**
  (0.5.8-dev už bežala, keď vznikla). Overiť:
  poloha vonku do ~1 min. **Klávesnica:** HeliBoard vyradený; klávesnica
  Androidu (LatinIME) dostane **slovenský slovník** `main_sk.dict` (codeberg Helium314/aosp-dictionaries, 6 694 001 B,
  SHA-256 a955a81e…, overené 13. 11.; krok v `12-zostav-pixel.sh`, kopíruje do LatinIME `java/res/raw`). Prepínač
  **„Prediktívny text“** na prvej obrazovke nastavení klávesnice (`patches/packages/inputmethods/LatinIME` 0001).
  Overiť: klávesnica po aktualizácii, slovenčina, návrhy slov, prepínač.
- **Predtým 0.5.6-dev** (12. 11. 2026 ~19:45, OTA do slotu _a; zostava len s `--ulohy 4`, s viac úlohami
  došla pamäť pri `services.jar`). V nej: HeliBoard 4.2 a Organic Maps z overeného indexu F-Droid, Obchod aplikácií
  (názov + ikona vlastníka). **Organic Maps v systéme padala** („liborganicmaps.so not found“: APK z F-Droid má
  knižnice zbalené, Android ich systémovým aplikáciám nerozbaľuje, `android_app_import` to nevie). Po
  `adb install -r ~/lech-work/tretie/OrganicMaps.apk` (bežná aplikácia v /data) **funguje**. Preto je od 0.5.7-dev
  zo systému vyradená (kópia v /data zostane); nový telefón ju nainštaluje z Obchodu – neskôr zvážiť inštaláciu pri
  prvom štarte. HeliBoard zapnutý a funguje (slovenčina, rozloženie QWERTY). **Slovenský slovník
  v HeliBoard nie je** (Slovníky: len interné en, bn, bg, fr, el, nl, hu, de, pt …) – ručné pridanie zo súboru
  (codeberg.org/Helium314/aosp-dictionaries) vlastník odmieta („kto má ťukať“): **úloha – slovenský slovník priamo
  v systéme**, bez ťukania; zistiť spôsob (zdroj slovníka overiť, nehádať). Vlastník
  (12. 11.): zložitosť skryť, v klávesnici len **jeden prepínač prediktívneho textu**. Návrh: vlastná zostava
  „LECH Klávesnica“ zo zdrojov HeliBoard (GPL-3.0) so slovenským slovníkom a zjednodušenými nastaveniami, aktualizácie
  cez OTA LECH OS (nie F-Droid) – väčšia úloha, zatiaľ nezačatá. Overiť ešte: Obchod – názov a ikona.
  **V 0.5.7-dev:** Organic Maps mimo systému, názov
  **„Mapy“** (`frameworks/base` 0011, `frameworks/libs/systemui` 0003); ikona Máp (`ic_mapy`) čaká na obrázok od
  vlastníka (ZIP ako pri Obchode).
- **V 0.5.0-dev až 0.5.2-dev (12. 11.), overiť v telefóne:**
  - **Vlastné číslo zostavy** `lech.<verzia>` (`tools/etapa2/05-zostav-aosp.sh`, BUILD_NUMBER). Doteraz mali všetky
    zostavy rovnaký odtlačok (`eng.<používateľ>`), telefón si po aktualizácii nechal starý rozbor systémových aplikácií
    a plocha staré názvy: ikona Nastavení sa volá „Režim v lietadle“ (starý odkaz na text prvej verzie LECH Nastavení).
    Prvý štart 0.5.0-dev trval dlhšie (systém aplikácie načíta nanovo); potom má byť názov „Nastavenia“.
  - **Horné menu (rýchle nastavenia)** – prekrytie `LechSystemUIOverlay` (`vendor/lech/overlay/systemui`): 14 dlaždíc
    rovnakej veľkosti, dve v riadku (Wi-Fi, Mobilné dáta, Bluetooth, Baterka, Režim v lietadle, Otáčanie, Šetrič
    batérie, Režimy, Hotspot, Poloha, Mikrofón, Fotoaparát, Tmavý motív, Nahrávanie obrazovky), bez Peňaženky, Prenosu
    a Ovládania zariadení. V telefóne sa prejaví až po: stiahnuť menu → ceruzka (Upraviť) → Resetovať.
  - **Nastavenia → Zámka SIM karty** (PIN SIM): nová položka pod Sieťou a internetom, otvára
    `Settings$IccLockSettingsActivity` (overené v manifeste Settings 17); ikona `ic_set_sim` nakreslená v štýle
    ostatných (vlastník môže poslať svoju).
  - **Fotoaparát číta QR kódy** (12. 11.): v režime FOTO sa náhľad niekoľkokrát za sekundu dekóduje knižnicou ZXing
    v telefóne (`QrCodes.java`, modul `lech-zxing-core` vo `vendor/lech/kniznice/zxing`, jar z Maven Central so
    súčtami v README). Nájdený kód sa ukáže v pruhu hore: odkaz → Otvoriť (prehliadač), Wi-Fi → Pripojiť (Android sa
    spýta na uloženie siete, heslo sa nezobrazuje), telefón → Zavolať, e-mail → Napísať (zatiaľ niet e-mailovej
    aplikácie), text → Kopírovať. Nie pri videu, pre iné aplikácie ani na zamknutej obrazovke. Kompilácia overená
    mimo AOSP (aapt2, javac, d8 zo SDK 37), dekódovanie overené testom v Jave; v telefóne neoverené.
  - **Dvojité ikony v zozname aplikácií** (Súbory, Nastavenia, PDF Viewer v 0.5.2-dev): skrytie cez prekrytie
    `LechLauncherOverlay` nefungovalo, zoznam je teraz priamo v Launcher3 (`patches/packages/apps/Launcher3` 0002),
    prekrytie odstránené – v 0.5.3-dev **overené** (každá aplikácia raz).
  - **F-Droid** chýbal v 0.5.1/0.5.2-dev (apksigner bez Javy, potom Soong vyžadoval `preprocessed`) – v 0.5.3-dev je.
  - **Vlastná Kalkulačka a PDF podľa návrhov vlastníka** (12. 11., v 0.5.2-dev): `LechKalkulacka` (nahrádza
    ExactCalculator, ten je zo zostavy aj z `manifests/lech-pixel.xml` preč) a `LechPdf` (knižnica PDF; PDF otvára
    prehliadač GrapheneOS `PdfViewerGOS`, jeho ikona na ploche je skrytá). Ikony vlastníka (`branding/ikony`
    kalkulacka, pdf). Kompilácia overená mimo AOSP (SDK 37), výpočty testom (161 kontrol); v telefóne neoverené.
  - **Prehliadač bez slova Vanadium** v Nastaveniach (zoznam aplikácií, Predvolené aplikácie), v dialógoch povolení a
    upozorneniach: záplata `frameworks/base` 0010 (názov „Prehliadač“ a ikona LECH OS). Súčasť systému sa volá
    „Prehliadač – súčasť systému“. V samotnej aplikácii (jej menu) ostáva Vanadium.
  - **F-Droid v systéme** (vlastník: zákazník nemá nič sťahovať ručne): pred každou zostavou ho
    `tools/etapa2/tretie_aplikacie.py` stiahne z f-droid.org, overí balík a certifikát podpisu (SHA-256 zverejnený
    F-Droid v `ClientWhitelist.java` jeho Privileged Extension) a vloží ako `LechFDroid` (podpis vydavateľa, takže
    sa aktualizuje sám). Bez internetu sa použije posledná overená kópia v `~/lech-work/tretie`. F-Droid sa sám
    pripája na f-droid.org (aktualizácia katalógu) – pri ďalšom meraní spojení počítať s ním.

## Rozpracované – etapa 3 (vlastné grafické prostredie)

| Úloha | Stav |
|-------|------|
| E3-01 Prehliadač a WebView Vanadium (ADR-0011) | v telefóne; ikona LECH cez balík ikon plochy (`patches/frameworks/libs/systemui` 0002, modul `LechIkony`) – **overiť v 0.2.0-dev** |
| E3-03 Plocha: tapeta, tvar ikon, 10 ikon (`branding/ikony`), 4 stĺpce s ikonami 66 dp (`patches/packages/apps/Launcher3`) | v zostave **0.2.0-dev** (používateľ zostavuje); po aktualizácii `adb … shell pm clear com.android.launcher3` |
| Nová animácia pri štarte (logo z tapety, kruhy, „YOUR SECURE PHONE“, `tools/make_bootanimation.py`, logo `branding/logo`) | zip v `vendor/lech/bootanimation`, v telefóne od 0.2.1-dev, schválená |

## Prechod na základ GrapheneOS (ADR-0012, rozhodnutie vlastníka 13. 11. 2026)

Dôvod: zóna Google (Fio banka a ďalšie aplikácie závislé od Google Play) – [docs/18](18-google-play-v-sandboxe.md).
Súčasná línia `~/aosp` (0.5.x) ostáva, kým prechod neprejde; nový strom je `~/gos`.

1. **Stiahnuť strom GrapheneOS** – `tools/etapa2/15-grapheneos-strom.sh` (značku vydania zapísať do
   `manifests/grapheneos-tag`). Spustené 13. 11. ~11:10, vydanie **2026110800** (pripnuté v `manifests/grapheneos-tag`), sťahuje sa do `~/gos`.
2. **Triedenie záplat – hotové 13. 11.** (`16-triedenie-zaplat.sh`): z 40 je 18 už v GrapheneOS, 13 sadne, 8 konflikt,
   1 chýba projekt. Sada pre nový základ: `patches-gos/` (8 záplat: názvy/ikony, plocha, klávesnica) – prehľad
   `patches-gos/README.md`. Skripty majú režim `LECH_BASE=gos` cez obal `tools/etapa2/gos.sh` (strom `~/gos`, pracovný
   priečinok `~/lech-work-gos`, obrazy `/mnt/c/lech/pixel-gos`). **13. 11. 12:50: `gos.sh 12-priprav-pixel.sh` prešiel
   na prvý raz** (8 záplat nasadených, adevtool si zostavil nástroje za 23 min, `vendor/google_devices/tokay` 1,8 GB).
   **Prvá zostava na GrapheneOS prešla 13. 11. 23:28** (`lech_tokay-cur-userdebug`, 620 min, BUILD_ID
   CP3A.261005.005, opravy 2026-11-01, ARMv9; balík `~/lech-work-gos/pixel-ota/lech-tokay-ota-0.6.0-dev.zip` 1620 MB,
   obrazy `/mnt/c/lech/pixel-gos`). Opravy cestou: BUILD_ID_<produkt> pre `lech_tokay` (`05-zostav-aosp.sh`), kľúč
   `gmscompat_lib` (`06-zostav-lech.sh` dopĺňa chýbajúce kľúče). Bez Obchodu, Máp a ikon (nástroje vznikli až v nej)
   – doplní druhá zostava (hotová 14. 11. 08:33, balík 1675 MB).
   **OTA 0.5.9-dev → 0.6.0-dev 14. 11. zlyhala:** nový slot _a nenaštartoval (príčina neznáma, pstore prázdny),
   telefón sa vrátil do _b a starý systém skončil v recovery „Cannot load Android system“
   (`--prompt_and_wipe_data --reason=set_policy_failed:/data/bootchart` – údaje už starý systém nevie odomknúť).
   Poučenie: prechod medzi základmi nie cez OTA so zachovaním údajov. Postup: `adb reboot sideload`, `adb sideload`
   balíka 0.6.0-dev, v recovery vymazať údaje, reštart.
   **14. 11. dopoludnia:** sideload v starom recovery zlyhal (`kPostInstallMountError`); `aktualizovat --do-recovery`
   + vymazanie údajov v recovery nového slotu: 0.6.0-dev ukáže logo Google, animáciu LECH OS ~2 min a vráti sa do
   0.5.9-dev (tá pri návrate vymaže /data aj /metadata – žiadne stopy; adb sa v novom systéme neohlási, pstore
   prázdny). Ďalší krok: zostava so záznamom štartu na oddiel persist (`init.lech-bootlog.rc`, len userdebug),
   po pokuse prečítať z 0.5.9: `adb shell su root cat /mnt/vendor/persist/lech-bootlog.txt`. V recovery je nápis
   „GrapheneOS Recovery“ – premenovať.
   **14. 11. popoludní:** záznam na persist nevznikol ani raz (3 pokusy). „Holá“ zostava (`LECH_BARE=true`: len
   základ + kľúče LECH OS) tiež nenaštartuje → chyba nie je v doplnkoch LECH OS. Zavádzač: `slot-unbootable:a:yes`,
   `retry-count:a:2`, červená obrazovka – slot odmietnutý, nie obyčajný pád. Firmvér sedí (android-info: bootloader
   ripcurrentpro-17.0-15819938, baseband g5400c-260604-260807-B-16035863 = v telefóne). Ďalší krok: ladiť
   s **odomknutým bootloaderom** (`11-pixel.sh odomknut`, `gos.sh 11-pixel.sh nahrat-uplne`) – bez návratu do starého
   slotu, ktorý maže stopy; potom znova zamknúť (`zamknut`).
   **14. 11. 14:10:** bootloader **odomknutý**; `gos.sh 11-pixel.sh nahrat-uplne` nahral omylom obrazy starej línie
   (cesta `../pixel-uplne` bola v skripte napevno) → telefón beží 0.5.9-dev v slote _b, stav orange. Opravené
   (`wslpath -w`), nahrať znova.
   **14. 11. 14:29 – základ GrapheneOS beží v telefóne:** holá zostava 0.6.0-dev (`LECH_BARE=true`), CP3A.261005.005,
   slot _b, orange (odomknutý), `sys.boot_completed=1`, `app.grapheneos.gmscompat.config` prítomný. Po `nahrat-uplne`
   ostal telefón najprv vo Fastboot Mode („Enter reason: BL1 requested“; mazanie userdata vo fastbootd zlyhá „DCK
   wipe failed“, zmaže sa len metadata) – naštartoval až po kroku v recovery. Prečo zlyhávala cesta cez OTA so
   zamknutým bootloaderom, nie je zistené (kandidáti: prechod medzi základmi cez OTA, overenie pri zamknutom
   bootloaderi) – overiť neskôr OTA v rámci novej línie a po zamknutí. Záznam na persist nevznikol ani pri úspešnom
   štarte – služba `lech-bootlog` nefunguje, opraviť alebo odstrániť. V holej zostave chýba ikona Nastavení
   (Launcher3 0002 ju skrýva, LechNastavenia nie sú). Ďalej: plná zostava LECH OS (bez `LECH_BARE`) cez `nahrat-uplne`.
   **14. 11. 16:31 – plná zostava LECH OS 0.6.1-dev na GrapheneOS beží v telefóne** (`nahrat-uplne --bez-mazania`,
   bootloader odomknutý, slot _b): naše ikony a aplikácie, Mapy, Obchod (F-Droid), „Build number
   LECH-OS-0.6.1-dev-userdebug“. **Telefón: 0.6.1-dev; ďalšia zostava 0.6.2-dev.** Treba upratať (z fotky zoznamu
   aplikácií): dvojice Calculator (GrapheneOS + LECH), Camera (GrapheneOS + LECH), Messaging (GrapheneOS) + SMS
   (LECH), App Store (GrapheneOS) + Obchod aplikácií; aplikácie Auditor a Info; značka GrapheneOS v recovery,
   fastbootd, sprievodcovi a inde; jazyk bol anglický (údaje z holej zostavy) – overiť slovenčinu a predvolené
   aplikácie po čistom štarte. Potom: zamknúť bootloader kľúčom LECH OS, overiť OTA v novej línii, zóna Google + Fio.
   **Upratovanie pripravené pre 0.6.2-dev (14. 11., neskúšané):** `overrides` odstránia Camera, Messaging,
   ExactCalculator, Auditor a InfoApp základu; App Store základu skrytý na ploche (ostáva pre zónu Google, rozhodnutie
   vlastníka); recovery a fastbootd premenované (`patches-gos/bootable/recovery` 0001); úvodný sprievodca s názvom,
   logom LECH OS a po slovensky (`patches-gos/packages/apps/SetupWizard2` 0001; odkaz grapheneos.org/UBL pri
   odomknutom bootloaderi ostal). **0.6.2-dev v telefóne (14. 11. večer):** sprievodca po slovensky, ale záverečná
   obrazovka mala veľké logo GrapheneOS – opravené pre **0.6.3-dev** (záplata odstráni vektorovú ikonu základu, logo
   LECH OS dostane jej meno, platí pre všetky obrazovky). Ďalšie nálezy vlastníka v 0.6.2-dev: App Store základu na
   ploche a diera v docku (predvolená plocha → `Launcher3` 0003 s pevnými aplikáciami LECH OS, aktivity overené
   v telefóne); **chýbajú tri navigačné tlačidlá** (v telefóne zapnuté prekrytie `navbar.gestural`,
   `navigation_mode=2`, `ro.boot.vendor.overlay.theme` prázdne – zistiť, kde ho základ zapína, a predvoliť
   `navbar.threebutton`); „Kontakty nesedia“ – neupresnené (APP_CONTACTS → `lech.os.kontakty`); texty „F-Droid“ vnútri
   Obchodu ostávajú (vlastník súhlasí). **Pripravené pre 0.6.3-dev (neskúšané):** tri tlačidlá predvolene
   (`ro.boot.vendor.overlay.theme=…navbar.threebutton` v `lech_tokay.mk`; v telefóne „Default overlays: …gestural“);
   „Kontakty nesedia“ = ikona Telefón na ploche otvárala Dialer základu namiesto LECH Telefónu → dock v `Launcher3`
   0003 má pevne `lech.os.kontakty/.PhoneActivity`.
   **0.6.3-dev v telefóne (14. 11. 19:00, čistá inštalácia):** tri tlačidlá fungujú (po `patches-gos/build/make`
   0001), sprievodca „Vitajte v LECH OS“ po slovensky, dvojice aplikácií preč, vlastné aplikácie sa otvárajú správne.
   Plocha ešte zlá: launcher základu berie mriežky z `res-stock` (mriežka „medium“, `launcher_4_by_6.db`), nie
   z `res/xml` – `Launcher3` 0003 prepísaná na `res-stock/xml/default_workspace_4x6.xml` pre **0.6.4-dev**. Pozor:
   `Launcher3` 0001 (4 stĺpce, ikony 66 dp) mení `res/xml/device_profiles.xml`, ktorý sa na Pixeli nepoužíva –
   veľkosť ikon upraviť v `res-stock`, ak ju vlastník bude chcieť. App Store základu ostáva v Nastavenia → Aplikácie
   (návrh: premenovať na neutrálny názov).
   **Obrazovka hovoru (nález vlastníka 14. 11.):** na novom základe je Dialer GrapheneOS – plochá modrá obrazovka
   hovoru, nepreložené „Record call“; v 0.5.x bola obrazovka hovoru z AOSP Dialera (vlastník: „pekné pozadie“).
   LECH OS vlastnú obrazovku hovoru nemá (LechKontakty nemá InCallService). Úloha: vzhľad obrazovky hovoru v štýle
   LECH OS (prekrytie farieb/pozadia Dialera alebo vlastná obrazovka) a preklad „Record call“.
   **Google Play pre zákazníka (rozhodnutie vlastníka 14. 11.):** Aurora Store sa NEpredinštaluje; v LECH
   Nastaveniach stránka „Aplikácie z Google Play“ (`GooglePlayActivity`, zobrazí sa len keď je v systéme App Store
   základu): tlačidlo „Zapnúť zónu Google“ otvorí v App Store základu stránku Google Play services
   (`ACTION_SHOW_APP_INFO`, inak hlavnú obrazovku, inak hlásenie) + neutrálna informácia o aplikáciách tretích strán
   (menuje Aurora Store; text dať pozrieť právnikovi). Pre **0.6.5-dev**, neskompilované ani neskúšané. Neskôr:
   rovnaká zmienka v sprievodcovi, Android Auto (prepínače), skúška Fio. Android Auto: vlastník má v aute vlastné
   aplikácie mimo Play (režim pre vývojárov Android Auto) – overiť pri skúške.
   **0.6.4-dev v telefóne (14. 11. 20:20):** App Store základu už na ploche nie je (vlastník); v Nastavenia →
   Aplikácie sa od 0.6.5-dev volá „Zóna Google“ (`frameworks/base` 0011). Fotka plochy zatiaľ neprišla – rozloženie
   (Správy, Obchod, Galéria, Mapy, Nastavenia) potvrdiť.
   **Dávka pre 0.6.5-dev (pripravené 14. 11. večer, neskúšané):** stránka „Aplikácie z Google Play“; názov „Zóna
   Google“; `packages/apps/Dialer` 0001 (obrazovka hovoru nad tapetou – základ mal `windowShowWallpaper=false`,
   farby prechodu rovnaké; preklad nahrávania hovorov); odstránená nefunkčná služba `lech-bootlog`. Ikony plochy:
   mriežka „medium“ základu má už 4 stĺpce a ikony 66 dp – netreba meniť. Odložené: zmienka o Google Play
   v sprievodcovi (vyžaduje novú obrazovku), Android Auto, skúška Fio.
   **Telefón: 0.6.5-dev (14. 11. 21:20, `nahrat-uplne --bez-mazania`, zostava 30 min, všetky záplaty sadli);
   ďalšia zostava 0.6.6-dev.** V telefóne overiť: obrazovka hovoru, „Nahrať hovor“, stránka „Aplikácie z Google
   Play“ a tlačidlo zóny Google, potom Fio.
   **0.6.5-dev v telefóne – nálezy:** tapeta za hovorom presvitá a „Nahrať hovor“ je preložené, ale farba prechodu
   závisí od kontaktu (ružová pri neznámom čísle) → `Dialer` 0002: pevný tmavý prechod LECH OS (pre 0.6.6-dev).
   Položka „Aplikácie z Google Play“ sa v LECH Nastaveniach nezobrazila – príčina nezistená (overiť
   `am start -n lech.os.nastavenia/.GooglePlayActivity` a `pm list packages app.grapheneos.apps`).
   Overené: stránka existuje a otvorí sa (`am start`), App Store je nainštalovaný, názov „Zóna Google“
   v Nastavenia → Aplikácie funguje; riadok v zozname LECH Nastavení vlastník nenašiel → podmienka odstránená, riadok
   sa zobrazuje vždy (0.6.6-dev). Drobnosť: Obchod aplikácií má v zozname systému ikonu F-Droid, nie našu.
   **ZÓNA GOOGLE FUNGUJE (14. 11. 2026 ~21:55, 0.6.5-dev):** tlačidlo „Zapnúť zónu Google“ otvorilo App Store
   základu (celý zoznam, nie stránku Google Play services – `SHOW_APP_INFO` nezabral; v zozname je všade meno
   GrapheneOS → neskôr vlastná inštalačná obrazovka). Vlastník nainštaloval Google Play services (+ GmsCompat Config,
   Play Store), bez účtu Google; Aurora Store z Obchodu aplikácií; **Fio banka (`sk.fio.sb2`) prešla cez obrazovku
   polohy a funguje** – cieľ prechodu na GrapheneOS (ADR-0012) splnený. Ďalej: zamknúť bootloader kľúčom LECH OS
   a overiť OTA v novej línii, meranie súkromia (čaká na vlastníka), Android Auto, vlastná inštalačná obrazovka.
   **Telefón: 0.6.6-dev (14. 11. 22:09, `nahrat-uplne --bez-mazania`, zostava 16 min); ďalšia zostava 0.6.7-dev.**
   **Overené vlastníkom 14. 11. 22:15:** obrazovka hovoru tmavá (prechod LECH OS), Fio funguje aj po aktualizácii,
   riadok „Aplikácie z Google Play“ je v hlavnom zozname LECH Nastavení (vlastník ho hľadal vnútri „Aplikácie“). Chyba v skripte:
   pri bežiacej zostave v inom okne hlási zámok „zostavenie nebeží… kill PID“ (`lech_build_lock_report`) – opraviť.
   **BOOTLOADER ZAMKNUTÝ kľúčom LECH OS (14. 11. 22:16, `gos.sh 11-pixel.sh zamknut`, odtlačok 95318521…f4fb)
   a 0.6.6-dev so zamknutým bootloaderom NAŠTARTOVAL** (fotka rýchlych nastavení 22:21) – zamknutý štart nového
   základu teda funguje; ranné zlyhanie bolo v ceste cez OTA zo starej línie. Zostáva overiť OTA v rámci novej línie
   (0.6.6 → 0.6.7). Údaje vymazané: zónu Google, Aurora a Fio nainštalovať znova.
   Nález: rýchle nastavenia sú olivovozelené – systém odvodzuje farby z tapety (SystemUI `ThemeOverlayController`,
   farba z tapety); vlastník: „tak to nemá byť“ → určiť pevnú farebnú tému LECH OS (zistiť, akú chce).
   Rozhodnutie vlastníka: predvolená **neutrálna čiernobiela** téma, kto chce, zmení si ju. Pripravené pre
   0.6.7-dev: prekrytie `theming_defaults` = `*|MONOCHROMATIC|#808080` (`vendor/lech/overlay/frameworks-res`); platí
   len pri prvom štarte (sprievodca), neskúšané. Plocha podľa plánu potvrdená fotkou (22:25).
   **OTA 0.6.6 → 0.6.7 (14. 11. 22:57) odmietnutá skriptom „balík nie je novší“:** envsetup.sh základu berie
   BUILD_DATETIME z `out/build_date.txt` predošlej zostavy → všetky zostavy mali rovnaký dátum. Opravené
   v `05-zostav-aosp.sh` (vlastný BUILD_DATETIME pre každú zostavu); zostaviť znova ako 0.6.7-dev a aktualizovať.
   **Zoznam opráv z testovania vlastníka (15. 11. ráno, 0.6.6-dev zamknutý):**
   (a) upozornenia systému sú podpísané „GrapheneOS“ (napr. „Ladenie cez USB je zapnuté“) – názov systému
   v `frameworks/base` (android:string/android_system_label alebo ekvivalent základu) → „LECH OS“; prejsť všetky
   výskyty mena GrapheneOS v textoch základu;
   (b) Obchod aplikácií má v systémových obrazovkách (Inštalácia neznámych aplikácií, Všetky aplikácie) ikonu F-Droid
   – ikona z `lech.os.ikony` sa berie len na ploche (`frameworks/libs/systemui` 0002) a v `LechAppNames` len pre
   Vanadium; rozšíriť `frameworks/base` 0010 na balíky z `ICON_PACKAGE_APPS`;
   (c) nepreložené „Allow access to Android/obb folder…“ (text základu) – doplniť slovenčinu;
   (d) po zamknutí alebo nečinnosti telefónu port USB nepustí adb („Telefón sa cez adb neozval“) – pre vývojové
   zostavy predvoliť povolený port USB; (e) čiernobiela téma zvolená ručne funguje (tmavý motív na fotkách).
   (f) aktualizátor základu (`Updater`, `app.seamlessupdate.client`, server releases.grapheneos.org) nebol
   vypnutý – od 0.6.9-dev ho odstraňuje `overrides` v LechNastavenia; v telefóne overiť
   `pm list packages app.seamlessupdate.client`. Aktualizácia GrapheneOS by sa nenainštalovala (iné podpisové kľúče),
   ale telefón sa na server pýta.
   (g) v rýchlych nastaveniach je text „17 (CP3A.261005.005…)“ – verzia Androidu a číslo zostavy, SystemUI ho
   ukazuje pri zapnutých nastaveniach pre vývojárov; nahradiť „LECH OS <verzia>“. Pôvod mena „GrapheneOS“
   v upozorneniach nie je v `core/res` strings (android_system_label = „Systém Android“) – nájsť grepom v `~/gos`.
   Settings: 243 textov základu v `res/values/strings_ext.xml` bez slovenčiny (vrátane obb).
   **Aktualizácie – smer (vlastník 15. 11.):** telefón sa pýta len servera LECH OS; nové vydania GrapheneOS sleduje
   zostavovací počítač/server LECH OS (značky `platform_manifest`), nie telefón. Postup na vydanie: nová značka
   základu → `manifests/grapheneos-tag` → zostava → skúška → podpis → zverejnenie na serveri LECH OS. Treba neskôr:
   server aktualizácií (dnes `ota_server.py` v0 cez kábel), aktualizátor v telefóne nasmerovaný na server LECH OS
   (upraviť `Updater` základu alebo vlastný), automatické sledovanie vydaní základu, overovanie podpisov značiek.
   **Pripravené pre 0.6.9-dev (15. 11., neskúšané):** `frameworks/base` 0012 – (a) štítok systému „LECH OS“
   (`core/res/AndroidManifest.xml` mal `android:label="GrapheneOS"`), (b) ikony LECH OS pre F-Droid a Organic Maps
   v systéme; (f) bez aktualizátora základu; čiernobiela téma. (d) netreba: v ladiacich zostavách je port USB
   predvolene povolený (`UsbPortSecurity`, `Build.IS_DEBUGGABLE`) – adb sa neozval, lebo po zamknutí bootloadera
   boli vymazané údaje a ladenie vypnuté. Ostáva: (c) preklad 243 textov Settings, (g) text zostavy v rýchlych
   nastaveniach (grep nič nenašiel). Server aktualizácií: OneDrive nevhodný; balík ~1,65 GB na vydanie a model. Vlastník má
   vlastný server so SSH (~40 GB, neskôr rozšíri) – použiť ho na prvý server aktualizácií (HTTPS, statické súbory
   + `aktualizacie.json`); prístupové údaje nikdy do repozitára ani do správ.
   Server: IONOS, Ubuntu, prihlásenie kľúčom SSH; vlastník má účet Cloudflare a wrangler na druhom PC (možnosť:
   doména a HTTPS cez Cloudflare pred serverom, alebo úložisko R2 pre balíky) – rozhodnúť pri stavbe servera.
   Zostava 0.6.8-dev je hotová (BUILD_DATETIME vlastný), OTA 0.6.6 → 0.6.8 čaká na pripojený odomknutý telefón.
   **OTA SO ZAMKNUTÝM BOOTLOADEROM FUNGUJE (15. 11. 2026 07:45): 0.6.6-dev → 0.6.8-dev cez
   `gos.sh 11-pixel.sh aktualizovat`, telefón naštartoval novú verziu, údaje ostali.** (0.6.7-dev odmietnutá:
   rovnaký dátum zostavy; vlastný BUILD_DATETIME sa do systému zapíše až so zmenou verzie.)
   **Telefón: LECH OS 0.6.8-dev, zamknutý kľúčom LECH OS; ďalšia zostava 0.6.9-dev** (bez aktualizátora základu,
   čiernobiela téma predvolene; dávka opráv (a)–(d) ešte nepripravená).
   **Telefón: LECH OS 0.6.9-dev (OTA 15. 11. 2026 09:16, 0.6.8 → 0.6.9, slot _a → _b, yellow – zamknutý, kľúč
   LECH OS; všetky štyri kontroly skriptu OK). Ďalšia zostava 0.6.10-dev.** V telefóne overiť: štítok „LECH OS“
   v upozorneniach, ikona Obchodu aplikácií v Nastaveniach, aktualizátor základu preč.
   Overené fotkou 09:17: upozornenia sú podpísané „LECH OS“. Nepreložené upozornenie základu „App restart is
   required / App optimization has completed…“ (`frameworks/base/core/res/res/values/string_ext.xml`) – do dávky
   prekladov spolu s 243 textmi Settings.
   **Pripravené pre 0.6.10-dev (15. 11., neskúšané):** preklady – `packages/apps/Settings` 0001 (231 textov),
   `frameworks/base` 0013 (21 hlásení). Overené 15. 11.: ikona Obchodu v Nastaveniach je naša, aktualizátor základu
   v zozname nie je. Nález: „Zóna Google“ (App Store základu) má v zozname aplikácií ikonu GrapheneOS – treba
   ikonu LECH (vrstvy v `branding/ikony`, potom `ICON_PACKAGE_APPS` a `hasLechIcon` vo `frameworks/base` 0012).
   Hotové pre 0.6.10-dev: ikona `ic_zona` (štít so zámkom, nakreslená skriptom – `branding/ikony/zona`), v balíku
   ikon aj vo `frameworks/base` 0012.
   **Telefón: LECH OS 0.6.10-dev (OTA 15. 11. 2026 11:16, 0.6.9 → 0.6.10, slot _b → _a, yellow, všetky kontroly
   OK). Ďalšia zostava 0.6.11-dev.** Overiť v telefóne: slovenské texty Nastavení a hlásení, ikona „Zóna Google“.
   **Jazyky (otázka vlastníka):** Android je preložený do desiatok jazykov; texty pridané základom GrapheneOS sú
   len anglické (LECH OS k nim pridal slovenčinu); vlastné aplikácie LECH a názvy/úpravy LECH OS majú slovenčinu
   a angličtinu. V inom jazyku sa teda tieto časti ukážu po anglicky – pred predajom do ďalšej krajiny doplniť
   jej jazyk (čeština, nemčina…) do vlastných aplikácií, do tabuliek názvov (`LechAppNames`, plocha) a do textov základu.
   **0.6.10-dev – nálezy:** ikona „Zóna Google“ v zostave nebola (zostava spustená pred jej pushnutím: balík ikon
   v telefóne aj na notebooku ju nemá) – príde s 0.6.11-dev. Vlastník nenašiel APN a výber operátora → v LECH
   Nastaveniach nový riadok „Mobilná sieť“ (`ACTION_NETWORK_OPERATOR_SETTINGS` → `Settings$MobileNetworkActivity`,
   overené v manifeste Settings základu), pre 0.6.11-dev, neskúšané. **Zrušené 15. 11.:** vlastník APN našiel
   (Sieť a internet → SIM karty), riadok „Mobilná sieť“ nechce – odstránený.
   **Nálezy 15. 11. 11:35 (0.6.10-dev):** pri väčšej veľkosti zobrazenia/písma je v LECH Telefóne tlačidlo volania
   pod navigáciou → klávesy číselníka sa prispôsobia dostupnej výške (`LechKontakty/MainActivity.buildDialpadPage`,
   poslucháč rozloženia; 40–76 dp, text úmerne), pre 0.6.11-dev, neskompilované. V náhľade Nastavenia → Veľkosť
   zobrazenia a text sú názvy „PDF Vie…“ a „Vanadium“ (názvy aktivít, nie aplikácie) – drobnosť na neskôr.
   **Android Auto – plán skúšky (vlastník 15. 11.):** používa ho bezdrôtovo → skúšať najprv bezdrôtové povolenia.
   Postup: zóna Google znova (vymazaná zamknutím) → Android Auto z App Store základu → Nastavenia → Aplikácie → Zóna
   Google → Android Auto → povolenia pre bezdrôtové → prístup k upozorneniam → spárovať s autom. Podrobnosti docs/18.
   **Telefón: LECH OS 0.6.11-dev (OTA 15. 11. 2026 13:05, 0.6.10 → 0.6.11, slot _a → _b, yellow, všetky
   kontroly OK). Ďalšia zostava 0.6.12-dev.** **Overené vlastníkom 15. 11.:** ikona „Zóna Google“ (štít) v Nastaveniach,
   tlačidlo volania v číselníku viditeľné aj pri väčšej veľkosti zobrazenia. Ďalej: skúška Android Auto (bezdrôtovo).
   **Android Auto – priebeh 15. 11. 13:14:** zóna Google znova nainštalovaná (Play services, Play Store,
   GmsCompatConfig) a Android Auto 17.9 z App Store základu – nainštalované. Nálezy z fotiek: (1) obrazovka
   „O aplikácii → Exploit protection“ je celá po anglicky a menuje GrapheneOS („…GrapheneOS exploit protections…“)
   – texty sú v inom súbore než `strings_ext.xml` (nájsť: `grep -rl "Exploit protection compatibility mode" ~/gos`);
   (2) App Store základu ukazuje všade „GrapheneOS“ a ponúka aktualizáciu Vanadia zo svojich serverov – prehliadač sa
   teda aktualizuje cez App Store základu (spojenie na servery GrapheneOS; zohľadniť pri meraní súkromia);
   (3) stránka Android Auto odkazuje na „Settings > Apps > Sandboxed Google Play“ (u nás „Zóna Google“).
   **Android Auto 15. 11. ~13:40:** v aute sa nepripojilo – vlastník nenašiel prepínač bezdrôtových povolení.
   Obrazovka nastavení: `app.grapheneos.gmscompat/.MainActivity` (akcia `app.grapheneos.gmscompat.SETTINGS_LINK`,
   overené v manifeste GmsCompat) → Android Auto → „Allow permissions for wireless Android Auto“. Do stránky
   „Aplikácie z Google Play“ pridané tlačidlo „Nastavenia zóny“ (0.6.12-dev, neskúšané).
   Oprava 15. 11. 13:35: tá obrazovka vyžaduje oprávnenie `app.grapheneos.gmscompat.SHOW_UI`
   (signature|privileged) – z adb shell ani z LECH Nastavení sa priamo neotvorí. Otvára ju položka „Zóna Google
   (Google Play v izolácii)“ na obrazovke Aplikácie systémových Nastavení
   (`com.android.settings/.Settings$AppDashboardActivity`); tlačidlo v 0.6.12-dev preto otvára túto obrazovku.
   Skúška v aute (BYD) 15. 11. 13:58, bezdrôtové povolenia zapnuté, záznam `tools/etapa2/aa-zaznam.sh`:
   Bluetooth aj riadiaci kanál (RFCOMM) sa spojili, verzie protokolu sa dohodli (auto 4.1, telefón 6.1), našla
   sa vhodná Wi-Fi – systém teda nič neblokoval (žiadne odmietnuté povolenie). Zastavilo sa na
   „User does not intend to start projection. Not sending start request.“ (stav AWAITING_START): auto v Android
   Auto ešte nie je známe (prvé pripojenie), čaká sa na spustenie používateľom. Ďalší krok: spustiť Android Auto
   z obrazovky auta, prípadne prvé pripojenie káblom (zapnúť aj káblové povolenia).
   **Android Auto bezdrôtovo FUNGUJE (15. 11. ~14:30, BYD Sealion 7, LECH OS 0.6.11-dev):** prvé pripojenie
   treba spustiť z telefónu – nastavenia Android Auto → „Pripojiť vozidlo“ (auto nemá vlastnú aplikáciu ani
   pripojenie káblom; Bluetooth druhého telefónu vypnúť). Stačia bezdrôtové povolenia v zóne Google. Zostáva
   overiť: aplikácie mimo Play (lech-music) v rozhraní auta. Do stránky „Aplikácie z Google Play“ doplniť tento
   postup.
   Nález 15. 11.: ťuknutie na APK v LECH Súboroch nič neurobilo – aplikácii chýbalo oprávnenie
   `REQUEST_INSTALL_PACKAGES` (inštalátor systému vtedy žiadosť potichu zahodí). Doplnené do manifestu
   (0.6.12-dev, neskúšané). Lech-Music (vlastná aplikácia vlastníka) nainštalovaná cez adb (`pm install`).
   **Dávka 0.6.12-dev (pripravená 15. 11., nezostavená):** tlačidlo „Otvoriť Aplikácie“ a postup Android Auto na
   stránke „Aplikácie z Google Play“; inštalácia APK ťuknutím v LECH Súboroch; slovenské texty nastavení zóny
   Google (`patches-gos/packages/apps/GmsCompat` 0001). Lech-Music sa v aute neukázala/nefungovala (15. 11.,
   príčina nezistená – vlastník skúsi inú aplikáciu).
   Po spustení zostavy 0.6.12-dev pridané (pôjde až do 0.6.13-dev): tlačidlo „Nastavenia Android Auto“ na
   stránke „Aplikácie z Google Play“ (akcia APPLICATION_PREFERENCES pre balík Android Auto; aplikácia nemá ikonu).
   Nález 15. 11. 15:28: úplné systémové nastavenia (`com.android.settings/.Settings`) sa v telefóne nedali
   otvoriť nijako (len cez adb). Do LECH Nastavení pridaná posledná položka „Všetky nastavenia systému“
   (pôjde do 0.6.13-dev).
   Čaká (vlastník 15. 11.): hlavná obrazovka systémových nastavení má ikony základu (farebné dlaždice
   `ic_*_filled` v `res/xml/top_level_settings.xml`), nie ikony LECH OS (`branding/ikony/nastavenia/ic_set_*.png`).
   Výmena = záplata `packages/apps/Settings` (ikony + spôsob kreslenia dlaždice); najprv overiť v zdrojovom kóde.
   **Telefón: LECH OS 0.6.12-dev (OTA 15. 11. 2026 ~15:10, slot _a, yellow; hlásenie skriptu 16:07 „v telefóne
   už beží 0.6.12-dev“). Ďalšia zostava 0.6.13-dev.** V 0.6.12 je: tlačidlo „Otvoriť Aplikácie“ + postup Android
   Auto, inštalácia APK ťuknutím v Súboroch, slovenské nastavenia zóny Google – overiť v telefóne. Druhá zostava
   s tou istou verziou (16:01, po oprave duplicitných textov) sa do telefónu nedostala; jej obsah (položka
   „Všetky nastavenia systému“, tlačidlo „Nastavenia Android Auto“) príde s 0.6.13-dev.
   **Telefón: LECH OS 0.6.13-dev (OTA 15. 11. 2026 16:46, 0.6.12 → 0.6.13, slot _a → _b, yellow, všetky
   kontroly OK). Ďalšia zostava 0.6.14-dev.** Overiť v telefóne: položka „Všetky nastavenia systému“, tlačidlá
   „Otvoriť Aplikácie“ a „Nastavenia Android Auto“ na stránke „Aplikácie z Google Play“, inštalácia APK ťuknutím
   v Súboroch, slovenská obrazovka „Zóna Google“. Čaká: ikony LECH OS na hlavnej obrazovke systémových nastavení,
   aplikácia mimo Play v Android Auto.
   Overené vlastníkom 15. 11. ~17:00 (0.6.13-dev): všetkých päť bodov ide (Všetky nastavenia systému, obe
   tlačidlá, slovenská Zóna Google, inštalácia APK ťuknutím). Pripravené pre 0.6.14-dev (neskúšané):
   `patches-gos/packages/apps/Settings` 0002 – ikony LECH OS na hlavnej obrazovke systémových nastavení
   (dlaždice `ic_homepage_*.xml` ukazujú `lech_set_*.png`; podpora, dohľad a režim hubu ostávajú pôvodné).
   **Telefón: LECH OS 0.6.14-dev (OTA 15. 11. 2026 17:45, 0.6.13 → 0.6.14, slot _b → _a, yellow, všetky
   kontroly OK). Ďalšia zostava 0.6.15-dev.** V 0.6.14 je navyše záplata Settings 0002 (ikony LECH OS na hlavnej
   obrazovke systémových nastavení) – čaká na fotku od vlastníka.
   Overené fotkami vlastníka 15. 11. 17:47 (0.6.14-dev): ikony LECH OS na hlavnej obrazovke systémových
   nastavení sú ostré a neorezané; položka „Všetky nastavenia systému“ v LECH Nastaveniach funguje. Otázka
   vlastníka: či nie je nastavení priveľa (LECH Nastavenia a systémové nastavenia majú rovnaký zoznam).
   Rozhodnutie vlastníka 15. 11.: položka „Všetky nastavenia systému“ len pre vývojárov – zobrazí sa, len keď
   sú zapnuté možnosti pre vývojárov (`Settings.Global.DEVELOPMENT_SETTINGS_ENABLED`). Pripravené pre 0.6.15-dev,
   neskúšané. Android Auto a inštalácia APK ťuknutím: vlastník považuje za hotové.
   Nález vlastníka 15. 11. 17:54: zoznam App Store základu („Zóna Google“) je po anglicky, všade vydavateľ
   „GrapheneOS“ a ponúka aj Auditor, Info, Camera, Accrescent, Markup. Overené: je to hotový balík
   (`external/AppStore`, `android_app_import`, podpísaný kľúčom GrapheneOS) – záplatou sa zmeniť nedá. Riešenie:
   zostaviť obchod z jeho otvoreného zdrojového kódu pod LECH OS (názov, slovenčina, len položky Google) –
   rozsah neoverený, súvisí so serverom aktualizácií.
   Rozhodnutie vlastníka 15. 11. ~18:00: obchod základu (App Store / „Zóna Google“) nechať tak, ide sa na
   dôležitejšie. **Dávka 0.6.15-dev (pripravená, neskúšaná):** položka „Všetky nastavenia systému“ len pre
   vývojárov; Settings 0003 (ochrana aplikácie po slovensky, bez mena GrapheneOS); frameworks/base 0014 (názvy
   LECH OS v náhľade veľkosti zobrazenia). Vynechané: text „17 (CP3A…)“ v rýchlych nastaveniach – miesto
   v SystemUI nenájdené (hľadať `bugreport_status` v `~/gos/frameworks/base/packages/SystemUI`).
   Vlastník 15. 11. ~18:40: Lech-Music v3.9 nešla ani mimo Android Auto (chyba aplikácie, nie systému); iná
   aplikácia mimo Play nainštalovaná a ide, skúška v aute neskôr. **Poradie určené vlastníkom:** server
   aktualizácií až nakoniec; meranie súkromia neskôr, deň oznámi vlastník (nepripomínať). Teraz drobnosti
   viditeľné zákazníkom (text zostavy v rýchlych nastaveniach, úvodný sprievodca, hlásenie pri zamknutej
   zostave), potom kontakty .vcf, QR vo fotoaparáte, ďalšie jazyky.
   Pre 0.6.16-dev pripravené (neskúšané): frameworks/base 0015 – text zostavy v rýchlych nastaveniach
   (`BuildNumberInteractor.kt`, zobrazuje sa len pri zapnutých možnostiach pre vývojárov) = „LECH OS <verzia>“.
   Pre 0.6.16-dev pripravené 15. 11. večer (neskompilované na telefón, neskúšané): **import a export kontaktov
   do súboru .vcf** v LECH Kontaktoch (ponuka ⋮ na karte Kontakty; `Vcf.java`, `VcfFormat.java` – čítanie
   vCard 2.1/3.0/4.0 vrátane quoted-printable, zápis vCard 3.0; formát otestovaný na počítači, časť pre Android
   nie); opravené hlásenie zámku zostavenia (`lech_build_lock_report`). Zmienka o Google Play v úvodnom
   sprievodcovi ostáva odložená (vyžaduje novú obrazovku sprievodcu, dá sa overiť len po vymazaní telefónu).
   15. 11. 18:54: aktualizácia na 0.6.15-dev zlyhala pri 10 % (vlastník popri nej prenášal cez USB iné údaje);
   telefón ostal na 0.6.14-dev, balík 0.6.15 je hotový. Nález z fotky upozornení: hlavička „GmsCompat“ –
   názov aplikácie zmenený na „Zóna Google“ (záplata GmsCompat 0001 doplnená, pre 0.6.16-dev).
   Fotka 15. 11. 19:03: náhľad veľkosti zobrazenia stále „App Store“, „Vanadium“ (nejasné, či už na 0.6.15).
   Záplata 0014 nepokrývala prvú vetvu `ResolveInfo.loadLabel` (resolvePackageName) → doplnené záplatou 0016
   (pre 0.6.16-dev, neskúšané). V náhľade je aj Aurora Store a Obchod Play – to sú aplikácie nainštalované
   vlastníkom, nie súčasť systému.
   **Telefón: LECH OS 0.6.15-dev (OTA 15. 11. 2026 19:10, 0.6.14 → 0.6.15, slot _a → _b, yellow, všetky
   kontroly OK; druhý pokus, pri prvom bol zapnutý iný prenos cez USB). Ďalšia zostava 0.6.16-dev** (kontakty
   .vcf, text zostavy v rýchlych nastaveniach, „Zóna Google“ v upozorneniach, frameworks/base 0016, hlásenie
   zámku). Fotka náhľadu z 19:03 bola ešte z 0.6.14.
   **Telefón: LECH OS 0.6.16-dev (OTA 15. 11. 2026 20:13, 0.6.15 → 0.6.16, slot _b → _a, yellow, všetky
   kontroly OK). Ďalšia zostava 0.6.17-dev.** Čaká na overenie vlastníkom: import/export kontaktov .vcf, názvy
   v náhľade veľkosti zobrazenia, ochrana aplikácie po slovensky, „LECH OS <verzia>“ v rýchlych nastaveniach,
   „Zóna Google“ v hlavičke upozornení, QR vo fotoaparáte.
   Overené vlastníkom 15. 11. ~20:20 (0.6.16-dev): QR kódy vo Fotoaparáte fungujú. Nález: dlaždica „Skener
   QR kódov“ v rýchlych nastaveniach je sivá – `config_defaultQrCodeComponent` základu ukazuje na jeho
   fotoaparát (`app.grapheneos.camera/…QrTile`), ktorý nahrádzame. Prekrytie nastavené na
   `lech.os.fotoaparat/.CameraActivity` (pre 0.6.17-dev, neskúšané).
   Overené vlastníkom 15. 11. ~20:30 (0.6.16-dev): export kontaktov do .vcf funguje (s prázdnym zoznamom
   hlásil 0, po pridaní kontaktu ide). Import a zvyšné body (náhľad veľkosti zobrazenia, rýchle nastavenia,
   hlavička upozornení) ešte nepotvrdené.
   Overené vlastníkom 15. 11. ~20:40 (0.6.16-dev): text „LECH OS <verzia>“ v rýchlych nastaveniach je správne;
   fotoaparát číta QR; dlaždica QR v rýchlych nastaveniach nereaguje (oprava je v 0.6.17-dev). Nepotvrdené:
   import .vcf, názvy v náhľade veľkosti zobrazenia, hlavička „Zóna Google“ v upozorneniach.
   **Dávka 0.6.17-dev (pripravená 15. 11. 20:50, neskúšaná):** dlaždica QR → LECH Fotoaparát; Settings 0004
   (23 zvyšných textov základu po slovensky). Kontrola: v Settings už nechýba žiadny preložiteľný text okrem
   prázdnych zástupných (`strings_google.xml`, comfort filters).
   Overené vlastníkom 15. 11. ~21:00 (0.6.16-dev): náhľad veľkosti zobrazenia už neukazuje „App Store“ ani
   „Vanadium“ (frameworks/base 0014 + 0016); hlavička upozornení je „Zóna Google“. Z dávky 0.6.16 ostáva
   nepotvrdený len import .vcf.
   **Telefón: LECH OS 0.6.17-dev (OTA 15. 11. 2026 21:04, 0.6.16 → 0.6.17, slot _a → _b, yellow, všetky
   kontroly OK; zostava začala 20:22). Ďalšia zostava 0.6.18-dev.** V 0.6.17 je dlaždica QR → LECH Fotoaparát
   (overiť). Settings 0004 (zvyšné preklady) bola pushnutá 20:20:39, zostava začala 20:22 → mala by byť
   v 0.6.17 (overiť: Nastavenia → Sieť → preferovaný typ siete „Len LTE“).
   Overené vlastníkom 15. 11. ~21:10 (0.6.17-dev): dlaždica QR otvára Fotoaparát, import kontaktov z .vcf
   funguje. Dávky 0.6.12–0.6.17 sú tým overené celé (okrem zvyšných prekladov Settings 0004 – nepotvrdené).
   Pre 0.6.18-dev pripravené (neskúšané): SetupWizard2 0002 – zmienka o zóne Google na záverečnej obrazovke
   sprievodcu (bez novej obrazovky). Návrh ďalšieho kroku: zostava 0.6.18 a potom **skúška „nový zákazník“**
   (výrobné nastavenia): sprievodca, čiernobiely motív, plocha, zóna Google od nuly.
   **Telefón: LECH OS 0.6.18-dev (OTA 15. 11. 2026 21:56, 0.6.17 → 0.6.18, slot _b → _a, yellow, všetky
   kontroly OK; zostava začala 21:15). Ďalšia zostava 0.6.19-dev.** Obsahuje SetupWizard2 0002 (pushnuté
   pred začiatkom zostavy – čas pozri git log). Ďalší krok: skúška „nový zákazník“ (výrobné nastavenia), keď
   vlastník povie.
   **Výrobné nastavenia 15. 11. ~22:10 (0.6.18-dev)** – skúška „nový zákazník“ (fotky sprievodcu zatiaľ
   neprišli). Nález: eSIM sa nedá pridať – na obrazovke SIM karty chýba „Pridať SIM“, hoci prepínač „Podpora
   eSIM“ je zapnutý. Príčina: `vendor/lech/config/sysconfig/lech-no-esim.xml` (zo starej línie AOSP, kde boli
   aplikácie eSIM Googlu vynechané) vyhlasuje funkciu za nedostupnú aj na novom základe. Oprava pre
   **0.6.19-dev** (neskúšaná): súbor sa na základe GrapheneOS už nekopíruje. **Do auditu súkromia:** zmerať, kam
   sa aplikácie eSIM pripájajú pri zapnutom prepínači (na starej línii: lpa.live.esimdiscovery.com, lpa.ds.gsma.com).
   **Telefón: LECH OS 0.6.19-dev (OTA dobehla v noci 15./16. 11. 2026, 0.6.18 → 0.6.19, slot _a → _b, yellow,
   všetky kontroly OK; zostava začala 15. 11. 22:19). Ďalšia zostava 0.6.20-dev.** Obsahuje opravu eSIM
   (pushnutá 22:18, tesne pred začiatkom zostavy – overiť, či je na obrazovke SIM karty „Pridať SIM“). Čaká na
   vlastníka: pridanie eSIM, správanie po vypnutí „Podpora eSIM“, výsledok skúšky „nový zákazník“ (sprievodca,
   čiernobiely motív, tri tlačidlá).
   Vlastník 16. 11. ráno (0.6.19-dev): „áno, všetko je ok“ na otázky o eSIM a o skúške „nový zákazník“
   (sprievodca s textom o zóne Google, čiernobiele rýchle nastavenia, tri tlačidlá). Podrobnosti k eSIM
   (pridanie profilu, správanie po vypnutí „Podpora eSIM“) vlastník nerozpísal – pri audite súkromia overiť.
   **Čeština (16. 11., pripravené pre 0.6.20-dev, neskúšané, nezostavené):** `values-cs` pre všetkých 10
   aplikácií LECH OS (730 textov) a české náprotivky všetkých slovenských textov v záplatách základu
   (Settings 323, zóna Google 127, sprievodca 54, hlásenia systému 21, nahrávanie hovorov 20, klávesnica 6,
   názvy aplikácií v systéme a na ploche). Preklad je strojový (Claude), bez kontroly rodeným hovoriacim –
   pred predajom v ČR dať prečítať. Chýba: český slovník klávesnice (dnes sa sťahuje len `main_sk.dict`),
   názvy v `tools/etapa2/ikony_prekrytia.py` a priečinky plochy (Launcher3 0003) sú stále slovensky/anglicky.
   **Telefón: LECH OS 0.6.20-dev (OTA 16. 11. 2026 10:00, 0.6.19 → 0.6.20, slot _b → _a, yellow, všetky
   kontroly OK; zostava začala 07:46, po pushnutí češtiny 07:42 – všetkých 7 českých záplat sadlo a zostava
   prešla). Ďalšia zostava 0.6.21-dev.** Čaká na vlastníka: skúška češtiny (Systém → Jazyky). Stará línia:
   vlastník chce odložiť len 0.5.9 (`C:\lech\archiv-0.5.9` → OneDrive), potom zmazať `~/aosp`; kľúče
   `~/lech-keys` do OneDrive nie – zálohu na šifrovaný USB treba ešte urobiť.
   **16. 11. ~10:15: vlastník rozhodol spustiť 24 h meranie súkromia na novom základe** (0.6.20-dev). Postup:
   `tools/etapa2/gos.sh 13-meranie-mimo.sh pripravit` → prístupový bod notebooku → krátky kontrolný test →
   SIM von, výrobné nastavenia, len Wi-Fi notebooku, zóna Google a „Podpora eSIM“ vypnuté, 24 h → `stop.ps1` →
   `gos.sh 13-meranie-mimo.sh vyhodnotit`. Očakávanie: nebude to 0 – základ sa predvolene pripája na servery
   GrapheneOS (kontrola pripojenia, čas, PSDS, kľúče, zoznamy certifikátov, obchod); cieľom je zoznam spojení.
   16. 11. 10:13: telefón cez prístupový bod notebooku nemal internet, hoci služby zdieľania bežali – pomohlo
   `wsl --shutdown` (bežiace Ubuntu a prístupový bod si prekážajú). **Pred meraním vždy `wsl --shutdown`**,
   Ubuntu otvoriť až na vyhodnotenie po `stop.ps1`.
   16. 11. ~10:25: meranie cez prístupový bod notebooku sa nepodarilo – telefón dostal adresu
   (192.168.137.213, ping OK, preposielanie zapnuté), ale internet cez notebook nešiel ani po reštarte
   (`http://1.1.1.1` sa nenačítalo); potom Windows spadol a zamrzol pri prihlásení (podobne ako 8. 11.).
   Príčina neznáma (test s druhým telefónom sa nestihol). **Náhradný postup:** záznam v telefóne samotnom
   (`gos.sh 11-pixel.sh audit --minuty 1440`, tcpdump beží v telefóne aj bez notebooku, potom `--dokoncit`) –
   stačí na zoznam spojení nového základu; meranie mimo telefónu zopakovať neskôr na spoľahlivejšom zariadení
   (samostatný smerovač), nie na pracovnom notebooku.
   **24 h záznam v telefóne beží od 16. 11. 2026 10:34** (`gos.sh 11-pixel.sh audit --minuty 1440`, LECH OS
   0.6.20-dev, domáca Wi-Fi; koniec 17. 11. ~10:34). Telefón nereštartovať, nič v ňom nespúšťať. Po skončení
   (alebo po prerušení spojenia): `gos.sh 11-pixel.sh audit --dokoncit`. Stav telefónu pri meraní (SIM, zóna
   Google, Podpora eSIM) – doplniť podľa vlastníka. Možná príčina nefunkčného prístupového bodu: firewall ESET
   na notebooku (neoverené).
   **Výsledok 24 h záznamu v telefóne (16. 11. 10:34 – 17. 11. 13:55, 0.6.20-dev, domáca Wi-Fi; správa
   `~/lech-work-gos/pixel/audit-20261116-103443/sprava.md`, kópia `C:\lech\pixel\audit-20261116-103443.md`):**
   cieľov 7, domén 3, neznámych 10 (zoznam povolených je ešte zo starej línie). Domény:
   `connectivitycheck.grapheneos.network` (DNS, HTTP, TLS; 5×, prvý raz po 18 170 s),
   `time.grapheneos.org` (DNS, TLS; 2×, po 61 394 s), `epdg.epc.mnc003.mcc231.pub.3gppnetwork.org` (len DNS, 1×,
   po 50 584 s – hľadanie brány volania cez Wi-Fi operátora 231 03, teda SIM bola v telefóne). Žiadna doména
   Googlu. Celú správu (ciele bez mena, UID) ešte treba vidieť; stav telefónu pri meraní vlastník nepotvrdil.
   **Vyhodnotenie (17. 11., audit/README.md, 17. meranie):** v 18,2 h zázname žiadny Google; servery GrapheneOS
   (kontrola pripojenia 5×, čas 2×); operátor SIM (IMS, tunel volania cez Wi-Fi). Záznam skončil po 18,2 h –
   asi automatický reštart po 18 h. Denník DNS po reštarte ukazuje dopyty, ktoré v zázname nie sú:
   `com.google.android.euicc` `l***` 2× (aplikácia eSIM od Googlu) a gps/systém `s***` (asi SUPL). Ďalej: krátky
   audit so zachytením pripojenia k sieti, rozhodnutie o predvolenom stave „Podpora eSIM“.
   17. 11. 14:05 krátky audit pri pripojení k sieti: `connectivitycheck.grapheneos.network`,
   `supl.grapheneos.org`, `gstatic.grapheneos.org`, ePDG operátora – žiadny Google, žiadny dopyt aplikácie eSIM.
   Otvorené: čo robí `com.google.android.euicc` (dopyty `l***` 17. 11. 08:09), kto zapol „Podpora eSIM“,
   účel `gstatic.grapheneos.org`, zoznam povolených spojení pre nový základ.
   Vlastník 17. 11.: „Podporu eSIM“ zapol sám ešte pred meraním – dopyty aplikácie eSIM od Googlu sú teda
   dôsledok jeho voľby, nie predvolený stav (predvolený stav prepínača overiť pri najbližšej obnove). Pridaný
   zoznam známych spojení nového základu `spec/povolene-spojenia-gos.txt` (servery GrapheneOS, operátor SIM);
   audit ho použije pri `gos.sh`. Ostáva zmerať, kam sa pripája `com.google.android.euicc` pri zapnutej
   podpore (dlhší záznam, nie súrne), a meranie mimo telefónu.
   28. 11.: otázka vlastníka na Pixel 11 Pro 1 TB. Podľa webu (neoficiálne zdroje, november 2026) základ
   GrapheneOS Pixel 11 zatiaľ oficiálne nepodporuje (chýbalo označovanie pamäte MTE; podpora sa čaká do konca
   decembra 2026) – LECH OS naň teda dnes nahrať nevieme. Odomknutie bootloadera na predajných kusoch
   nepotvrdené; verzie viazané na operátora ho nemajú. Pred kúpou overiť na grapheneos.org.
   28. 11.: zámer vlastníka – kupovať telefóny, na ktoré LECH OS vieme nahrať (Pixely podporované základom),
   a predávať ich s prirážkou ~200 € na kus. Pred prvým predajom treba: ostrú zostavu (`user`, nie `userdebug`)
   s ostrými kľúčmi namiesto skúšobných (`~/lech-keys/test`) a ich zálohu, server aktualizácií (dnes len káblom),
   postup nahrania a zamknutia pre nové kusy, právne preverenie (záruka, značky Google/Pixel, šírenie
   ovládačov výrobcu, text o Aurora Store), meranie súkromia zvonku.
   28. 11.: vlastník kúpil zostavu na server (objednávka z 27. 11.): Ryzen 9 9900X (12 jadier), 64 GB DDR5,
   doska Gigabyte B650 Gaming X AX V2, zdroj Seasonic 750 W, skrinka Fractal Pop Silent, disk Seagate IronWolf
   8 TB, záložný zdroj CyberPower 900 VA; druhá objednávka: 2× SSD Samsung 990 PRO 2 TB (NVMe, s chladičom) a chladič
   procesora Arctic Freezer 36 – zostava je tým úplná. Navrhovaná úloha stroja: zostavovanie LECH OS na natívnom Ubuntu
   (namiesto WSL na notebooku), zálohy a archív na 8 TB disku; balíky aktualizácií zákazníkom z hostingu
   (IONOS/Cloudflare), nie z domáceho stroja; podpisové kľúče nie na stroji dostupnom z internetu.
   30. 11.: vlastník uvažuje o „vlastnej AI“ a pýta sa na akcelerátor (grafickú kartu) do servera. Odporúčanie:
   zatiaľ nekupovať; na zostavovanie LECH OS netreba. Najprv určiť, čo má AI robiť a kde má bežať (v telefóne
   bez odosielania údajov – v súlade so značkou – alebo na serveri). Karta sa dá doplniť neskôr (zdroj 750 W
   a skrinka na ňu stačia).
   **Rozhodnutie vlastníka 30. 11.: vlastná AI pobeží priamo v telefóne** (bez odosielania údajov von). Dôsledky:
   server ju neprevádzkuje, karta do servera nie je nutná (len na pohodlnejšie skúšanie a prípravu modelov,
   doplniť až podľa potreby); model musí byť otvorený a dosť malý pre pamäť telefónu (Pixel 9 má 12 GB);
   služby AI Googlu v telefóne nepoužívame. Zadanie (čo má asistent vedieť, jazyky, veľkosť) ešte treba
   napísať – samostatná etapa po ostrej zostave, kľúčoch a serveri aktualizácií.
   **30. 11.: jazyky (rozhodnutie vlastníka – najprv jazyky: poľský, maďarský, český, rakúsky, nemecký).** Pridaná
   poľština (pl), maďarčina (hu) a nemčina (de; rakúska de-AT používa nemecké texty): 10 aplikácií LECH
   (`values-pl`, `values-hu`, `values-de`, 730 textov na jazyk) a 7 záplat základu (Settings 0006, GmsCompat 0003,
   SetupWizard2 0004, Dialer 0004, LatinIME 0004, frameworks/base 0018, frameworks/libs/systemui 0005 – spolu
   ~560 textov na jazyk + názvy aplikácií). Zóna Google = „Strefa Google“ / „Google zóna“ / „Google-Zone“.
   **Preklad je strojový, v telefóne neskúšaný; pred predajom ho má prečítať rodený hovoriaci.** Neoverené názvy
   položiek cudzích aplikácií v texte (Android Auto „Pripojiť vozidlo“, názvy Google aplikácií a povolení).
   Chýba: slovníky klávesnice pre nové jazyky (je len `main_sk.dict`), názvy v `ikony_prekrytia.py` a priečinkoch
   plochy (Launcher3 0003). **Čaká na zostavu 0.6.21-dev**; potom skúška: Systém → Jazyky → každý jazyk.
   **3. 12.: zostavovací server poskladaný a naštartoval** (vlastník, krok za krokom podľa fotiek). BIOS F38
   (AGESA 1.2.0.3g) pozná Ryzen 9 9900X, 64 GB (2× 32 GB Corsair v A2/B2, zatiaľ 4800 MT/s), 2× Samsung 990 PRO
   (M2A_CPU, M2B_CPU – bez chladičov dosky, majú vlastné), IronWolf 8 TB (SATA), chladič Arctic Freezer 36
   (CPU_FAN, 34 °C v BIOS-e), ventilátory skrine v reťazi na SYS_FAN, zdroj Seasonic Focus GX-750 (káble 24-pin,
   1× CPU, 1× SATA). Predný zvuk nezapojený (netreba). Ďalej: profil pamäte EXPO, inštalácia Ubuntu 24.04
   (SSD1 systém + zdrojové kódy, SSD2 pracovný priestor/OTA, HDD zálohy), prenos projektu a kľúčov cez USB.
   **3. 12. večer: inštalácia Ubuntu 24.04.5 na server** (USB kľúč cez Rufus; 26.04 zámerne nie – zostavy sú
   odskúšané na 24.04). Inštalátor padal, kým bol zapnutý profil pamäte EXPO 1 (6000 MT/s) – po vypnutí EXPO
   a štarte „safe graphics“ bez sieťového kábla prešiel až po súhrn; **EXPO ostáva vypnuté**, kým sa pamäte
   neotestujú (memtest). Systém na Samsung `nvme0n1`, počítač `lech-server`, používateľ `stanislav`.
   **Rozhodnutie vlastníka: server nebude len na LECH OS, majú na ňom bežať aj všetky jeho ostatné aplikácie**
   (zoznam z iného zdroja: Docker + Compose, Portainer, Nginx Proxy Manager, PostgreSQL, Redis, Node.js,
   VS Code Server, SSH, Tailscale, UFW + Fail2ban). Dôsledok: server bude dostupný z internetu → **podpisové
   kľúče LECH OS na ňom nesmú ležať trvalo** (šifrovaný USB, pripojiť len pri podpisovaní) – treba dohodnúť.
   **3. 12. 17:30: Ubuntu 24.04.5 na serveri beží** (ponuku prechodu na 26.04 vždy odmietnuť), aktualizované,
   `curl` a `git` nainštalované, **Claude Code 2.1.335 nainštalovaný a prihlásený** (spúšťa sa príkazom `claude`
   v termináli; vlastník má tento rozhovor otvorený aj vo Firefoxe na serveri a príkazy kopíruje).
   **Ďalšie kroky na serveri (v tomto poradí):** 1. `gh` + prihlásenie do GitHubu, klon projektu do `~/Lech-OS`
   (vetva `claude/lech-os-vision-tudkiw`); 2. UFW (zapnúť, prichádzajúce zakázať); 3. disky: `nvme1n1` (druhý
   Samsung) a 8 TB IronWolf sú prázdne a nepripojené – naformátovať a pripojiť (návrh: `nvme1n1` → pracovný
   priestor zostáv, IronWolf → zálohy); 4. balíky na zostavu (`tools/etapa2/01-priprava-notebooku.sh` je písaný
   pre WSL – pred spustením prejsť), strom `~/gos` (`15-grapheneos-strom.sh`), `gos.sh 12-priprav-pixel.sh`,
   prvá zostava; 5. adb a pravidlá udev pre Pixel 9 (na serveri natívne `adb`, nie `adb.exe -P 5038` –
   skripty s tým treba zosúladiť); 6. memtest pamätí a až potom EXPO; 7. UPS cez USB (NUT/apcupsd);
   8. Docker a ostatné pre aplikácie vlastníka. Kľúče `~/lech-keys` zatiaľ ostávajú na notebooku.
   **3. 12. 18:41: záloha podpisových kľúčov urobená** – na notebooku `~/lech-keys` zabalené a zašifrované heslom
   (gpg, AES256) do súboru `lech-keys.tar.gz.gpg` na USB kľúči; otvorenie heslom overené. Heslo má len vlastník
   (na papieri, mimo USB). Na serveri rozbaliť: `gpg --pinentry-mode loopback -d <cesta k USB>/lech-keys.tar.gz.gpg
   | tar xzf - -C ~` (v termináli vlastníka, nie cez Claude – heslo sa nesmie dostať do správ). Odporúčaná ešte
   druhá kópia súboru na inom USB kľúči.
   **3. 12. 18:59 OPRAVA: záloha z 18:41 je NEPLATNÁ** – vznikla na inom počítači vlastníka (`DESKTOP-87QGCGN`,
   používateľ `lech`), kde `~/lech-keys/test` neobsahuje `avb_pkmd.bin` (nie sú to kľúče telefónu). Správne
   kľúče sú len na notebooku **LECHSPA** (používateľ `stano`): `sha256sum ~/lech-keys/test/avb_pkmd.bin` =
   `95318521a21958c57a893d751b16ef2ca3cef02d3f6d8eff5cab121bc778f4fb` (zhodné s odtlačkom pri zamknutí 14. 11.).
   Zálohu treba urobiť znova na LECHSPA a po rozbalení na serveri porovnať tento odtlačok.
   **3. 12. 19:03: platná záloha kľúčov urobená na LECHSPA** – `lech-keys.tar.gz.gpg` (43 983 B, gpg AES256)
   na USB kľúči; overené otvorením heslom: `avb_pkmd.bin` v zálohe má odtlačok `95318521…f4fb`. Heslo má len
   vlastník. Na serveri po rozbalení skontrolovať `sha256sum ~/lech-keys/test/avb_pkmd.bin` = ten istý odtlačok.
   **4. 12. ráno: memtest pamätí pri 4800 MT/s (EXPO vypnuté) PREŠIEL** – Memtest86+ 7.00, 6 celých prechodov,
   9 h 07 min, **Errors: 0**, teplota procesora 57 °C (najviac 68 °C). Pamäte sú pri základnej rýchlosti
   v poriadku. Secure Boot je od 3. 12. večera dočasne vypnutý (memtest nemá podpis). Ďalej: zapnúť EXPO 1
   (6000 MT/s), druhý memtest; pri chybách nechať EXPO vypnuté. Po testoch Secure Boot znova zapnúť.
   **4. 12. dopoludnia: druhý memtest po zapnutí EXPO 1 PREŠIEL** – 2 celé prechody, 2 h 01 min, **Errors: 0**,
   teplota 63 °C (najviac 69 °C). Že pamäte naozaj bežia na 6000 MT/s, treba ešte potvrdiť v Ubuntu
   (`sudo dmidecode -t memory | grep -i speed`) – obrazovka memtestu rýchlosť neukazuje. EXPO ostáva zapnuté;
   ak by zostavy padali náhodnými chybami, prvé podozrenie je EXPO. **Secure Boot treba znova zapnúť**
   (BIOS → Boot → Secure Boot → Enabled). Rozhodnutie vlastníka: prihlásenie SSH kľúčom riešiť až vtedy,
   keď bude server dostupný zvonku (teraz nie je).
   **4. 12. 08:22: potvrdené v BIOS-e – pamäte bežia na 6007 MT/s (EXPO 1, DDR5-6000 30-36-36-76, 1,40 V)**,
   teda druhý memtest prebehol pri plnej rýchlosti. **Secure Boot znova zapnutý** (vlastník; `mokutil
   --sb-state` = enabled, overené 4. 12.). Kroky 1–6 sú hotové (kľúče, príprava Pixelu a prvá zostava už 3. 12.,
   pozri nižšie). UPS na USB nie je pripojená (`lsusb`) – krok 7 čaká, kým ju vlastník pripojí. **Ďalej: krok 8 –
   Docker** (`sudo bash ~/Lech-OS/tools/server/03-docker.sh`: oficiálny repozitár Docker s overeným odtlačkom
   kľúča `9DC8…CD88`, Compose; zverejnené porty kontajnerov len na 127.0.0.1, lebo Docker obchádza UFW).
   Používateľ zatiaľ nie je v skupine `docker` (tá = práva root) – príkazy cez `sudo docker`.
   **4. 12.: Docker nainštalovaný** (vlastník, `DOCKER-OK`). Ďalej: **Portainer CE** (`tools/server/compose/
   portainer/compose.yaml`, obraz `portainer/portainer-ce:lts`, len `https://localhost:9443` na serveri; účet
   správcu treba vytvoriť do 5 min od štartu, inak `sudo docker restart portainer`).
   **4. 12.: Portainer beží** (účet správcu vytvorený; nové verzie pýtajú jednorazový „setup token“ –
   `sudo docker logs portainer 2>&1 | grep -o 'setup_token=[^ ]*'`).
   **4. 12.: Tailscale** (vlastník má účet, prihlásenie cez GitHub): `sudo bash ~/Lech-OS/tools/server/04-tailscale.sh`
   (oficiálny repozitár, kľúč `2596…5868` overený, meno `lech-server`). **Rozhodnutie vlastníka: SSH zvonku zatiaľ
   nie** – bez Tailscale SSH, UFW bez výnimiek (prichádzajúce cez `tailscale0` zakázané).
   **4. 12.: Tailscale pripojený** – `lech-server` = 100.98.70.24, v sieti zatiaľ jediné zariadenie. Overené `ss -tln`:
   počúva len 127.0.0.1 (Portainer 9443, CUPS, DNS) a vlastné porty Tailscale – zvonku nič. Ďalej: vypnúť
   expiráciu kľúča servera (admin konzola Tailscale), pridať notebook a telefón vlastníka do siete.
   **4. 12.: expirácia kľúča `lech-server` vypnutá; v sieti notebook `desktop-87qgcgn` (100.89.61.103, Windows).**
   **Notebook LECHSPA už vlastník nepoužíva – má ho dcéra.** Sú na ňom pôvodné podpisové kľúče `~/lech-keys` (WSL)
   a ToDesk so zapnutým prístupom → odporúčané: kľúče a prihlásenie `gh` na LECHSPA zmazať (kópie: server + USB). **Vlastník: neskôr** (4. 12.);
   pred zmazaním druhá kópia `lech-keys.tar.gz.gpg` na iný USB kľúč.
   Automatické bezpečnostné aktualizácie Ubuntu sú zapnuté (`unattended-upgrades` aktívne; balíky z repozitárov
   Docker, Tailscale a NodeSource tým nie sú pokryté – aktualizovať `sudo apt upgrade`). Ďalej: **Node.js 26 LTS**
   (`sudo bash ~/Lech-OS/tools/server/05-nodejs.sh`, NodeSource, kľúč `6F71…E0B4` overený).
   **4. 12.: Node.js v26.14.0 nainštalovaný** (`NODE-OK`). Ďalej: **code-server** (VS Code v prehliadači,
   `tools/server/06-code-server.sh`, 4.146.0, SHA-256 z GitHub overený; len `http://localhost:8080`, heslo
   v `~/.config/code-server/config.yaml`). Sprístupnenie cez Tailscale = plný prístup k serveru ako SSH → až
   na rozhodnutie vlastníka.
   **4. 12.: code-server beží** (`CODE-SERVER-OK`, `code-server@stanislav`). Vlastník chce neskôr návod na
   prístup z notebooku (Tailscale; vtedy rozhodnúť aj o SSH).
   **4. 12.: rozhodnutie vlastníka – SSH áno, z notebooku a z telefónu (Termius), cez Tailscale.**
   `tools/server/07-ssh.sh`: len kľúče (bez hesiel, bez root), len používateľ `stanislav`, UFW povolí port 22 len na
   `tailscale0`. Fail2ban pri tomto nastavení netreba (heslá vypnuté, zvonku port zatvorený). Záložný zdroj (UPS)
   je ešte v krabici. Vlastník má aj **IONOS** (teraz tam beží „všetko“) – čaká návrh rozdelenia server/IONOS.
   Jazyky pl/hu/de/cs vlastník overiť nevie (nepozná ich) – kontrolu prekladov robí Claude (4. 12.).
   **4. 12.: kontrola prekladov hotová** (Claude, ~1 220 textov na jazyk, porovnanie so slovenčinou): kvalita dobrá,
   zástupné znaky a XML v poriadku. Opravené: hlásenie budíka vo všetkých jazykoch (ukazuje deň a čas, nie „o koľko“
   – aj angličtina), cs: zhoda rodu pri názvoch aplikácií (GmsCompat), „Prohlížeč PDF“, „Obchod s aplikacemi“;
   pl: „adres IP“, zóna Google, Dialer, GmsCompat; hu: 3 gramatické chyby + výrazy; de: celé na „du“ (ako Android,
   48 textov), gramatika. Záplaty overené `git apply` na základ. **Do 0.6.22-dev.** Stále platí: pred predajom
   v krajine nech to prečíta rodený hovoriaci. Neopravené (nepoužívané texty): množné čísla `cycles/minutes/seconds`
   v LechNastavenia; LechHodiny má napevno „h/min“ (`MainActivity.java:489`).
   **4. 12.: SSH – kľúč telefónu pridaný** do `~/.ssh/authorized_keys` (`mobil-termius`, ECDSA,
   SHA256:B2Eihp5j/Vc2jw0P9BQ49P3/+jcp7n2lgFfQcAHlhCg). Nastavenie (`sudo bash ~/Lech-OS/tools/server/07-ssh.sh`):
   len kľúč, heslo a root zakázané, UFW povolí 22/tcp len na `tailscale0`. **Termius: Hostname `100.98.70.24`
   (alebo `lech-server`), Port `22`, Username `stanislav`, Key `mobil-termius`** – telefón musí mať zapnutý Tailscale.
   Kľúč notebooku zatiaľ nepridaný.
   **4. 12. 10:28: zostava 0.6.22-dev s `--ulohy 16` padla po 6 min – došla pamäť** (jadro: global OOM, zabitý
   `d8` pre `framework.jar`, Java ~3,5 GB; swap len 8 GB). Prvá zostava 3. 12. so 16 úlohami prešla – teraz sa
   naraz prekladá veľa javy (zmenené záplaty frameworks/base, Settings…). Znova s `--ulohy 8` (pokračuje).
   **4. 12.: SSH funguje – Termius z telefónu sa pripojil** (`07-ssh.sh` opravený: na 24.04 chýbal `/run/sshd`
   pri `sshd -t`). **Spoločná relácia Claude pre monitor aj telefón – tmux:** `sudo apt install -y tmux`, konfigurácia
   `~/.tmux.conf` (`tools/server/tmux/`) a príkaz `cl` (nahradený nižšie – server bez monitora).
   **4. 12. 10:49: zostava 0.6.22-dev hotová** (`--ulohy 8`, dokončenie 13 min po páde na pamäť; opravené
   preklady pl/hu/de/cs). OTA `lech-tokay-ota-0.6.22-dev.zip` (1646 MB), podpis AVB overený skriptom. Čaká na
   aktualizáciu telefónu (`gos.sh 11-pixel.sh aktualizovat`).
   **4. 12.: rozhodnutie vlastníka – server bez monitora, ovládaný len z telefónu.**
   - **Claude Code trvalo na pozadí:** používateľská služba systemd `claude-tmux.service` (`tools/server/claude/`)
     spustí po štarte tmux reláciu `claude` a v nej `claude --remote-control lech-server` (skript `~/bin/claude-slucka`:
     keď Claude skončí, o 5 s sa spustí znova). Štart bez prihlásenia na obrazovke = `loginctl enable-linger stanislav`.
     Nastavenie: `sudo bash ~/Lech-OS/tools/server/08-bez-monitora.sh` (tmux, linger, zákaz spánku), potom
     `~/Lech-OS/tools/server/claude/instaluj.sh` (bez sudo). Pri prvom štarte sa Claude v `~/Lech-OS` spýta na dôveru
     k priečinku (a možno na zapnutie Remote Control) – raz potvrdiť cez `cl`.
   - **Remote Control** (dokumentácia code.claude.com/docs/en/remote-control, overené 4. 12.): interaktívna relácia
     s `--remote-control <meno>`; len prihlásenie cez claude.ai (nie API kľúč), len odchádzajúce HTTPS 443, žiadny port
     sa neotvára. Relácia je online, kým beží proces; pri výpadku siete sa sama pripojí. Prepis sa ukladá na serveroch
     Anthropic. V aplikácii Claude: **Code** → relácia **lech-server** (ikona počítača, zelená bodka). Režim
     „Bypass permissions“ sa z aplikácie zvoliť nedá. Systemd služba v dokumentácii nie je – tmux áno.
   - **Pripojenie z telefónu:** (a) aplikácia Claude → Code → lech-server; (b) Termius → `lech-server` → `cl`
     (tá istá relácia v termináli; odpojiť Ctrl+b d). Ak relácia nebeží, `cl` ju spustí cez službu.
   - **Nezaspáva:** `sleep/suspend/hibernate/hybrid-sleep/suspend-then-hibernate.target` zamaskované (aj prihlasovacia
     obrazovka GDM by inak po 20 min uspala), logind ignoruje tlačidlá spánku.
   - **BIOS (Gigabyte B650 GAMING X AX V2, F38) – po výpadku prúdu sa zapne sám:** Settings → Platform Power →
     **AC BACK = Always On**; ErP = Disabled. Po štarte sa samo spustí: Tailscale, SSH (socket), Docker, Portainer,
     code-server, Claude. Bez UPS hrozí pri výpadku počas zostavy poškodenie súborov – UPS zapojiť.
   - **4. 12. 11:48: nastavené a overené** (vlastník cez Termius): `Linger=yes`, spánok zamaskovaný,
     `claude-tmux.service` enabled + active, tmux relácia `claude` beží, v nej Claude Code 2.1.336 s `/rc active`
     (Remote Control zapnutý). Neoverené: štart po reštarte bez prihlásenia, nastavenie AC BACK v BIOS-e.
   **4. 12. 12:27: odovzdanie práce – ďalej sa pokračuje v relácii `lech-server` (Remote Control z aplikácie
   Claude v telefóne), nie v cloudovej relácii.** Po reštarte servera sa `claude-tmux.service` spustil sám
   (overené cez Termius: `active`, tmux `claude` vytvorený 12:25:40) a relácia odpovedá z telefónu. Tailscale
   na telefóne kolidoval so súkromným serverom DNS – pomáha vypnúť „Use Tailscale DNS“ v aplikácii Tailscale.
   Termius: host „LECH server“ = `100.98.70.24`, používateľ `stanislav`, kľúč `mobil-termius` (v Termiuse je aj
   iný server vlastníka „Lech GPS server“ – nepliesť). Otvorené z cloudovej relácie: jazyky pl/hu/de sú
   strojový preklad a v telefóne neskúšané (aj čeština); ostrá zostava `user` + ostré kľúče mimo servera;
   server aktualizácií (OTA z hostingu); druhá kópia zálohy kľúčov na inom USB; na počítači
   `DESKTOP-87QGCGN` sú v `~/lech-keys` cudzie kľúče (nezostavovať tam).
   **4. 12. 12:55: UPS zapojená a sledovaná** – CyberPower CP900EPFCLCD na USB, NUT (`tools/server/ups/instaluj.sh`,
   heslo upsmon len lokálne v `/etc/nut`). Overené: stav OL, batéria 99 %, záťaž 23 %, výdrž ~14 min; pri slabej
   batérii (10 % / 5 min) sa server vypne. Neskúšané: skutočný výpadok prúdu. Telefón po reštarte servera: 0.6.22-dev,
   slot _a, zamknutý (overené cez adb). Prihlásenie `gh` obnovené 13:00 (token v `~/.config/gh/hosts.yml`, nie v trezore – relácia na pozadí k trezoru po reštarte nemá prístup); push ide.
   **4. 12. popoludní: ostrá verzia (bod 8, rozhodnutie vlastníka: telefón prejde na ostrú hneď, kľúče len na
   šifrovanom USB, heslo zadáva v Termiuse).** Pripravené: `tools/server/kluce/vytvor-ostre.sh <USB>` (kľúče
   releasekey, platform, shared, media, networkstack, sdk_sandbox, bluetooth, gmscompat_lib, nfc + avb 4096 vytvorené
   v RAM, každý súkromný zašifrovaný heslom PKCS#8/scrypt ako GrapheneOS, na USB `lech-os-ostre-kluce/`, na serveri
   len verejné časti `~/lech-keys/ostre-verejne`); `tools/etapa2/17-ostre-vydanie.sh <verzia>` (heslo → kľúče do
   /dev/shm, kontrola s verejnými, potom služba `lech-ostre-<verzia>`: zostava `user` + `target-files-package`,
   `sign_target_files_apks` so zoznamom APEX/APK z GrapheneOS `generate-release.sh`, OTA a obrazy do
   `/mnt/zalohy/lech-ostre/<verzia>/`, kľúče z RAM zmazané aj pri chybe). `zverejni.sh` berie ostrý balík a po
   vytvorení ostrých kľúčov odmietne balík so skúšobným podpisom. Updater: toast po „Vyhľadať“ (Updater 0002).
   **Skúška podpisu (4. 12. 14:40, jednorazové kľúče v RAM, potom zmazané): prešla** – `sign_target_files_apks`
   (5 GB, ~1 min), OTA podpísaná skúšobným „ostrým“ kľúčom (`otacert`, tagy release-keys), vbmeta podpísaná jeho
   kľúčom AVB (sha1 sa líši od skúšobného d12f5c50…), obrazy pre fastboot len oddiely LECH OS (bez firmvéru).
   Opravy: java z `prebuilts/jdk/jdk21`, kontrola AVB; `LECH_OSTRE_BEZ_ZOSTAVY=1` = len podpis poslednej zostavy.
   **4. 12. 14:47: ostré kľúče vytvorené** (vlastník, `vytvor-ostre.sh`): USB „EPOPTAVKA“ (1,9 GB, nový) →
   `lech-os-ostre-kluce/` (21 súborov, zašifrované), verejné časti `~/lech-keys/ostre-verejne`, odtlačok AVB
   6ff918c0886f4510…; v RAM nič neostalo. **Chýba záloha na druhý USB.** Prvé ostré vydanie: **0.7.0**.
   **4. 12. 14:51–16:00: ostré vydanie 0.7.0 zostavené** (`17-ostre-vydanie.sh 0.7.0`, služba `lech-ostre-0-7-0`,
   ~1 h 10 min): `/mnt/zalohy/lech-ostre/0.7.0/` – `lech-tokay-ota-0.7.0.zip` (1,7 GB, sha256 54f4b0f3…),
   `lech-tokay-img.zip` (4,4 GB, sha256 b3e4f413…), `signed-target_files.zip`; kontroly AVB a `otacert` prešli,
   v `/dev/shm` nič neostalo. Obsahuje aj Updater 0002 (hlásenie po „Skontrolovať aktualizácie“).
   Ďalej: prechod telefónu (body 3–6 nižšie), potom `zverejni.sh 0.7.0`.
   Postup prechodu telefónu (vymaže dáta): 1. USB + `vytvor-ostre.sh`, záloha na druhý USB; 2. `17-ostre-vydanie.sh`;
   3. v telefóne Pre vývojárov → Odomknutie OEM zapnuté; 4. `gos.sh 11-pixel.sh odomknut`;
   5. `LECH_PIXEL_FULL_DIR=/mnt/zalohy/lech-ostre/<v> gos.sh 11-pixel.sh nahrat-uplne`;
   6. `LECH_KEYS=~/lech-keys/ostre-verejne LECH_PIXEL_FULL_DIR=… gos.sh 11-pixel.sh zamknut`.
   **4. 12.: Telefón: LECH OS 0.6.24-dev – PRVÁ AKTUALIZÁCIA CEZ INTERNET** (bod 8): vlastník v Nastaveniach →
   Aktualizácia systému → Vyhľadať aktualizácie; aplikácia stiahla 1,6 GB z `aktualizacie.lechstav.sk` (13:51–13:52),
   overila, nainštalovala (14:04, kód 0), po reštarte overené cez adb: `lech.0.6.24-dev`, slot _b → _a, yellow,
   zamknutý, štart dokončený. Nález: obrazovka aktualizácií nič neukáže, priebeh len v upozorneniach – zlepšiť.
   **Ďalšia zostava 0.6.25-dev** (zverejniť: `tools/server/aktualizacie/zverejni.sh <verzia>`).
   **4. 12. ~14:30: Remote Control – nové relácie z aplikácie Claude priamo na serveri.** Režim servera
   `claude remote-control` (`claude rc`; docs: code.claude.com/docs/en/remote-control): proces v priečinku projektu
   čaká na pripojenie a aplikácia v ňom spúšťa nové relácie (do 32 naraz). Služba `claude-rc.service` (user,
   linger, po štarte sama): tmux relácia `rc`, okno na projekt zo `~/.config/lech/rc-projekty` (v repozitári
   `tools/server/claude/rc-projekty`: Lech-OS, Lech-Cad), v každom slučka `claude-rc-slucka` (`--spawn same-dir`
   = relácie pracujú priamo v priečinku, nie v kópiách git worktree; po výpadku siete server sám skončí po ~10 min,
   slučka ho spustí znova). Stála relácia `claude-tmux.service` beží ďalej nezmenená. `Lech-Cad` naklonovaný do
   `~/Lech-Cad` (súkromný repozitár virivkyonline/Lech-Cad, vetva claude/archicad-like-app-development-vrkpqz),
   dôvera priečinku a režim same-dir potvrdené raz ručne. **Overené:** oba servery „Connected“ (tmux `rc`).
   **Neoverené:** štart po reštarte servera, postup v aplikácii (dokumentácia ho presne nepopisuje).
   V aplikácii: Code → zoznam relácií → nová relácia → prostredie (ikona počítača, zelená bodka) „Lech-OS“ alebo
   „Lech-Cad“. Ďalší projekt: naklonovať do `~`, doplniť do `rc-projekty`, raz `cd ~/<projekt> && claude rc`
   (y, y, 1, Ctrl+C), potom `tools/server/claude/instaluj.sh && systemctl --user restart claude-rc`.
   **4. 12.: 0.6.24-dev zverejnená na R2** (`tokay-stable` = `lech.0.6.24-dev 1796388304 tokay stable`, balík
   1652 MB; skúšobný balík 0.6.22 zmazaný). Obrazovka `android.settings.SYSTEM_UPDATE_SETTINGS` →
   `app.seamlessupdate.client.Settings` (overené v telefóne). **Čaká:** telefón na Wi-Fi → Vyhľadať aktualizácie →
   má prísť 0.6.24-dev cez internet. Telefón zatiaľ 0.6.23-dev.
   **4. 12. ~13:45: Telefón: LECH OS 0.6.23-dev** (OTA káblom, slot _a → _b, yellow, zostava + OTA 19 min).
   Overené cez adb: `app.seamlessupdate.client` v `/system/priv-app/Updater`, naplánovaná úloha; v APK adresa
   `https://aktualizacie.lechstav.sk/` a slovenské texty; slovníky sk/cs/pl/hu v zostave. **Ďalšia 0.6.24-dev**
   (skúška aktualizácie cez internet).
   **4. 12. 13:26: zostava 0.6.23-dev spustená** (`--ulohy 8`, služba `lech-zostava-0623`, na konci sama
   `11-pixel.sh aktualizovat`): slovníky cs/pl/hu, „Contacts“ pl/hu/de, aktualizátor LECH OS (bod 8 nižšie).
   **4. 12.: Telefón: LECH OS 0.6.22-dev** (OTA zo servera, slot _a, yellow = zamknutý s kľúčom LECH OS, štart
   dokončený; overené cez adb). V nej opravené preklady pl/hu/de/cs. **Ďalšia zostava 0.6.23-dev.**
   **Kľúče `~/lech-keys` sú na serveri** (záloha na USB, šifrovaná, overená); pred tým, než bude server dostupný
   zvonku (Nginx Proxy Manager s otvoreným portom, SSH), ich zo servera zmazať a pri podpisovaní rozbaliť z USB.
   **3. 12. večer: kroky 1 a 2 hotové.** `gh` nainštalovaný a prihlásený (HTTPS), projekt naklonovaný do
   `~/Lech-OS` (vetva `claude/lech-os-vision-tudkiw`, Claude Code sa spúšťa v ňom). UFW zapnutý aj pri štarte
   (prichádzajúce zakázané, odchádzajúce povolené; SSH na serveri nebeží, žiadne výnimky). Pozor: príkazy so
   `sudo` cez `!` v Claude Code nefungujú (nevedia prijať heslo) – vlastník ich spúšťa v samostatnom termináli
   (Ctrl+Alt+T). Ďalej: krok 3 (disky). **Oprava:** systém je na `nvme1n1` (nie `nvme0n1`, ako sa zapísalo pri inštalácii); prázdny je `nvme0n1` (Samsung 2 TB) a `sda` (IronWolf 8 TB) – overené `lsblk`.
   **3. 12. 17:51: krok 3 hotový** (`tools/server/01-disky.sh`, disky podľa výrobného čísla, nie mena `nvmeX`):
   Samsung S7HPNJ0L202175M → `/mnt/praca` (1,8 TB, ext4, pracovný priestor zostáv), IronWolf WWZD4HC5 →
   `/mnt/zalohy` (7,3 TB, ext4, zálohy); v `/etc/fstab` podľa UUID s `nofail`, vlastník `stanislav`. Ďalej: krok 4
   (balíky na zostavu: `tools/etapa2/01-priprava-notebooku.sh --bez-cuttlefish`, bez swapu).
   **Rozloženie (rozhodnutie vlastníka 3. 12.):** odkazy `~/gos` → `/mnt/praca/gos` a `~/lech-work-gos` →
   `/mnt/praca/lech-work-gos` (príkazy na zostavu rovnaké ako na notebooku); OTA balíky
   `~/lech-work-gos/pixel-ota` → `/mnt/zalohy/pixel-ota` (IronWolf len zálohy a OTA). **3. 12.: balíky nainštalované** (gcc, adb, tshark, repo v `~/bin`…; Cuttlefish nie). **3. 12.: strom GrapheneOS 2026110800 stiahnutý** do `~/gos` (1056 projektov, 186 GB na `/mnt/praca`; git identita servera „Stanislav <lech@lech-server>“ – repo init bez nej padá). **Pred `gos.sh 12-priprav-pixel.sh` preniesť kľúče `~/lech-keys` z notebooku** – bez nich `06-zostav-lech.sh` potichu vytvorí NOVÉ kľúče a OTA by telefón so zamknutým bootloaderom neprijal. **3. 12.: záloha kľúčov na USB (`lech-keys.tar.gz.gpg`, šifrovaná) je stará – obsah z 5. 11., bez kľúča AVB (`avb.pem`, `avb_pkmd.bin`) a bez neskôr doplnených kľúčov;** kľúč AVB, ktorým je zamknutý telefón, je zrejme len na notebooku → spraviť novú šifrovanú zálohu celého `~/lech-keys` z notebooku. **3. 12.: kľúče na serveri** – platná záloha z LECHSPA rozbalená do `~/lech-keys` (23 súborov, prístup len vlastník), odtlačok `avb_pkmd.bin` = `95318521…f4fb` a `avb.pem` k nemu patrí (avbtool extract_public_key, zhoda). Neúplná stará záloha zmazaná. **3. 12. 19:17: `gos.sh 12-priprav-pixel.sh` hotový** – vygenerovaný `vendor/google_devices/tokay` (CP3A.261005.005). Prvý pokus padol: Ubuntu 24.04 cez AppArmor zakazuje menné priestory, `nsjail` zostavy hlási „Build sandboxing disabled“ a adevtool na tom končí → `tools/server/02-nsjail-apparmor.sh` (profil `/etc/apparmor.d/lech-aosp-nsjail`, userns len pre nsjail stromu `~/gos`; pri presune stromu spustiť znova). Zostava so stromom cez odkaz `~/gos` funguje. **3. 12. 20:52: prvá zostava na serveri – 0.6.21-dev hotová** (`--ulohy 16`, 1 h 32 min, commit 3e74098; obsahuje jazyky pl/hu/de/cs). OTA `/mnt/zalohy/pixel-ota/lech-tokay-ota-0.6.21-dev.zip` (1,6 GB), obrazy `~/lech-work-gos/pixel-uplne`; vbmeta podpísaná kľúčom AVB telefónu (sha1 `d12f5c50…ac2d` = `avb_pkmd.bin`). **Telefón: LECH OS 0.6.21-dev** (OTA zo servera 3. 12. ~21:15, 0.6.20 → 0.6.21, slot _a → _b, yellow, locked, štart dokončený). **Ďalšia zostava 0.6.22-dev.** Krok 5 hotový bez inštalácie: pravidlá udev prišli s balíkom `adb` (`51-android.rules`, skupina `plugdev`), `11-pixel.sh` na serveri berie natívny `adb`/`fastboot` z `~/gos/out/host`; telefón do zadného USB servera, ladenie USB povolené pre server. OTA cez `update_engine` beží ~10 min bez výpisu v termináli (priebeh: `adb shell logcat -d -s update_engine:I`). Čaká na vlastníka: skúška jazykov (Systém → Jazyky → pl/hu/de/cs). Či zostava funguje so
   stromom cez odkaz, zatiaľ neoverené – ak nie, náhrada: bind mount v `/etc/fstab`.
   **Súkromie na novom základe NIE JE zmerané** (24 h testy „0 neznámych spojení“ platili len pre 0.5.x). Základ sa
   hlási serverom GrapheneOS (kontrola internetu, čas, PSDS, aktualizácie, App Store – podľa ich dokumentácie);
   záplaty LECH OS na vypnutie spojení (Connectivity, DnsResolver, NetworkStack…) sú v konflikte a neprenesené.
   Meranie (`gos.sh 11-pixel.sh audit`, potom 24 h) **odložené – vlastník povie kedy** (14. 11.). Zostáva: ďalšie výskyty mena GrapheneOS v Nastaveniach, texty „Vanadium“ vnútri prehliadača (len vlastnou
   zostavou prehliadača), služba `lech-bootlog` (nefunguje).
3. `tools/etapa2/gos.sh 12-priprav-pixel.sh` (adevtool si zostaví nástroje a vytvorí podporu Pixelu), potom
   `tools/etapa2/gos.sh 12-zostav-pixel.sh --ota --verzia 0.6.0-dev --ulohy 4`; prvá skúška aktualizáciou OTA
   z 0.5.9-dev (pri zlyhaní štartu sa telefón vráti do starého slotu), inak čistá inštalácia.
4. Vypnúť/presmerovať spojenia na servery GrapheneOS, sieťový audit, preskúšanie telefónu, zóna Google + Fio.

## Ďalšie kroky (prehľad 4. 12. 2026)

Starý zoznam z 13. 11. bol neaktuálny (zóna Google, QR, kontakty .vcf boli medzitým hotové). Čo chýba oproti
bežnému Androidu: [docs/17](17-chyba-oproti-androidu.md). Každá zostava: verzia vyššia než v telefóne, po
aktualizácii hneď zapísať sem.

**Hotové a overené vlastníkom (nie je čo robiť):** zóna Google (14. 11., Fio banka ide; Tatra banka ide aj bez
nej), QR vo Fotoaparáte a dlaždica QR (15. 11.), import/export kontaktov .vcf (15. 11.), eSIM a skúška „nový
zákazník“ (16. 11., „všetko je ok“), Obchod aplikácií, Mapy, klávesnica so slovenským slovníkom.

**Otvorené – skúška v telefóne (vlastník, bez zostavy):**
1. ~~Jazyky pl/hu/de/cs~~ – **hotové** (vlastník 4. 12.).
2. ~~GPS vonku~~ – **hotové** (vlastník 4. 12.).
3. Wi-Fi sa občas odpojí (sieť Tina29) – **od 4. 12. 13:09 sledovanie** `tools/server/wifi/sleduj.sh` (služba
   `lech-wifi`, každých 30 s stav cez adb + dôvody odpojenia z logcatu) do `~/lech-work-gos/wifi-sledovanie/`
   (`stav.log`, `udalosti.log`). Pri serveri Tina29 nie je (uložené siete: Tina29_5G, LECHSPA 0566) – telefón treba
   pripojiť na miestnu Wi-Fi. Formát výpisu `cmd wifi status` pri pripojení neoverený – skontrolovať prvý záznam.

**Otvorené – práca na zostave:**
4. ~~Plocha podľa návrhu~~ – **netreba** (vlastník 4. 12.: plocha je pekná, nič nemeniť).
5. ~~Ikony LECH OS v nastaveniach~~ – **hotové** (vlastník 4. 12.).
6. ~~Android Auto~~ – **ide** (vlastník 4. 12.).
7. ~~Jazyky – zvyšky~~ – **pripravené pre 0.6.23-dev (4. 12., nezostavené):** slovníky klávesnice cs/pl/hu
   (`12-zostav-pixel.sh`, rovnaký zdroj ako sk, SHA-256 zapísané; de už má LatinIME), záložka „Contacts“ v Telefóne
   (Dialer) aj pre pl/hu/de (`vendor/lech/overlay/dialer`, základ preklad nemá; sk/cs už boli). Názvy v
   `ikony_prekrytia.py` sú len komentáre a Launcher3 0003 priečinky nemá – nie je čo prekladať.

**Otvorené – väčšie celky:**
8. **Server aktualizácií – rozpracované 4. 12.:** Cloudflare R2 (vlastník súhlasil), úložisko `lech-os-aktualizacie`
   s doménou `https://aktualizacie.lechstav.sk/` (lechstav.sk je v Cloudflare; lech-web.sk má DNS na Websupporte).
   Telefón: aktualizátor základu (`Updater`) vrátený od **0.6.23-dev** (`patches-gos/packages/apps/Updater` 0001:
   adresa servera, len kanál stable, predvolene len Wi-Fi, texty sk/cs/pl/hu/de; v základe len pri
   `OFFICIAL_BUILD`, preto v `lech_tokay.mk`). Server = statické súbory: `tokay-stable` („<incremental> <dátum>
   tokay stable“) a `tokay-ota_update-lech.<verzia>.zip`; zverejnenie `tools/server/aktualizacie/zverejni.sh
   <verzia>`, nastavenie prístupu `nastav.sh` (rclone, kľúč len v `~/.config/rclone`). **4. 12. 13:45 hotové:**
   úložisko R2 `lech-os-aktualizacie` (jurisdikcia EU, verejný prístup len cez vlastnú doménu), doména
   `aktualizacie.lechstav.sk` aktívna, API token „lech-server“ (Object Read & Write, len toto úložisko), rclone
   1.60 na serveri (endpoint musí mať `.eu.`; `--s3-no-head`, inak R2 vráti 501 na HEAD s versionId a rclone
   nahrá súbor znova). Skúšobne zverejnená 0.6.22-dev: 1,6 GB za 55 s, `tokay-stable` bez cache
   (`cf-cache-status: DYNAMIC`), čiastočné sťahovanie (HTTP 206) funguje. Skúška:
   0.6.24-dev zverejniť na R2, telefón s 0.6.23-dev si ju má nájsť sám. Potom: ostrá zostava `user` s ostrými kľúčmi.
9. Audit súkromia: meranie spojení (F-Droid, eSIM `com.google.android.euicc`), `tools/etapa2/13-meranie-mimo.sh`.
10. Platenie mobilom (NFC) bez Google Peňaženky – kandidáti Curve Pay, aplikácia banky, Garmin Pay; neskúšané.
11. Popri tom: bezpečnostné opravy z bulletinov, druhá kópia zálohy kľúčov na inom USB, ochranná známka.

## Overenie cieľov obrazoviek (11. 11. 2026)

Ciele intentov vlastných aplikácií overené v manifestoch vetvy 17 GrapheneOS: Settings (všetky akcie a aktivity
Nastavení, ALL_FILES, APP_NOTIFICATION, REQUEST_SCHEDULE_EXACT_ALARM, MANAGE_APP_USE_FULL_SCREEN_INTENT),
SettingsIntelligence (`APP_SEARCH_SETTINGS`), PermissionController (`MANAGE_DEFAULT_APPS_SETTINGS`, REQUEST_ROLE),
Telephony (`android.telecom.action.SHOW_CALL_SETTINGS` – tlačidlo Nastavenia v Telefóne), MediaProvider
(`PICK_IMAGES` – výber fotky kontaktu). Chybné boli len položky Nastavení (opravené vyššie).

## Poznámky

- 12. 11. 2026: upozornenie „Pripojené k nešifrovanej sieti“ (4KA SK) – vlastník zapol ochranu pred 2G; odporučený
  PIN namiesto „Potiahnutie“ – **PIN nastavený**.
- Na notebooku je **ToDesk** (vzdialené ovládanie) so zapnutým prístupom – odporučené odinštalovať alebo vypnúť.
- Starý notebook: AOSP zmazané (388 GB), zostáva zmenšiť disk WSL (`C:\lech\zmensi-disk-wsl.ps1` v PowerShell ako
  správca, Ubuntu zatvorené) – stav nepotvrdený.
