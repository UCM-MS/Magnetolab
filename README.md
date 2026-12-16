# MagnetoLab

Náučná hra o magnetizme – tímová semestrálna práca z predmetu **Multimediálne systémy** (UCM Trnava).

---

## 1. O projekte

**MagnetoLab** je izometrická 2.5D hádanková (logická) hra s pohľadom zhora. Hráč prechádza
miestnosťami laboratória, v každej nájde kľúč a otvorí dvere. Hádanky sa riešia magnetmi –
hlavne magnetickou rukavicou, ktorá priťahuje a odpudzuje predmety.

Hra je určená pre **4. ročník ZŠ, prírodoveda** (tematický celok *Neživá príroda a skúmanie
prírodných javov*). Pokrýva celý výkonový štandard podľa inovovaného ŠVP – každý bod má vlastnú
miestnosť a otázku v záverečnom teste:

| # | Žiak na konci 4. ročníka vie / dokáže | Miestnosť |
|---|---|---|
| 1 | že magnet je predmet, ktorý priťahuje niektoré kovové predmety a nepriťahuje žiadne nekovové predmety | A1, A2 |
| 2 | skúmaním zistiť, že magnet pôsobí do určitej vzdialenosti – má okolo seba tzv. magnetické pole | A4 |
| 3 | navrhnúť postup, pomocou ktorého porovná veľkosť (odmeria) magnetického poľa dvoch magnetov | A5 |
| 4 | vysvetliť, ako sa k sebe správajú dva magnety | A3 |
| 5 | ako sa používa kompas | A6 |

Obsahový štandard: magnet, magnetické pole, kompas. Podrobný návrh miestností je v GDD v Notione.

V každej miestnosti sa postupuje ako vo vede: **odhadni → vyskúšaj → kartička „Čo si zistil“**.

### Príbeh
Chlapec **Kubo** (10 rokov) zaspí pred testom z magnetizmu. V sne sa ocitne v laboratóriu
**profesora Magnetóna**. Profesor sa mu prihovára z obrazoviek na stenách – kladie otázky,
dáva nápovedy a vysvetľuje, čo Kubo zistil. Na konci sa Kubo zobudí a píše test.

**Miro mapa projektu:** <https://miro.com/app/board/uXjVEZtegoE=/>

---

## 2. Stav projektu

### ✅ Hotové
- **Mriežka a izometria** – herná logika beží na políčkach, `GridManager` vie, čo je na ktorom políčku.
- **Hráč** – pohyb po mriežke (WASD / šípky), otočenie na mieste, krok po krátkej pauze.
- **Bedne** podľa materiálu: drevo, železo, hliník, meď, zlato, plast; železná bedňa môže byť magnet s pólom S/J.
  Rukou sa dá tlačiť len drevená bedňa, pri kovovej Magnetón povie, že je príliš ťažká.
- **Magnetická rukavica** – vypnutá / S / J (medzerník, Q). Pôsobí na prvý magnetický objekt v smere pohľadu
  (cez drevo, plast, meď, hliník a zlato pole prejde, steny a zatvorená mreža ho zastavia),
  priťahuje železo oboma pólmi. Bedňa-magnet má ako tyčový magnet pól S na jednej strane
  a J na opačnej: rozhoduje pól otočený ku Kubovi (opačný priťahuje, rovnaký odpudzuje),
  zboku sa magnet len zatrasie. Dosah 4 políčka,
  políčka v dosahu sa po zapnutí jemne zvýraznia.
- **Magnety na stojanoch** (pre A5) – prenosné magnety Megamagnet (dosah 2) a Drobec (dosah 4) a stojany:
  E = zobrať magnet zo stojana / položiť ho na prázdny stojan, Kubo unesie oba (položí ten, ktorý zobral skôr – v inventári má žltý rámček). Magnet na stojane ťahá železo hneď, ako ho Kubo
  položí; železo, ktoré sa dotýka magnetu, pri ňom ostane. **Stupnice** so železnou **sponkou** na meranie
  dosahu, **tabuľa výsledkov** (zápis po nájdení hranice, otázka záveru otvorí mrežu), **zámok**
  (magnet na stojane pritiahne kocku na tlačidlo v žliabku a mreža sa otvorí; v test_room aj závora
  s pružinou), **koľajnica**, **tabuľa s nápovedami** (každé E o jednu nápovedu viac). Level môže mať rukavicu vypnutú.
  Všetko sa dá vyskúšať v pravej časti `test_room`.
- **Malé predmety** (kľúč, drevená kocka, plastová fľaša, sponka, kompas) – E zdvihne predmet pred Kubom,
  železné rukavica pritiahne; idú do **inventára (6 slotov)**.
- **Priepasť a jama** – nedá sa na ňu vstúpiť, lúč rukavice cez ňu prejde; bedňa do jamy spadne a vznikne most.
- **Tlačidlo na podlahe a mreža** – mreža je otvorená, kým na tlačidle stojí Kubo alebo bedňa.
- **Dvere s kľúčom** – keď Kubo s kľúčom príde pred dvere, kľúč preletí do zámky a dvere sa otvoria samy
  (funguje aj E); **tabuľa** (E), **spúšťacie oblasti** (dialóg pri vstupe).
- **Animácia Kuba** – poskok pri kroku, dýchanie, opretie do bedne, spätný ráz a záblesk rukavice
  (`scenes/objects/player_animator.gd`); snímky od grafičiek sú nepovinné (pozri Animácia Kuba).
- **Dialógové okno** s portrétom Magnetóna (neutral / happy / surprised), otázky s možnosťami (1–3 alebo myš).
- **Dabing** profesora Magnetóna – nahraných je všetkých 105 strán dialógov (A1–A6 a spoločné texty),
  žiadna nahrávka nie je k starej verzii textu (`audio/voice/voice_lines.json`). Každá strana prehrá svoju
  nahrávku na zbernici **Voice**; kým Magnetón hovorí, kompresor na zbernici Music stíši hudbu.
- **Nahrávač dabingu** – `tools/dubbing/nahravac_dabingu.html` (otvára sa v Chrome), návod
  v `tools/dubbing/README.md`. Texty načíta zo všetkých `.tres`, zmenený text označí ⚠.
- **Hudba** (autoload `MusicPlayer`, `audio/music/hlavne_menu_song.ogg`) – v hlavnom menu hrá dokola,
  v miestnosti tá istá pieseň oveľa tichšie a po jej dohraní 60 s prestávka.
- **HUD** s panelom inventára a kompasom (A6).
- **Ikonka E v krúžku** (`InteractPrompts`) – ukáže sa, keď je Kubo blízko, nad všetkým, čo sa používa
  klávesom E (tabuľa, predmet na zemi, stojan, istič...). Dvere ju nemajú, lebo sa s kľúčom otvoria samy.
- **Level A1 „Železo alebo nie?“** – celý bádateľský postup (otázka, spätná väzba po pokuse, kartička po otvorení dverí).
- **Level A2 „Prekvapivé kovy“** – medenú, hliníkovú a zlatú bedňu či kocku magnet nepohne, železnú áno:
  železná bedňa zasype jamu, odhad „Ktorú kocku dostaneš magnetom na tlačidlo?“, železná kocka na tlačidle
  otvorí mrežu s kľúčom.
- **Level A3 „Dva magnety“** – bedne-magnety: odhad, čo urobí pól S s pólom S; rovnaké póly sa odpudzujú,
  opačné priťahujú, zboku sa magnet len zatrasie. Dva magnety zasypú jamy v chodbe, ďalší sa odpudí
  na tlačidlo, kľúč (železo) pritiahnu oba póly.
- **Level A4 „Kam až siaha magnet?“** – odhad, či rukavica pôsobí cez meď; pole prejde cez meď, hliník,
  drevo aj zlato, ale nie cez steny. Magnety a malú železnú kocku Kubo posúva cez nemagnetické veci až
  na tlačidlo; keď je o políčko ďalej, ako rukavica siaha, Magnetón vysvetlí dosah.
- **Level A5 „Ktorý magnet je silnejší?“** – meranie Megamagnetu a Drobca sponkou na stupniciach, tabuľa výsledkov
  s otázkou záveru, zámok s kockou a tlačidlom v žliabku, tabuľa Nápoveda; rukavica je vypnutá.
  Magnetón vedie dieťa krok za krokom (ako merať, kam položiť sponku, prečo magnet bedňu drží).
- **Level A6 „Tmavá miestnosť s kompasom“** – vypadol prúd: Kubo zdvihne kompas, otočí ciferník (C) tak,
  aby S bolo pri červenom konci ručičky, a podľa pokynov Magnetóna (sever, západ, juh, východ) prejde
  tmavým bludiskom k ističu. Svetlo otvorí mrežu, pri dverách je magnet – ručička sa pri ňom odkloní
  (odhad, spätná väzba, kartička). Rukavica je vypnutá. Mapa a overenie sú v CLAUDE.md a `poznamky/a6_navrh.md`.
- **Kompas, tma a istič** – kompas v rohu obrazovky počíta pole Zeme a magnetov (`scripts/compass_field.gd`),
  tma s lampou okolo Kuba (`scenes/objects/darkness.tscn`), istič zapína svetlo a mrežu (`circuit_breaker.tscn`).
- **R** = reštart miestnosti. Prehrať sa nedá; keď sa Kubo zasekne
  (nemôže sa pohnúť alebo nastalo známe zaseknutie miestnosti), Magnetón raz poradí stlačiť R.
