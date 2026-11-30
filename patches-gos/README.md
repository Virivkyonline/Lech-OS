# patches-gos – úpravy LECH OS nad základom GrapheneOS (ADR-0012)

Používajú sa namiesto `patches/`, keď je `LECH_BASE=gos` (`tools/etapa2/gos.sh`). Triedenie 13. 11. 2026 voči
GrapheneOS 2026110800 (`tools/etapa2/16-triedenie-zaplat.sh`): z 40 záplat 18 už GrapheneOS obsahuje, 13 sadne,
8 je v konflikte, 1 projekt chýba.

| Záplaty | Stav |
|---------|------|
| `frameworks/base` 0010, 0011 (názvy a ikony LECH OS), `frameworks/libs/systemui` 0002, 0003, `Launcher3` 0001, 0002, `LatinIME` 0001, 0002 | prevzaté sem |
| `frameworks/base` 0001–0008, `external/selinux`, `frameworks/native`, `frameworks/hardware/interfaces`, `system/core`, `system/sepolicy`, `tools/apksig`, `AdServices`, `systemui` 0001 | odpadli – sú v GrapheneOS |
| `vendor/adevtool` 0001–0004, `CarrierConfig2` 0001 | odpadli – prispôsobovali adevtool čistému AOSP (0004 eSIM: GrapheneOS má vlastné riešenie, overiť auditom) |
| `frameworks/base` 0009 (GPS) | odpadla – GrapheneOS má vlastné nastavenie PSDS/SUPL; overiť auditom |
| `Connectivity`, `DnsResolver`, `NetworkStack`, `RemoteKeyProvisioning`, `WallpaperPicker2` (spojenia na Google) | konflikt – GrapheneOS ich rieši inak (vlastné servery); rozhodnúť po sieťovom audite |
| `packages/apps/Messaging` | projekt v GrapheneOS chýba; SMS robí LechSpravy |
| `device/google/cuttlefish` | len pre virtuálny telefón, zatiaľ neprenesená |
| `bootable/recovery` 0001 | nové (14. 11.): obrazovky recovery a fastbootd sa volajú „LECH OS Recovery“ / „LECH OS Fastboot“ |
| `Launcher3` 0002 | doplnené (14. 11.): skrytá ikona App Store základu (`app.grapheneos.apps`), ostáva pre zónu Google |

Dvojité aplikácie základu sa odstraňujú cez `overrides` vlastných aplikácií (`vendor/lech/aplikacie/*/Android.bp`):
Camera, Messaging, ExactCalculator, Auditor, InfoApp.

| `packages/apps/SetupWizard2` 0001 | nové (14. 11.): úvodný sprievodca s názvom a logom LECH OS a slovenskými textami (logo kopíruje `12-zostav-pixel.sh`) |
| `packages/apps/SetupWizard2` 0002 | nové (15. 11.): záverečná obrazovka sprievodcu hovorí, že LECH OS funguje bez Googlu a kde sa zapína zóna Google |
| `Launcher3` 0003 | nové (14. 11.; súbor `res-stock/xml/default_workspace_4x6.xml`, mriežka „medium“): plocha nového telefónu s aplikáciami LECH OS (dock Telefón, Správy, Prehliadač, Fotoaparát; riadok Obchod, Galéria, Mapy, Nastavenia) |
| `build/make` 0001 | nové (14. 11.): predvolené gestá v `aosp_product.mk` sú len voliteľná hodnota (`?=`), aby `lech_tokay.mk` mohol predvoliť tri tlačidlá |
| `packages/apps/Dialer` 0001 | nové (14. 11.): obrazovka hovoru znova nad tapetou (`windowShowWallpaper`), slovenské texty nahrávania hovorov („Nahrať hovor“), upozornenie menuje LECH OS |
| `packages/apps/Dialer` 0002 | nové (14. 11.): obrazovka hovoru má jeden tmavý priesvitný prechod LECH OS (farba už nezávisí od kontaktu) |
| `packages/apps/GmsCompat` 0001 | nové (15. 11.): nastavenia zóny Google (povolenia Android Auto, služby Play, upozornenia vrstvy) po slovensky, obrazovka sa volá „Zóna Google“ |
| `packages/apps/Settings` 0002 | nové (15. 11.): hlavná obrazovka systémových nastavení má ikony LECH OS (`lech_set_*.png` z `branding/ikony/nastavenia`, 160 px) namiesto dlaždíc základu |
| `packages/apps/Settings` 0003 | nové (15. 11.): obrazovka „Ochrana pred zneužitím chýb“ pri aplikácii po slovensky, anglický text menuje LECH OS |
| `packages/apps/Settings` 0004 | nové (15. 11.): zvyšné texty základu po slovensky (druhý PIN k odtlačku, citlivosť dotyku, verzia bootloadera, režimy siete „len …“) |
| čeština (16. 11.) | `packages/apps/Settings` 0005, `packages/apps/GmsCompat` 0002, `packages/apps/SetupWizard2` 0003, `packages/apps/Dialer` 0003, `packages/inputmethods/LatinIME` 0003, `frameworks/base` 0017 (hlásenia systému + české názvy v `LechAppNames`), `frameworks/libs/systemui` 0004 (názvy na ploche) – české náprotivky slovenských textov; ostatné jazyky ostávajú po anglicky |
| poľština, maďarčina, nemčina (30. 11.) | `packages/apps/Settings` 0006, `packages/apps/GmsCompat` 0003, `packages/apps/SetupWizard2` 0004, `packages/apps/Dialer` 0004, `packages/inputmethods/LatinIME` 0004, `frameworks/base` 0018 (hlásenia systému + stĺpec názvov pre každý jazyk v `LechAppNames`), `frameworks/libs/systemui` 0005 (názvy na ploche) – strojový preklad slovenských textov, pred predajom ho má prečítať rodený hovoriaci; rakúska nemčina (de-AT) používa nemecké texty |
| `frameworks/base` 0014 | nové (15. 11.): názvy LECH OS aj v zoznamoch čítaných cez `ResolveInfo.loadLabel` (náhľad veľkosti zobrazenia ukazoval „PDF Viewer“, „Vanadium“) |
| `frameworks/base` 0015 | nové (15. 11.): text zostavy v rýchlych nastaveniach (len pri možnostiach pre vývojárov) ukazuje „LECH OS <verzia>“ namiesto „17 (CP3A…)“ |
| `frameworks/base` 0016 | nové (15. 11.): názvy LECH OS aj v prvej vetve `ResolveInfo.loadLabel` (výsledky dopytu na aktivity – náhľad stále ukazoval „App Store“, „Vanadium“) |
| `frameworks/base` 0012 | nové (15. 11.): systémový balík sa volá „LECH OS“ (upozornenia boli podpísané „GrapheneOS“); ikony LECH OS pre Obchod aplikácií a Mapy aj v Nastaveniach |
| `packages/apps/Settings` 0001 | nové (15. 11.): slovenské texty 231 nastavení základu; núdzové heslo menuje LECH OS, text Play Integrity bez GrapheneOS |
| `frameworks/base` 0013 | nové (15. 11.): slovenské texty 21 systémových hlásení základu („Treba reštartovať aplikácie“…) |