- **Pauza** (Esc, `scenes/ui/pause_menu.tscn`) – Pokračovať, Reštartovať miestnosť, Hlavné menu;
  ďalšie Esc vráti hru. Funguje aj pri otvorenom dialógu (dabing vtedy stíchne).
- **Obrazovka po dokončení miestnosti** (`scenes/ui/level_complete_menu.tscn`) – po kartičke „Čo si zistil“:
  Ďalšia miestnosť (spustí ju rovno), Zopakovať miestnosť, Hlavné menu. Po A6 tlačidlo Ďalšia miestnosť nie je.
- **Úvodná cutscéna** (`scenes/ui/intro_cutscene.tscn`, video `art/cutscenes/uvod.ogv`) – prehrá sa raz za
  spustenie hry pri vstupe do A1 (Hrať, Pokračovať alebo Výber miestnosti), potom sa spustí A1.
  Po pol sekunde sa dá preskočiť (Enter, medzerník, E, Esc alebo klik myšou).
- **Hlavné menu** – Pokračovať, Hrať (spustí A1), Výber miestnosti, Nastavenia (hlasitosť hudby a efektov,
  celá obrazovka), Autori, Ukončiť; ovláda sa myšou aj klávesnicou.
- **Okno** – hra sa spustí v maximalizovanom okne a obraz (960 × 540) sa plynule zväčší na veľkosť okna;
  F11 prepína celú obrazovku (na Full HD presne 2×).
- **Ukladanie** (`SaveManager`) – postup a nastavenia v `user://save.cfg`. Dokončená miestnosť odomkne ďalšiu.
- **Jednotný vzhľad UI** – `resources/ui_theme.tres`.
- Grafika:
  - **Katka** – podlahy a steny A1–A6 (sady `lvl1`–`lvl6`), bedne (drevo, železo, meď, hliník, magnet),
    malé kocky (železo, meď, hliník, zlato), dvere, mreža, tabuľa, predmety (kľúč, drevená kocka, fľaša,
    sponka, kompas),
  - **Roberta** – Kubo vo 4 smeroch s rukavicou aj bez nej, portréty Magnetóna, úvodná cutscéna.
  - Ostatné je zatiaľ **dočasné** (farebné tvary a placeholdery v `art/placeholders/`): zlatá bedňa,
    tlačidlo, ostatné objekty A5–A6 (stojany, magnety, stupnice, istič, plagát), grafika menu a UI.

### 🔧 Robí sa
- **Katka** – malé kocky v 64 × 64, zlatá bedňa, tlačidlo.
- **Roberta** – animácie Kuba (snímky chôdze a státia).
- **Matej** – záverečný test.
- Ďalšie úlohy sú v zozname nižšie a v GitHub Issues.

### 📋 Ďalej
1. **Záverečný test** (5 otázok, po jednej ku každému bodu štandardu, hviezdy) a **záverečná scéna**
   (zazvoní budík, Kubo sa zobudí).
2. **Grafika:** zlatá bedňa, tlačidlo, objekty A5–A6 (stojany, magnety, stupnice,
   istič, plagát, ciferník kompasu), oprava priepasti, grafika menu a UI (`art/ui/` je prázdny), ikona hry
   (pozri [zoznam pre grafikov](#zoznam-čo-ešte-treba-nakresliť)).
3. **Zvukové efekty** – v hre je zatiaľ len hudba a dabing.
4. **Export do `.exe`** (projekt ešte nemá `export_presets.cfg`) a **testovanie s deťmi**.
5. Mechaniky navyše: držanie pritiahnutej bedne rukavicou, železné piliny.
6. **Bonusy:** strážny robot, denník bádateľa, výber postavy chlapec/dievča.

---

## 3. Tím a úlohy

| Člen | Rola | Na čom robí |
|---|---|---|
| Lubo | programátor | herné mechaniky (mriežka, rukavica, magnety, objekty), levely A1 – A6, export pre Windows, správa repozitára |
| Matej | programátor, SCRUM master | menu a UI, záverečný test, hudba a dabing profesora Magnetóna, dokumentácia v Notione |
| Katka | grafika | herná grafika: dlaždice, steny, bedne podľa materiálu, predmety |
| Roberta | grafika | postavy Kubo a profesor Magnetón a ich animácie, cutscény, UI a logo |

**Úlohy a chyby** evidujeme v **GitHub Issues**: <https://github.com/UCM-MS/Magnetolab/issues>

- Nová úloha alebo nájdená chyba = nový Issue (krátky názov, čo sa stalo, ako to zopakovať).
- Kto na úlohe robí, priradí si ju (Assignees).

---

## 4. Pre programátorov

### Inštalácia
1. **Godot 4.7.2 – štandardná verzia** (nie .NET/C#). Stiahnuť z
   <https://godotengine.org/download/archive/> → 4.7.2 → Windows, *Standard*. Je to jeden `.exe`,
   netreba inštalovať – stačí ho rozbaliť napr. do `C:\Godot\`.
   ⚠️ Používajte všetci **presne rovnakú verziu**, inak Godot mení súbory scén a vznikajú konflikty.
2. **Git** – <https://git-scm.com/download/win> (pri inštalácii stačia predvolené voľby).
3. Prvé nastavenie Gitu (raz, v termináli):
   ```
   git config --global user.name "Meno Priezvisko"
   git config --global user.email "tvoj@email.sk"
   ```

### Naklonovanie a otvorenie
```
git clone https://github.com/UCM-MS/Magnetolab.git
```
1. Spusti Godot → **Import** → vyber súbor `project.godot` v naklonovanom priečinku → **Import & Edit**.
2. Prvé otvorenie chvíľu trvá (Godot si vytvára priečinok `.godot/`).
3. **F5** spustí hru (hlavná scéna je `scenes/ui/main_menu.tscn`), **F6** spustí práve otvorenú scénu.
4. Po spustení skontroluj spodný panel **Output / Debugger** – nesmú tam byť chyby.

### Ovládanie v hre
| Kláves | Akcia |
|---|---|
| WASD / šípky | pohyb (iný smer = najprv len otočenie) |
| Medzerník | rukavica zap / vyp, v dialógu pokračovať |
| Q | prepnúť pól S / J |
| C | otočiť ciferník kompasu (keď ho Kubo nesie) |
| E | interakcia (tabuľa, zdvihnutie predmetu pred sebou, stojan, istič), v dialógu pokračovať; dvere s kľúčom sa otvoria samy |
| Enter | v dialógu pokračovať |
| 1–3 | výber odpovede |
| R | reštart miestnosti (pri zaseknutí ho poradí Magnetón) |
| Esc | pauza (Pokračovať, Reštartovať miestnosť, Hlavné menu), znova Esc = späť do hry |
| F11 | celá obrazovka zap / vyp |
| Šípky + Enter | ovládanie menu, pauzy a obrazovky po dokončení miestnosti (funguje aj myš) |
| Enter / medzerník / E / Esc / myš | preskočiť úvodnú cutscénu |

### Čo si prečítať ako prvé
1. **Dokumentácia v Notione (GDD a TDD)** – pravidlá hry, fyziky a kódu. Pred zmenami v hernej logike si ju prečítaj.
2. **Architektúra mriežky** – hra nepoužíva fyzikálny engine. Každý objekt má pozíciu `Vector2i`
   (políčko), izometria je len vykreslenie. Pohyb je animovaný cez `Tween`.
3. **`scripts/grid_manager.gd`** (autoload `GridManager`) – jediný zdroj pravdy: čo stojí na ktorom
   políčku, kde je podlaha / priepasť, steny a dvere na hranách, prevod políčko ↔ pixely,
   hľadanie prvého objektu v rade (lúč).
4. **`scripts/grid_object.gd`** (`GridObject`) – spoločný základ všetkých objektov na políčku
   (hráč, bedňa, predmet, tabuľa). Dvere a mreža stoja na hrane medzi políčkami –
   ich základ je **`scripts/edge_object.gd`** (`EdgeObject`), pozri [Steny na hranách](#steny-na-hranách).
5. **`scripts/level.gd`** (`Level`) – spoločný skript miestnosti: načíta mriežku, umiestni objekty,
   pospája signály (inventár → HUD, dvere → kartička, bádateľský postup).
6. **`scripts/magnetism.gd`** – všetky fyzikálne pravidlá magnetizmu na jednom mieste.
7. **`scripts/save_manager.gd`** (autoload `SaveManager`) – postup hráča a nastavenia v `user://save.cfg`.
8. **`scenes/ui/main_menu.gd`** – hlavné menu, podobrazovky sú panely v jednej scéne.
9. **`scenes/ui/hud.gd`** – HUD v miestnosti: inventár, kompas, dialógové okno, pauza (Esc)
   a obrazovka po dokončení miestnosti.
10. **`scripts/music_player.gd`** (autoload `MusicPlayer`) – hudba; zbernice Music, SFX a Voice sú
    v `default_bus_layout.tres`.

### Štruktúra priečinkov
```
art/            grafika od grafikov (placeholders/ = dočasné obrázky a šablóny)
  tiles/        dlaždice podlahy a priepasti, atlas; steny/lvlN/ = steny miestnosti AN
  objects/      bedne, kocky, dvere, mreža, tabuľa
  items/        malé predmety
  characters/   Kubo (4 smery, s rukavicou aj bez)
  portraits/    portréty Magnetóna
  cutscenes/    úvodná cutscéna (uvod.ogv)
  ui/           grafika menu a UI (zatiaľ prázdne)
audio/
  music/        hudba (hlavne_menu_song.ogg)
  voice/        dabing Magnetóna: <skupina>/<súbor>__<id strany>.wav, zoznam voice_lines.json
resources/      .tres – dáta: levely, dialógy, predmety, tileset, spoločné texty
  characters/   magneton.tres (meno a portréty profesora)
  items/        druhy malých predmetov (ItemData)
  magnets/      magnety pre stojany (MagnetData: Megamagnet, Drobec)
  level_a1/ ... level_a6/   dáta a dialógy miestností
scenes/
  levels/       level_a1.tscn ... level_a6.tscn, test_room.tscn (skúšobná miestnosť)
  objects/      player, box, item, door, gate, pressure_plate, magnet_stand, info_sign, trigger_zone ...
                (+ ich skripty .gd)
  ui/           main_menu, hud, dialog_box, pause_menu, level_complete_menu, intro_cutscene, compass
scripts/        spoločné skripty: GridManager, SaveManager, MusicPlayer, GridObject, Level, Magnetism,
                dátové triedy
tools/          EditorScripty (atlas dlaždíc, značky stien); dubbing/ = nahrávač dabingu
```

### Vzhľad UI (Theme)
Vzhľad tlačidiel, panelov a textu je na jednom mieste, v `resources/ui_theme.tres`, a platí pre celú hru
(`Project Settings → GUI → Theme → Custom`). Do scén preto nepíšeme vlastné farby ani štýly.

Výmena dočasného vzhľadu za obrázky z `art/ui/`:
1. Otvor `ui_theme.tres` a vyber štýl (napr. `Button → normal`).
2. Namiesto `StyleBoxFlat` zvoľ **New StyleBoxTexture**, vlož obrázok a do `Texture Margins` zadaj veľkosť rohov.
3. Do `Content Margins` zadaj rovnaké okraje textu, aké mal pôvodný štýl (tlačidlo: 16 a 8).

Pri `focus` (výber klávesnicou) použi `button_hover.png` – kreslí sa cez bežné tlačidlo. Pozadie a nadpis
sú v `main_menu.tscn` (`Background`, `Title`) a ikonu zámku nastavíš v `Lock Icon` na uzle `MainMenu`.

### Konvencie kódu
- GDScript so **statickým typovaním**: `var speed: float = 2.0`, `func move(dir: Vector2i) -> void`.
- `snake_case` pre súbory, premenné a funkcie, `PascalCase` pre `class_name`.
- Krátke komentáre **po slovensky**, malé jasné funkcie, žiadne „magické čísla“ (pomenované konštanty).
- `@export` pre veci, ktoré sa nastavujú v editore (materiál, pól...).
- Objekty spolu komunikujú cez **signály**, nie cez pevné cesty k uzlom.
- Texty pre hráča **nikdy natvrdo v kóde** – patria do `.tres` súborov.
- **Texty sa píšu rovno ako finálne** – spisovná slovenčina, pre deti 4. ročníka, hlasom profesora
  Magnetóna (krátko, jednoducho, oslovuje Kuba), **bez hranatých zátvoriek** a označenia „dočasný“.
  Matej ich nahrá presne tak, ako sú. **Zmena textu, ktorý už má nahrávku, = nahrať ho znova**
  (nahrávač ukáže ⚠) – preto ju vždy napíš do správy k commitu / do Issue. Id strany (`sub_resource`)
  ani názov `.tres` nemeň, podľa nich hra nájde nahrávku.
- Viac v TDD v Notione.

### Ako sa robí nový level
1. Skopíruj priečinok dát (napr. `resources/level_a1/` → `resources/level_a2/`) a uprav texty:
   - `level_a2.tres` (`LevelData`) – názov, `guess_check_item` (predmet, ktorého prvé pritiahnutie je pokus),
     `guess_feedback` (spätná väzba pre každú možnosť, index od 0), `info_card` (kartička „Čo si zistil“),
   - dialógy `DialogData` (otázka „odhadni“ je strana s `options`).
2. Vytvor scénu `scenes/levels/level_a2.tscn` s rovnakou stavbou ako `level_a1.tscn`:
   koreňový `Node2D` so skriptom `level.gd`, pod ním `Room` (TileMapLayer s tilesetom),
   `Walls` (značky priečok), `Objects` (hráč a objekty, Y Sort), `Triggers`, `Camera2D`, `HUD`.
3. V koreňovom uzle nastav v Inspectore `room_layer`, `wall_layer`, `player`, `hud` a `level_data`.
4. Do `Room` nakresli len podlahu a priepasti (steny nie – obvod sa dopočíta), priečky značkami
   do `Walls` (pozri nižšie); objekty vlož ako inštancie scén z `scenes/objects/`.
5. V `LevelData` nastav `next_level_id` (miestnosť, ktorá sa po dokončení odomkne). Výber miestnosti
   hľadá scénu podľa názvu: `A2` → `scenes/levels/level_a2.tscn`.
6. Spusti scénu (F6) a skontroluj, či v konzole nie sú chyby.
7. **Zaseknutia:** ak sa miestnosť dá dostať do stavu, z ktorého sa nedá vyjsť bez R, pridaj pod uzol
   `StuckWatches` (obyčajný `Node`) inštanciu `scenes/objects/stuck_watch.tscn` a pod ňu podmienky
   `stuck_condition.tscn` (objekt `target` – prázdny = Kubo – na políčkach `cells`, prípadne `in_pit` =
   bedňa spadla do jamy). Rada príde, keď platia **všetky** podmienky jedného `StuckWatch`. Uväzneného
   Kuba (nemôže kráčať ani tlačiť) netreba zapisovať – to level zistí sám. Podmienky musia platiť len
   v naozaj zaseknutých stavoch – overujú sa prehľadaním stavov (pozri A1, A4). Ak sa dá, je lepšie
   zaseknutie odstrániť úpravou mapy (A2: priečky okolo výklenku železnej bedne).

Po otvorení dverí a zatvorení kartičky sa ukáže obrazovka po dokončení miestnosti (Ďalšia miestnosť,
Zopakovať miestnosť, Hlavné menu). Ďalšia miestnosť = `next_level_id`; ak jej scéna neexistuje, tlačidlo sa nezobrazí.

### Steny na hranách
Stena nie je políčko, ale **hrana medzi dvoma susednými políčkami** (ako v hre The Sims).
- **Obvod miestnosti sa nekreslí** – dopočíta sa z podlahy: stenu dostane každá hrana medzi
  podlahou (alebo priepasťou) a prázdnom. Vzadu (na obrazovke hore vľavo a hore vpravo) je
  vysoká stena, vpredu nízky lem, ktorý nezakrýva Kuba ani bedne. Vysoká stena je len na
  zadnom okraji celého levelu. Okolo prázdna vo vnútri levelu (napr. pri chodbe v A3) je
  stena za podlahou vo výške priečky a stena pred podlahou nízky lem, aby nič nezakrývali.
- **Priečky vo vnútri miestnosti** sa kreslia značkami do vrstvy `Walls` (návod nižšie).
- Stena zastaví hráča, posun bedne (rukavicou, magnetom aj rukou) aj lúč rukavice.
- **Zadné steny musia byť rovné, bez schodov** – inak by vysoká stena zakrývala podlahu.
  (Napr. v A1 je výklenok s priepasťou dotiahnutý až k zadnej stene.)
- **Dvere** (`scenes/objects/door.tscn`) a **mreža** (`scenes/objects/gate.tscn`) stoja na hrane.
  Položíš ich na **políčko podlahy pred nimi** a v Inspectore vyberieš stranu `Side`
  (UP = hrana smerom W, LEFT = smerom A...). Pri štarte sa samy prichytia na stred hrany.
  - Dvere patria **len do zadnej steny – strana UP alebo LEFT** (inak vypíšu varovanie).
  - Mreža môže byť na **ľubovoľnej hrane**, aj v priečke vo vnútri miestnosti.
    Tlačidlu (`PressurePlate`) nastav v Inspectore pole `Gate`.
  - Zatvorené dvere a mreža sú ako stena, otvorené pustia hráča aj lúč.
- Steny kreslí `scenes/objects/room_walls.gd`: obrázkami zo sady miestnosti
  (`LevelData.wall_art_set`, napr. `lvl1` = `art/tiles/steny/lvl1/`), kus bez obrázka
  (a miestnosti bez sady, napr. test_room) dočasnými tvarmi. Výšky stien (zadná, lem, priečka)
  sú konštanty na začiatku toho súboru.

### Ako nakresliť stenu v editore
Stena stojí na **hrane** medzi dvoma políčkami. Kreslí sa značkou do vrstvy `Walls`.
Obvod miestnosti sa nekreslí (dopočíta sa z podlahy) – značky len pre **priečky vnútri**.

**Raz pre každý level (ak ešte nemá vrstvu Walls):**
1. Otvor scénu levelu (napr. `scenes/levels/level_a2.tscn`).
2. V paneli **Scene** klikni pravým na koreňový uzol (napr. `LevelA2`) → **Add Child Node**
   → vyhľadaj **TileMapLayer** → **Create**. Premenuj ho na `Walls` (F2).
3. Presuň `Walls` v strome hneď pod uzol `Room` (ťahaním myšou).
4. Vyber `Walls`. V **Inspectore** pri **Tile Set** klikni na šípku → **Load** →
   `res://resources/wall_edges_tileset.tres`.
5. Vyber koreňový uzol levelu. V Inspectore pri **Wall Layer** klikni **Assign** a vyber
   `Walls`. (Bez toho hra značky ignoruje.)

**Kreslenie steny:**
1. Vyber uzol `Walls`. Dole sa otvorí panel **TileMap** – záložka **Tiles**.
2. Vľavo vyber jedinú zdrojovú kartu, vpravo uvidíš 6 značiek:
   - 1. (čiara hore vľavo „/“) = **ľavá hrana** – stena medzi políčkom a jeho susedom
     vľavo hore (kláves A),
   - 2. (čiara hore vpravo „\“) = **horná hrana** – stena medzi políčkom a susedom vpravo
     hore (kláves W),
   - 3. (obe čiary) = **roh** – obe hrany naraz,
   - 4.–6. (prerušovaná čiara) = to isté pre **nízku priečku** – vysoká ako predný lem (8 px),
     nezakryje, čo je za ňou (v A5 žliabok s kockou a tlačidlom, v A2 železnú bedňu vo výklenku). **Nízka priečka sa správa ako stena**
     (Kubo, bedne ani pole magnetu cez ňu neprejdú), preto ju dávaj len tam, kde cez ňu nemá
     nič viditeľne prechádzať – inak by hráč čakal, že ju prekročí.
3. Hore v paneli zvoľ nástroj **Paint** (ceruzka, kláves D) a klikni na políčko.
   Purpurová čiara ukazuje, kde bude stena.
4. **Stena vpravo dole alebo vľavo dole od políčka** sa kreslí na **suseda**: stena medzi
   (5,2) a (6,2) = ľavá hrana políčka (6,2); stena medzi (5,2) a (5,3) = horná hrana (5,3).
5. Zmazanie: pravé tlačidlo myši na značke (alebo nástroj **Eraser**, kláves E).
6. Ulož scénu (Ctrl+S) a spusti ju (F6). V hre sa purpurové značky skryjú a namiesto nich
   sa nakreslia skutočné steny.

Súradnice políčka pod myšou ukazuje panel TileMap vľavo dole. Ak TileSet so značkami
chýba alebo sa má zmeniť ich vzhľad, otvor `tools/build_wall_markers.gd` a daj
**File > Run** (Ctrl+Shift+X).

### Práca s AI asistentom
- Zadávaj malé kroky (jeden objekt / jedna funkcia), potom hru spusti a over.
- Pred commitom si prečítaj, čo AI zmenila (`git diff`). Pozri aj časť [Použitie AI](#8-použitie-ai).

---

## 5. Pre grafikov

### Štýl a technické pravidlá
- **Izometria 2:1** – jedna dlaždica podlahy je kosoštvorec **64 × 32 px** (2 px do šírky, 1 px do výšky).
- **Formát: PNG s priehľadným pozadím** (bez bieleho pozadia okolo predmetu).
- Pohľad zhora-zboku, rovnaký uhol pre všetky objekty. Svetlo **zľava hore**: vrch objektu najsvetlejší, ľavá stena stredná, pravá najtmavšia.
- Kreslí sa **4× väčšie** (napr. dlaždica 256 × 128 px, postava 256 × 256 px) a pred exportom sa obrázok zmenší na rozmer pre hru.
- Štýl: **kreslený 2D**, jednoduché čisté tvary, výrazný tmavý obrys, ploché farby s 2 – 3 odtieňmi, bez textúr.
- Paleta materiálov a pólov (podrobne v ADD v Notione): drevo `#b9814a`, železo `#5b616c`, hliník `#cfd4da`,
  meď `#d07a3e`, pól S `#d92b25`, pól J `#2457e6`.

### Čo treba nakresliť

| Čo | Rozmery | Pravidlá |
|---|---|---|
| **Dlaždice podlahy** | 64 × 32 px | kosoštvorec presne na hranu, vzor musí nadväzovať na susedné dlaždice |
| **Steny, dvere, mreža** | pozri nižšie | stoja na **hrane** medzi políčkami – [vlastné zadanie](#steny-dvere-a-mreža-na-hranách) |
| **Priepasť** | 64 × 32 px | musí byť jasne odlíšená od podlahy (hráč na ňu nemôže vstúpiť) |
| **Bedne** | 64 × 64 px | stoja na jednom políčku, spodok sedí na kosoštvorci 64 × 32 |
| **Kubo** | 64 × 64 px, chodidlá na strede políčka | 4 diagonálne smery (pozri nižšie) |
| **Kľúč a malé predmety** | 32 × 32 px | ten istý obrázok sa použije na zemi aj v inventári |
| **Portréty Magnetóna** | 128 × 128 px | 3 výrazy: neutral, happy, surprised |
| **Ikony HUD / inventára** | 32 × 32 px (slot má 40 × 40) | čitateľné aj v malej veľkosti |
| **Stavy rukavice** | 32 × 32 px (ikona v HUD) | vypnutá, zapnutá S, zapnutá J |

**Bedne podľa materiálu** – musia sa dať na prvý pohľad rozlíšiť (hráč podľa toho rieši hádanky):
- drevo (dá sa tlačiť rukou), železo, **magnet** (S na jednej strane, J na opačnej), hliník, meď,
  prípadne plast (v kóde existuje).
- Póly: dohodnutá farba **S = červená, J = modrá** (tak sú aj v kóde) + písmeno S / J na bedni.
- Hliník (svetlosivý `#cfd4da`) a železo (tmavosivé `#5b616c`) sa nesmú pliesť – odlišujú sa farbou z palety.

**Kubo v 4 diagonálnych smeroch** – hráč sa na mriežke hýbe v 4 smeroch, ktoré na obrazovke
vyzerajú šikmo: hore-vpravo, dole-vpravo, dole-vľavo, hore-vľavo. Každý smer = jeden obrázok,
zvlášť bez rukavice (`kubo_<smer>.png`) a s rukavicou (`kubo_glove_<smer>.png`). Hotové sú všetky 4 smery.

**Malé predmety, ktoré už sú v hre:** železný kľúč, drevená kocka, plastová fľaša, sponka a kompas
(od grafičky); magnety Megamagnet a Drobec majú zatiaľ dočasné ikony.

### Zoznam: čo ešte treba nakresliť
Prehľad podľa priority. **Kotva** = bod obrázka (od ľavého horného rohu), ktorý hra položí
na stred políčka; pri bedniach a postave je to stred podstavy, rovnako ako v `box_iron.png`.
Stĺpec **Šablóna** hovorí, či už existuje obrázok v presnom rozmere na prekreslenie.
Šablóny sú v `art/placeholders/steny/` (steny, dvere, mreža) a `art/placeholders/sablony/`:
- `objekt_64x64.png` – Kubo, bedne, kocky, tabuľa...: sivý obrys políčka, na ktorom objekt stojí,
  a purpurová kotva (32, 48) v jeho strede,
- `dlazdica_64x32.png` – dlaždice a veci ležiace na podlahe (tlačidlo): obrys kosoštvorca, kotva (32, 16),
- `predmet_32x32.png` – malé predmety (kľúč, sponka...): sivý obrys je tieň, ktorý pod predmet
  kreslí hra, kotva (16, 28) (obrázok predmetu je v hre posunutý o 12 px nad stred políčka).

Sivý obrys aj purpurový pixel slúžia len na orientáciu – pred odovzdaním ich premaľujte alebo zmažte.
Rozmer obrázka sa nesmie zmeniť.
Hotové obrázky sú na konci zoznamu.

#### 1. Teraz – vidno v A1 až A4

| Čo | Súbory | Rozmer, kotva | Kam | Šablóna | Miestnosť |
|---|---|---|---|---|---|
| ✅ **Kubo** (hotový) – 4 smery, s rukavicou aj bez nej | `kubo_up_right.png`, `kubo_down_right.png`, `kubo_down_left.png`, `kubo_up_left.png`, `kubo_glove_<smer>.png` | 64 × 64, kotva (32, 48) = medzi chodidlami | `art/characters/` | áno, `sablony/objekt_64x64.png` | všetky |
| ✅ **Medená bedňa** (hotová) | `box_copper.png` | 64 × 64, kotva (32, 48) | `art/objects/` | áno, `sablony/objekt_64x64.png` (tvar ako `box_iron.png`) | A2 |
| ✅ **Hliníková bedňa** (hotová) – nesmie sa pliesť so železnou | `box_aluminium.png` | 64 × 64, kotva (32, 48) | `art/objects/` | áno, `sablony/objekt_64x64.png` (tvar ako `box_iron.png`) | A2 |
| **Zlatá bedňa** – jasne žltá, nie ako meď (zlatá malá kocka už je, bedňa chýba) | `box_gold.png` | 64 × 64, kotva (32, 48) | `art/objects/` | áno, `sablony/objekt_64x64.png` (tvar ako `box_iron.png`) | A4 |
| **Malé kocky** – medená, zlatá, železná (zlatá jasne žltá, nie ako meď). ✅ medená, železná, hliníková a zlatá sú hotové, ale v 128 × 128 (hra ich zmenšuje na polovicu) – prosíme ešte verziu 64 × 64 | `cube_copper.png`, `cube_gold.png`, `cube_iron.png`, `cube_aluminium.png` | 64 × 64, kocka polovičná (asi 32 px široká), kotva (32, 48) | `art/objects/` | áno, `sablony/objekt_64x64.png` | A2 |
| **Tlačidlo na podlahe** – nestlačené a stlačené | `pressure_plate.png`, `pressure_plate_pressed.png` | 64 × 32, kotva (32, 16); leží na podlahe, nesmie prečnievať z kosoštvorca | `art/objects/` | áno, `sablony/dlazdica_64x32.png` | A2, A3 |
| ✅ **Tabuľa** (hotová; zatiaľ ju používa aj plagát v A6) | `info_sign.png` | 64 × 64, kotva (32, 48) | `art/objects/` | áno, `sablony/objekt_64x64.png` | A1, A2, A3 |
| **Oprava priepasti** – medzi susednými políčkami priepasti sú biele okraje (vidno v A1 aj pri jamách v A2) | `abyss.png` | 64 × 32, kotva (32, 16); okraj kosoštvorca bez bieleho lemu, aby susedné políčka splynuli | `art/tiles/` | áno, `sablony/dlazdica_64x32.png` (alebo prekresliť existujúci) | A1, A2, A3 |
| ✅ **Dvere** zatvorené / otvorené (hotové) | `door_closed.png`, `door_open.png` | 32 × 64, kotva (16, 56) | `art/objects/` | áno, `art/placeholders/steny/` | všetky |
| ✅ **Mreža** zatvorená / otvorená (hotová; `gate_open.png` má na okrajoch 27 takmer priehľadných pixelov – v hre ich nevidno, pri ďalšej úprave ich stačí zmazať) | `gate_closed.png`, `gate_open.png` | 32 × 64, kotva (16, 56) | `art/objects/` | áno, `art/placeholders/steny/` | A2 – A6 |
| ✅ **Zadná stena** „/“ a „\“ (hotová pre A1–A6, sady `lvl1`–`lvl6`) | `wall_back_slash_lvlN.png`, `wall_back_backslash_lvlN.png` | 36 × 82, kotva „/“ (20, 74), „\“ (16, 74) | `art/tiles/steny/lvlN/` | áno, `art/placeholders/steny/` | A1, A2, A3 |
| ✅ **Lem** (hotový pre A1–A6) (nízka predná stena); rovnaký obrázok použije aj **nízka priečka** (A2, A5, hra ju posunie na stred hrany, „/“ zrkadlí ako lem) – nový obrázok netreba | `wall_trim_lvlN.png` | 36 × 26, kotva (20, 16) | `art/tiles/steny/lvlN/` | áno, `art/placeholders/steny/` | A1, A2, A3, A5 |
| ✅ **Priečka** „/“ a „\“ (hotová pre A1–A6) | `wall_partition_slash_lvlN.png`, `wall_partition_backslash_lvlN.png` | 36 × 42, kotva (18, 33) | `art/tiles/steny/lvlN/` | áno, `art/placeholders/steny/` | A1, A2, A3 |
| ✅ **Stĺpiky** vysoký, nízky, k priečke (hotové pre A1–A6) | `post_high_lvlN.png`, `post_low_lvlN.png`, `post_partition_lvlN.png` | 16 × 74 / 16 × 18 / 16 × 34 | `art/tiles/steny/lvlN/` | áno, `art/placeholders/steny/` | A1, A2, A3 |
| ✅ **Bedňa-magnet** (hotová) – tyčový magnet: polovica S červená, polovica J modrá + písmená; 4 natočenia podľa strany s pólom S (písmená sa nesmú zrkadliť) | `box_magnet_s_up.png`, `box_magnet_s_right.png`, `box_magnet_s_down.png`, `box_magnet_s_left.png` | 64 × 64, kotva (32, 48) | `art/objects/` | áno, `sablony/objekt_64x64.png` | A3 |
| *Voliteľné:* **nápis VÝCHOD alebo svetlo nad dverami**, aby boli dvere vidieť aj spoza bedne | `exit_sign.png` | upresní sa (patrí na zadnú stenu nad dvere, nie na krídlo – nezrkadlí sa) | `art/objects/` | nie | A1, A2 |

Podrobnosti k stenám, dverám a mreži sú v časti [Steny, dvere a mreža](#steny-dvere-a-mreža-na-hranách).

#### Animácia Kuba (nepovinné snímky)
Kubo sa hýbe aj bez ďalších obrázkov: pri kroku poskočí (3 px, tieň sa zmenší), pri státí dýcha
(o 1 px hore a späť), pri otočení a zdvihnutí predmetu poskočí, do bedne sa oprie a pri pôsobení
rukavice ho magnet trochu potiahne dopredu (priťahovanie) alebo odtlačí dozadu (odpudzovanie);
rukavica pri zapnutí a prepnutí pólu zablikne. Hra posúva celý obrázok len o celé pixely.

Kto chce, môže dokresliť **snímky** – hra ich nájde sama podľa mena, programátor nič nemení:

| Čo | Súbory | Poznámka |
|---|---|---|
| Chôdza | `kubo_<smer>_walk_1.png`, `kubo_<smer>_walk_2.png`... | prehráva sa 12 snímok/s, kým Kubo kráča |
| Státie (dýchanie, žmurknutie) | `kubo_<smer>_idle_1.png`, `_idle_2.png`... | 3 snímky/s, keď Kubo chvíľu stojí; vtedy sa obrázok už neposúva o pixel |
| Rukavica k snímkam | `kubo_glove_<smer>_walk_1.png`... (rovnaké čísla) | ak ruka s rukavicou na snímke inde, nakreslite aj tú; chýbajúca = základná rukavica smeru |

- `<smer>` = `down_right`, `up_right`, `down_left`, `up_left` (ako základné obrázky). Smer doľava bez
  vlastných obrázkov sa zrkadlí z doprava – aj so snímkami.
- Rozmer a kotva rovnaké ako základný obrázok (64 × 64, chodidlá na (32, 48)), čísla od 1 bez
  medzier (hra skončí pri prvom chýbajúcom čísle), najviac 16 snímok. Priečinok `art/characters/`.
- Poskok pri kroku robí hra, na snímkach chôdze nechajte chodidlá na rovnakej výške.

#### 2. Neskôr – A4 až A6 a doplnky
Tieto miestnosti a prvky sa ešte navrhujú. Kde je rozmer „upresní sa“, dohodnite ho s programátorom,
až bude jasná mechanika.

| Čo | Súbory | Rozmer, kotva | Kam | Šablóna | Miestnosť |
|---|---|---|---|---|---|
| **Obrazovka na stene s Magnetónom** – podľa príbehu hovorí z obrazoviek na stenách | `wall_screen.png` | upresní sa (bude v zadnej stene podobne ako dvere) | `art/objects/` | nie | všetky |
| **Magnetický kotúč** | `magnet_disc.png` | upresní sa (asi 32 × 32) | `art/objects/` | nie | A3 |
| **Istič** – skrinka na stene s pákou (zapnutý / vypnutý, hra zatiaľ kreslí zelené a červené svetielko) | `circuit_breaker_on.png`, `circuit_breaker_off.png` | 64 × 64, kotva (32, 48) | `art/objects/` | áno, `sablony/objekt_64x64.png` | A6 |
| **Plagát** mladého profesora Magnetóna (vtipný, „viac vlasov, menej magnetov“) – zatiaľ ho kreslí tabuľa | `poster_magneton.png` | 64 × 64, kotva (32, 48) | `art/objects/` | áno, `sablony/objekt_64x64.png` | A6 |
| **Ciferník kompasu v HUD** – elipsa 2 : 1 s písmenami S, V, J, Z a ručička (červený a modrý koniec); hra ho otáča | upresní sa | asi 128 × 64 | `art/ui/` | nie | A6 |
| **Železné piliny** – ukazujú magnetické pole na podlahe | `iron_filings.png` (prípadne viac hustôt) | 64 × 32, kotva (32, 16) | `art/objects/` | áno, `sablony/dlazdica_64x32.png` | A4 |
| **Stojan na magnet** – prázdny (magnet sa kreslí zvlášť navrch) | `magnet_stand.png` | 64 × 64, kotva (32, 48) | `art/objects/` | áno, `sablony/objekt_64x64.png` | A5 |
| **Megamagnet** – veľký magnet ležiaci na stojane, polovica S červená, polovica J modrá + písmená | `magnet_mega.png` | 64 × 64, kotva (32, 48); kreslite ho vo výške vrchu stojana | `art/objects/` | áno, `sablony/objekt_64x64.png` | A5 |
| **Drobec** – malý magnet na stojane, rovnaké farby ako Megamagnet, len menší (asi 60 %) | `magnet_drobec.png` | 64 × 64, kotva (32, 48); vo výške vrchu stojana | `art/objects/` | áno, `sablony/objekt_64x64.png` | A5 |
| **Ikony magnetov v inventári** – Megamagnet a Drobec (musia sa dať rozlíšiť) | `item_magnet_mega.png`, `item_magnet_drobec.png` | 32 × 32 | `art/items/` | áno, `sablony/predmet_32x32.png` | A5 |
| ✅ **Sponka** (železná, hotová) – na zemi aj v inventári | `item_paperclip.png` | 32 × 32, kotva (16, 28) | `art/items/` | áno, `sablony/predmet_32x32.png` | A5 |
| **Stupnica** – políčko na podlahe, čísla 1–5 dopisuje hra (nechajte stred voľný) | `scale_tile.png` | 64 × 32, kotva (32, 16) | `art/objects/` | áno, `sablony/dlazdica_64x32.png` | A5 |
| **Žliabok zámku** – tmavé políčko, po ktorom sa posúva kocka (čísla 1–2 dopisuje hra; na čísle 1 leží tlačidlo – číslo musí byť vidieť aj s ním) | `groove_tile.png` | 64 × 32, kotva (32, 16) | `art/objects/` | áno, `sablony/dlazdica_64x32.png` | A5 |
| **Závora** (železná, leží v žliabku) – len test_room, v A5 ju nahradila malá železná kocka (`cube_iron.png`) | `lock_bolt.png` | 64 × 64, kotva (32, 48) | `art/objects/` | áno, `sablony/objekt_64x64.png` | test_room |
| **Koľajnica** – políčko, po ktorom prejde len bedňa; 2 smery („/“ a „\“) | `rail_slash.png`, `rail_backslash.png` | 64 × 32, kotva (32, 16) | `art/objects/` | áno, `sablony/dlazdica_64x32.png` | A5 |
| **Tabuľa výsledkov** – nápisy „Megamagnet: ?“ / „Drobec: 2“ píše hra (voľná plocha asi 80 × 30 px) | `results_board.png` | 96 × 64, kotva (48, 48) | `art/objects/` | nie (širšia ako `sablony/objekt_64x64.png`) | A5 |
| ✅ **Kompas** – predmet na zemi a v inventári (hotový; ciferník v HUD je v tabuľke zvlášť) | `item_compass.png` | 32 × 32, kotva (16, 28) | `art/items/` | áno, `sablony/predmet_32x32.png` | A6 |

#### 3. UI a ostatné

| Čo | Súbory | Rozmer | Kam | Šablóna | Kde sa používa |
|---|---|---|---|---|---|
| ✅ **Portréty Magnetóna** (hotové) – neutral, happy, surprised | `magneton_neutral.png`, `magneton_happy.png`, `magneton_surprised.png` | 128 × 128 | `art/portraits/` | dočasné SVG v `art/placeholders/` (len ukážka, nie šablóna) | všetky dialógy |
| **Stav rukavice** – vypnutá, S, J (dnes farebný krúžok nad Kubom) | `glove_off.png`, `glove_s.png`, `glove_j.png` | 32 × 32 | `art/ui/` | nie | všetky – **vidno už v A1 a A2** |
| **Políčko inventára** (NinePatch) | `inventory_slot.png` | 64 × 64, rohy 12 px (v hre slot 40 × 40, ikona 32 × 32) | `art/ui/` | nie | všetky |
| **Panel / okno** (dialógy, nastavenia) | `panel.png` | 96 × 96, rohy 24 px | `art/ui/` | nie | menu, dialógy |
| **Tlačidlá** – 4 stavy | `button_normal.png`, `button_hover.png`, `button_pressed.png`, `button_disabled.png` | 64 × 64, rohy 16 px | `art/ui/` | nie | menu, dialógy (odpovede) |
| **Pozadie menu** | `menu_background.png` | 960 × 540 | `art/ui/` | nie | hlavné menu |
| **Logo** MagnetoLab | `logo.png` | približne 480 × 150 | `art/ui/` | nie | hlavné menu |
| **Zámok** na zamknutej miestnosti | `icon_lock.png` | 32 × 32 | `art/ui/` | dočasné `art/placeholders/lock.svg` | výber miestnosti |
| **Písmo** so slovenskou diakritikou | `game_font.ttf` / `.otf` | – | `art/ui/` | – | celé UI |
| **Ikona hry** (súbor .exe, dnes logo Godotu) | `app_icon.png` | 256 × 256 | `art/ui/` | nie | Windows |
| **Hviezdy** výsledku záverečného testu | `star_full.png`, `star_empty.png` | 32 × 32 | `art/ui/` | nie | záverečný test (plná verzia) |
| **Cutscény** – ✅ úvod (Kubo zaspí) je hotový ako video `uvod.ogv` (Theora, 1528 × 1080, 7,9 s); chýba záver (budík, Kubo sa zobudí) | `uvod.ogv`, záver upresní sa | – | `art/cutscenes/` | nie | úvod pred A1, záver po A6 |
| **Strážny robot** (4 smery) | `robot_*.png` | 64 × 64, kotva (32, 48) | `art/characters/` | áno, `sablony/objekt_64x64.png` | bonus |

Podrobnosti k tlačidlám, panelom a pozadiu sú v časti [Grafika menu](#grafika-menu).

**Toto kreslí hra sama, netreba kresliť:** zvýraznenie políčok lúča rukavice, tiene pod
Kubom a predmetmi, stenu nad dverami (berie sa z obrázka zadnej steny), orezanie bedne
padajúcej do jamy. Spúšťacie oblasti dialógov sú v hre neviditeľné.

#### Hotové – už je v hre

| Obrázok | Rozmer | Kde |
|---|---|---|
| `art/tiles/floor_2.png` – podlaha | 64 × 32 | A1 |
| `art/tiles/abyss.png` – priepasť a jama | 64 × 32 | A1, A2, A3, A4 |
| `art/tiles/floor.png` – podlaha s magnetom | 64 × 32 | pripravená (zatiaľ ju nepoužíva žiadna miestnosť) |
| `art/tiles/floor_a2.png` – podlaha A2 (šachovnica) | 64 × 32 | A2 |
| `art/tiles/floor_a3.png` – podlaha A3 (drevo) | 64 × 32 | A3 |
| `art/tiles/floor_a4.png`, `floor_a5.png`, `floor_a6.png` – podlahy A4 (sivá), A5 (sivozelená), A6 (fialová) | 64 × 32 | A4, A5, A6 |
| `art/tiles/steny/lvl1/` – `lvl6/` – steny a stĺpiky (sady po miestnostiach, pozri [Sady stien](#sady-stien-po-miestnostiach)) | podľa tabuľky stien | A1 – A6 |
| `art/objects/box_wood.png` – drevená bedňa | 64 × 64 | A1, A4 |
| `art/objects/box_iron.png` – železná bedňa | 64 × 64 | A1, A2, A5 (len veľká bedňa bez pólu) |
| `art/objects/box_copper.png`, `box_aluminium.png` – medená a hliníková bedňa | 64 × 64 | A2, A4 |
| `art/objects/box_magnet_s_up.png` ... `box_magnet_s_left.png` – bedňa-magnet (4 natočenia) | 64 × 64 | A3, A4, A6 |
| `art/objects/cube_iron.png`, `cube_copper.png`, `cube_gold.png`, `cube_aluminium.png` – malé kocky (zatiaľ 128 × 128, hra ich zmenšuje na polovicu) | 128 × 128 | železná A2, A4, A5; medená a zlatá A2; hliníková zatiaľ nikde |
| `art/objects/door_closed.png`, `door_open.png` – dvere | 32 × 64 | všetky |
| `art/objects/gate_closed.png`, `gate_open.png` – mreža | 32 × 64 | A2 – A6 |
| `art/objects/info_sign.png` – tabuľa | 64 × 64 | všetky (aj plagát v A6) |
| `art/items/item_key.png` – železný kľúč | 32 × 32 | všetky (na zemi aj v inventári) |
| `art/items/item_wood_cube.png` – drevená kocka | 32 × 32 | A1 |
| `art/items/item_bottle.png` – plastová fľaša | 32 × 32 | A1 |
| `art/items/item_paperclip.png` – železná sponka | 32 × 32 | A5 (na zemi, na stupnici aj v inventári) |
| `art/items/item_compass.png` – kompas | 32 × 32 | A6 (na zemi aj v inventári) |
| `art/characters/kubo_<smer>.png`, `kubo_glove_<smer>.png` – Kubo bez rukavice a s ňou (4 smery) | 64 × 64 | všetky |
| `art/portraits/magneton_neutral.png`, `_happy.png`, `_surprised.png` – portréty Magnetóna | 128 × 128 | všetky dialógy |
| `art/cutscenes/uvod.ogv` – úvodná cutscéna | video 1528 × 1080 | pred A1 |

`art/tiles/wall.png` je hotový, ale steny sa už nekreslia dlaždicami, takže sa v hre neukáže.

### Steny, dvere a mreža (na hranách)
Stena nie je dlaždica, ale stojí na **hrane** medzi dvoma políčkami (ako v hre The Sims).
Jedna hrana políčka je na obrazovke šikmá čiara **32 px na šírku a 16 px na výšku**.
Hrany majú dve orientácie: **„/“** (ľavá zadná stena miestnosti) a **„\“** (pravá zadná stena).
Steny všetkých miestností A1–A6, dvere a mreža už sú z obrázkov.

**Kotva** je bod, ktorý hra položí na stred hrany na podlahe (pri stĺpiku na roh políčok).
Podľa neho hra aj rozhoduje, čo sa kreslí pred a čo za (Kubo pred stenou ju prekryje).
Súradnice kotvy sú v obrázku od ľavého horného rohu a platia pre orientáciu „\“;
pri „/“ je obrázok zrkadlový, kotva teda vyjde na x = šírka − x.

**Výšky stien sú návrh** – dočasne 64 / 8 / 24 px, môžete ich zmeniť (programátor upraví
konštanty na začiatku `scenes/objects/room_walls.gd`). Rozmery nižšie sú pre tieto výšky;
pri inej výške sa zmení len výška obrázka a y kotvy.
Stena má hrúbku 4 px do šírky a 2 px do výšky (vidno ju na vrchu steny).

| Kúsok | Rozmer obrázka | Kotva („\“) | Orientácie |
|---|---|---|---|
| **Vysoká zadná stena** – zadný okraj miestnosti, výška 64 px | 36 × 82 px | (16, 74) | **obe** – „/“ aj „\“ (svetlo dopadá na každú inak a ozdoby, napr. nápisy, sa nesmú zrkadliť) |
| **Lem** – nízka predná stena, výška 8 px (nič nezakrýva) | 36 × 26 px | (20, 16) | stačí **jedna**, druhá sa zrkadlí |
| **Priečka** – stena vo vnútri miestnosti, výška 24 px | 36 × 42 px | (18, 33) | **obe** (je výrazná, svetlo dopadá inak) |
| **Stĺpik** – tam, kde stena končí alebo mení smer | 16 × (8 + výška) px: vysoký 16 × 74, nízky 16 × 18, k priečke 16 × 34 | stred kosoštvorca 16 × 8 na spodku: (8, výška + 4) | **jedna** (je súmerný); tri výšky: o 2 px vyšší ako stena (66 / 10 / 26) |
| **Dvere zatvorené** – len v zadnej stene, otvor vysoký 48 px | 32 × 64 px | (16, 56) | stačí **jedna** („\“), druhá sa zrkadlí – bez nápisov na krídle |
| **Dvere otvorené** | 32 × 64 px | (16, 56) | ako zatvorené |
| **Mreža zatvorená** – na ľubovoľnej hrane, výška 48 px | 32 × 64 px | (16, 56) | stačí **jedna**, druhá sa zrkadlí |
| **Mreža otvorená** (mreža vytiahnutá hore alebo zasunutá) | 32 × 64 px | (16, 56) | ako zatvorená |

- Stenu nad dverami (nadpražie, od 48 po 64 px) dokreslí hra z obrázka zadnej steny –
  dvere sa kreslia len do výšky otvoru.
- **Šablóny:** v `art/placeholders/steny/` sú dočasné tvary z hry presne v rozmeroch
  z tabuľky, s rovnakými názvami ako finálne súbory (napr. `wall_back_slash.png`). Šablónu
  stačí otvoriť a prekresliť – **rozmer obrázka a poloha kotvy sa nesmú zmeniť**. Kotva je
  vyznačená jedným purpurovým pixelom; pred odovzdaním ho premaľujte farbou okolia
  (alebo zmažte, ak je mimo tvaru).
- Hotové obrázky **stien a stĺpikov** ukladajte do sady miestnosti `art/tiles/steny/lvlN/`
  (pozri [Sady stien po miestnostiach](#sady-stien-po-miestnostiach)), **dvere a mrežu**
  do `art/objects/` (názvy pozri nižšie).

### Sady stien po miestnostiach
Každá miestnosť môže mať vlastný vzhľad stien. Sada je priečinok `art/tiles/steny/lvlN/`
(N = číslo miestnosti: `lvl1` = A1, `lvl2` = A2...) a **meno súboru obsahuje aj sadu**:
`<kus>_lvlN.png`. Kusy (rozmery a kotvy podľa tabuľky vyššie):

| Kus | Súbor (napr. sada `lvl1`) |
|---|---|
| zadná stena „/“ a „\“ | `wall_back_slash_lvl1.png`, `wall_back_backslash_lvl1.png` |
| priečka „/“ a „\“ | `wall_partition_slash_lvl1.png`, `wall_partition_backslash_lvl1.png` |
| lem (aj nízka priečka; „/“ hra zrkadlí) | `wall_trim_lvl1.png` |
| stĺpiky vysoký, k priečke, nízky | `post_high_lvl1.png`, `post_partition_lvl1.png`, `post_low_lvl1.png` |

- Hotové sady: `lvl1` (A1), `lvl2` (A2), `lvl3` (A3), `lvl4` (A4), `lvl5` (A5), `lvl6` (A6). Ozdoby
  majú `lvl3`, `lvl4` a `lvl5`.
- Chýbajúci kus (alebo obrázok v inom rozmere) hra nakreslí dočasným tvarom, nič sa nepokazí.
- **Ozdobné zadné steny** (kresby, plagáty): `<kus>_lvlN_extraX.png`, X = 1, 2, 3...
  (napr. `wall_back_slash_lvl3_extra1.png`, `wall_back_backslash_lvl3_extra1.png`, najviac extra9). Len zadná
  stena, rovnaký rozmer a kotva ako obyčajná. Hra ich nájde sama podľa mena a v miestnosti
  použije **najviac 2** (každý variant najviac raz, nie vedľa seba, nie pri dverách ani nad nimi).
  **Počet ozdôb sa dá nastaviť pre každú miestnosť** (`wall_decorations_max` v jej `level_xx.tres`,
  −1 = predvolené 2, 0 = žiadne; A5 má 5). Pri nastavenom počte ich hra rozloží rovnomerne po oboch
  zadných stenách, varianty strieda a podľa potreby opakuje, a vynechá úseky, pred ktorými hneď
  stojí objekt alebo priečka, aj krajné úseky pri rohových stĺpikoch.
  Nové varianty (napr. `wall_back_slash_lvl5_extra2.png`) použije sama.
  Ktorý úsek ozdobu dostane, je pevné – pri každom spustení rovnaký.
- Sadu miestnosti nastavuje programátor (`wall_art_set` v `resources/level_xx/level_xx.tres`).

**Otvorené body pre grafičky:**
1. **Výrazný prvok nad dverami** (napr. nápis VÝCHOD alebo svetlo), aby boli dvere vidieť
   aj spoza bedne – v A1 stojí pred dverami železná bedňa a zakryje ich takmer celé.
   Nápis patrí na zadnú stenu nad dvere, nie na krídlo dverí (to sa zrkadlí).

### Kam ukladať a ako pomenovať
Názvy súborov: **malé písmená, bez diakritiky a medzier, slová oddelené podčiarkovníkom** (`snake_case`),
**prípona `.png` malými písmenami** (nie `.PNG`). Meno musí byť **presne podľa zoznamu** – hra hľadá
obrázky podľa mena, `cedula.PNG` alebo `wall_partion_slash1.PNG` nenájde.

```
art/
  tiles/        floor.png, floor_2.png (A1), floor_a2.png ... floor_a6.png (A2 – A6), abyss.png
    steny/lvlN/ steny a stĺpiky miestnosti AN: wall_back_slash_lvlN.png, ...,
                ozdoby wall_back_slash_lvlN_extra1.png (pozri Sady stien po miestnostiach)
                (wall.png a wall_low.png sa v leveloch už nepoužívajú – steny stoja na hranách;
                netreba ich ďalej kresliť, ostávajú len kvôli atlasu)
  objects/      box_wood.png, box_iron.png, box_magnet_s_up.png ... box_magnet_s_left.png,
                box_aluminium.png, box_copper.png, box_gold.png,
                cube_iron.png, cube_copper.png, cube_gold.png, cube_aluminium.png,
                info_sign.png, door_closed.png, door_open.png,
                gate_closed.png, gate_open.png
  characters/   kubo_up_right.png, kubo_down_right.png, kubo_down_left.png, kubo_up_left.png,
                kubo_glove_up_right.png ... (Kubo s rukavicou)
  cutscenes/    uvod.ogv (úvodná cutscéna, video Theora)
  items/        item_key.png, item_wood_cube.png, item_bottle.png,
                item_paperclip.png, item_compass.png ...
  portraits/    magneton_neutral.png, magneton_happy.png, magneton_surprised.png
  ui/           glove_off.png, glove_s.png, glove_j.png, inventory_slot.png, grafika menu (pozri nižšie) ...
  placeholders/ dočasné obrázky – postupne ich nahradíte, potom sa zmažú
    steny/      šablóny stien, stĺpikov, dverí a mreže na prekreslenie (pozri vyššie)
    sablony/    šablóny objektu 64 × 64, dlaždice 64 × 32 a predmetu 32 × 32 (pozri zoznam vyššie)
```
Ak nevieš, kam niečo patrí, opýtaj sa v chate. Obrázky do hry zapojí programátor
(alebo stačí povedať, ktorý placeholder má nový obrázok nahradiť).

**Dlaždice (`art/tiles/`) idú do hry cez atlas.** Hra nečíta `floor.png`, `wall.png`... priamo,
ale jeden poskladaný obrázok `art/tiles/tileset_atlas.png`. Po zmene ktorejkoľvek dlaždice:
1. v Godote otvor `tools/build_tileset_atlas.gd` a daj **File > Run** (atlas sa poskladá
   a TileSet sa sám prispôsobí výške steny),
2. commitni a pushni aj **`tileset_atlas.png`** (spolu s tvojimi obrázkami).

Nová podlaha (napr. `floor_a7.png`) sa pridá do atlasu na koniec (programátor ju dopíše do
`tools/build_tileset_atlas.gd`). Bedne, predmety a steny (`art/objects/`, `art/items/`,
`art/tiles/steny/`) sa načítajú priamo, tam atlas netreba.

### Odporúčanie: nainštalujte si Godot
Stiahnite si **Godot 4.7.2** (pozri [Inštalácia](#inštalácia)) a otvorte projekt. Po uložení PNG do
priečinka `art/` ho Godot sám načíta a uvidíte, ako kresba vyzerá v hre (F5).
Godot pri tom vytvorí súbor `.import` (napr. `box_iron.png.import`) – ten **commitnite spolu s obrázkom**,
ale nič v ňom neupravujte.

### Zvuky
- Formát **OGG** (hudba, dlhšie zvuky) alebo **WAV** (krátke efekty).
- Priečinok `audio/`, pomenovanie tiež `snake_case` (napr. `glove_on.wav`, `door_open.ogg`).
- Zbernice (`default_bus_layout.tres`): **Music** (hudba), **SFX** (efekty), **Voice** (dabing, posiela sa
  do SFX – hlasitosť riadi posuvník efektov). Kým hrá Voice, kompresor na Music stíši hudbu.
- ✅ Hotové:
  - hudba `audio/music/hlavne_menu_song.ogg` – vlastná tvorba Mateja Socháňa (domáce štúdio); hrá v menu
    aj v miestnosti (tam tichšie, s prestávkou),
  - dabing profesora Magnetóna: `audio/voice/` (všetky strany A1–A6 a spoločné texty), nahráva sa nástrojom
    `tools/dubbing/nahravac_dabingu.html`, hlasitosť zjednotená na −18 LUFS.
- Ešte chýba (nahráva Matej, podrobne v GDD v časti Zvuk):
  - hudba: vlastná pieseň pre laboratórium (zatiaľ hrá pieseň z menu), výsledok záverečného testu
  - efekty: klik v menu a v dialógu, kartička „Čo si zistil“ / správna odpoveď, kroky Kuba,
    zapnutie a vypnutie rukavice a prepnutie pólu, priťahovanie a odpudzovanie, tlačenie drevenej bedne,
    náraz bedne, pokus tlačiť ťažkú kovovú bedňu, kľúč a otvorenie dverí, budík

---

## Grafika menu

Menu má zatiaľ dočasný vzhľad. Keď dodáte tieto súbory do `art/ui/`, programátor ich zapojí bez zmeny kódu.

| Súbor | Čo to je | Odporúčaný rozmer | Poznámka |
|---|---|---|---|
| `menu_background.png` | pozadie menu | 960 × 540 px (v hre sa zväčší na veľkosť okna, na Full HD 2×) | stred nechaj pokojný, budú na ňom tlačidlá |
| `logo.png` | logo MagnetoLab | približne 480 × 150 px | priehľadné pozadie |
| `button_normal.png` | tlačidlo – bežný stav | 64 × 64 px | NinePatch, rohy 16 px |
| `button_hover.png` | tlačidlo – vybrané | 64 × 64 px | NinePatch, rohy 16 px |
| `button_pressed.png` | tlačidlo – stlačené | 64 × 64 px | NinePatch, rohy 16 px |
| `button_disabled.png` | tlačidlo – neaktívne | 64 × 64 px | NinePatch, rohy 16 px |
| `panel.png` | panel / okno | 96 × 96 px | NinePatch, rohy 24 px |
| `inventory_slot.png` | políčko inventára | 64 × 64 px | NinePatch, rohy 12 px |
| `icon_lock.png` | ikona zámku na zamknutej miestnosti | 32 × 32 px | priehľadné pozadie |
| `game_font.ttf` (alebo `.otf`) | písmo hry | – | musí mať slovenskú diakritiku (ľ, š, č, ť, ž, ý, á, í, é, ô, ä, ň, ď, ĺ, ŕ) |

Ak písmo alebo iný súbor nie je vaše vlastné dielo, zapíšte ho do [`CREDITS.md`](CREDITS.md).

### Ako kresliť tlačidlá a panely (NinePatch)

Tlačidlá a panely v hre majú rôzne veľkosti (krátke „OK“, dlhé „Výber miestnosti“, veľké okno s textom). Aby sme nemuseli kresliť každé zvlášť, používame **NinePatch**: nakreslíš **jeden malý obrázok** a hra ho natiahne na akúkoľvek veľkosť bez toho, aby sa rozmazali rohy.

Obrázok sa pomyselne rozdelí na **9 častí**:

```
+------+----------------+------+
| roh  |  horný okraj   | roh  |
+------+----------------+------+
| ľavý |                | pravý|
|okraj |     stred      |okraj |
+------+----------------+------+
| roh  |  dolný okraj   | roh  |
+------+----------------+------+
```

- **Rohy** sa nikdy nenaťahujú, zostávajú presne tak, ako ich nakreslíš.
- **Horný a dolný okraj** sa naťahujú len do šírky.
- **Ľavý a pravý okraj** sa naťahujú len do výšky.
- **Stred** sa naťahuje oboma smermi.

#### Pravidlá kreslenia
1. **Ozdoby a detaily patria len do rohov.** Čokoľvek v okrajoch alebo strede sa roztiahne a zdeformuje.
2. **Okraje a stred musia byť jednoliate:** rovnaká farba alebo vzor, ktorý sa opakuje v smere naťahovania (žiadny prechod farieb z jednej strany na druhú, žiadne písmená ani ikony).
3. **Všetky rohy rovnako veľké.** Odporúčame **16 px**. Ak potrebuješ inú veľkosť, napíš ju do tabuľky nižšie, programátor ju nastaví.
4. **Text na tlačidlo nekresli**, ten dopĺňa hra (kvôli rôznym nápisom a jazykom).
5. Formát **PNG s priehľadným pozadím**.

#### Odporúčané rozmery

| Prvok | Rozmer obrázka | Rohy |
|---|---|---|
| Tlačidlo | 64 × 64 px | 16 px |
| Panel / okno (dialógy, nastavenia) | 96 × 96 px | 24 px |
| Políčko inventára | 64 × 64 px | 12 px |

#### Stavy tlačidla
Každé tlačidlo potrebuje 4 verzie v **rovnakom rozmere a s rovnakými rohmi**:

| Súbor | Kedy sa zobrazí |
|---|---|
| `button_normal.png` | bežný stav |
| `button_hover.png` | myš je nad tlačidlom alebo je vybrané klávesnicou (napr. svetlejšie) |
| `button_pressed.png` | tlačidlo je stlačené (napr. tmavšie, mierne „zatlačené“) |
| `button_disabled.png` | tlačidlo nejde stlačiť (napr. sivé) |

Všetko ukladaj do `art/ui/`.

#### Ako si to vyskúšať (voliteľné)
V Godote pridaj do akejkoľvek scény uzol **NinePatchRect**, vlož mu svoj obrázok do `Texture` a v `Patch Margin` nastav veľkosť rohov (napr. 16 na všetkých stranách). Potom ho ťahaj za okraje. Ak sa rohy nedeformujú a okraje vyzerajú dobre, obrázok je správne nakreslený.

---

## 6. Zdroje a licencie
- Používame **len vlastné diela** alebo diela **voľne použiteľné** (ideálne licencia **CC0**).
- Každý cudzí asset (obrázok, zvuk, písmo, hudba) **hneď zapíš do [`CREDITS.md`](CREDITS.md)**:
  názov, autor, odkaz, licencia.
- Nepoužívame obrázky z Google vyhľadávania ani nič, pri čom nevieme, kto je autor a aká je licencia.

---

## 7. Práca s Gitom a GitHubom

### Pravidlá (pre všetkých)
1. **Pred prácou vždy stiahni zmeny** (pull).
2. **Po práci commit a push** – nenechávaj zmeny len u seba.
3. **Malé commity s jasnou správou**, napr. `Pridana bedna box_iron.png` alebo `Level A2: rozmiestnenie objektov`.
4. **Na jednej scéne `.tscn` naraz pracuje len jeden človek.** Kto ide upravovať scénu, napíše to
   do súkromného Discord kanála tímu a po pushnutí ju „uvoľní“.
5. **Nikdy necommituj priečinok `.godot/`** (je v `.gitignore`, Godot si ho vytvára sám).
6. **Pri konflikte nič neprepisuj ani nemaž** – zastav sa a ozvi sa v chate, vyriešime to spolu.

### Programátori – príkazy v termináli
```
git pull                         # stiahni zmeny ostatných (vždy pred prácou)
git status                       # čo som zmenil
git diff                         # ako presne som to zmenil
git add scenes/objects/door.gd   # pridaj konkrétne súbory (alebo: git add .)
git commit -m "Dvere: zvuk pri otvoreni"
git push                         # pošli zmeny na GitHub
```
Pred `git add .` skontroluj `git status`, aby si necommitol niečo navyše.

### Grafici – GitHub Desktop
1. Nainštaluj **GitHub Desktop**: <https://desktop.github.com/> a prihlás sa svojím GitHub účtom.
2. **File → Clone repository → URL** → `https://github.com/UCM-MS/Magnetolab.git` → vyber priečinok → **Clone**.
3. **Pred prácou:** hore klikni **Fetch origin** a potom **Pull origin**.
4. Ulož obrázky do správneho priečinka v `art/`.
5. V GitHub Desktop vľavo uvidíš zmenené súbory. Dole napíš krátku správu (napr. `Pridane bedne`)
   a klikni **Commit to main**.
6. Hore klikni **Push origin**.
7. Ak sa objaví hláška o **konflikte**, nič neklikaj „naslepo“ – napíš do chatu.

---

## 8. Použitie AI
- Pri programovaní môžeme používať AI asistenta.
- **Každý člen musí rozumieť kódu, ktorý commitne** – na obhajobe ho musíme vedieť vysvetliť.
- Kód od AI si pred commitom prečítaj, spusti hru a over, že funguje. Ak niečomu nerozumieš,
  nechaj si to vysvetliť (alebo sa opýtaj kolegu) skôr, než to commitneš.
- Fyzika v hre musí byť správna – ak AI navrhne niečo, čo nesedí s učivom, oprav to.
