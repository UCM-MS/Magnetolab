# Nahrávač dabingu

`nahravac_dabingu.html` – nahrávanie hlasu profesora Magnetóna priamo do repozitára.

## Použitie

1. Otvor `nahravac_dabingu.html` v Chrome (dvojklik, netreba server).
2. **Vybrať priečinok hry** → koreň repozitára (kde je `project.godot`). Prehliadač si ho zapamätá.
3. Povoľ mikrofón. Vstup sa predvolí na *Analogue 1 + 2 (Focusrite USB Audio)*,
   kanál vyber podľa toho, do ktorého vstupu je zapojený mikrofón (merače 1 a 2 ukazujú signál).
4. Ovládanie:

| Kláves | Akcia |
|---|---|
| medzerník | nahrať / stop (nahrať znova prepíše predchádzajúcu nahrávku) |
| P | prehrať nahrávku |
| → / ← | ďalší / predchádzajúci text |
| S | preskočiť (napr. strana „Ovládanie“, ktorú nebude čítať Magnetón) |

Texty sa načítajú zo všetkých `.tres` súborov, ktoré obsahujú `DialogPage` (okrem `test_room.tscn`).
Keď sa text v hre zmení, pri riadku sa zobrazí ⚠ a treba ho nahrať znova.

## Formát a umiestnenie (pre napojenie do hry)

- `audio/voice/<skupina>/<súbor>__<sub_resource>.wav` – WAV PCM 16-bit, 48 kHz, mono,
  ticho na začiatku a konci je orezané (ponechá sa 0,15 s).
  - napr. `res://resources/level_a1/dialog_intro.tres`, strana `Resource_p0`
    → `res://audio/voice/level_a1/dialog_intro__Resource_p0.wav`
  - `res://resources/ui_texts.tres` → skupina `common`
- `audio/voice/voice_lines.json` – zoznam nahrávok:

| pole | význam |
|---|---|
| `id` | `<skupina>/<súbor>/<sub_resource>` |
| `file` | cesta k WAV (`null` pri preskočenom riadku) |
| `source` | `.tres` súbor, v ktorom je strana dialógu |
| `sub_resource` | id `DialogPage` v tom súbore |
| `page_index` | poradie strany v `DialogData.pages` (`null`, ak strana nie je v `pages`, napr. `LevelData.info_card`) |
| `text`, `text_hash` | text v čase nahrávania; keď sa `text_hash` nezhoduje s aktuálnym textom, nahrávka je k starej verzii |
| `status` | `recorded` alebo `skipped` |

Cestu k nahrávke sa dá z `DialogPage` odvodiť bez manifestu: `resource_path` súboru
+ `id` sub-resource. Jednoduché napojenie: v `DialogPage` pridať `@export var voice: AudioStream`
a vyplniť ho podľa `voice_lines.json`, prípadne pri zobrazení strany nájsť súbor podľa vzoru vyššie
a prehrať ho cez `AudioStreamPlayer` na zbernici pre hlas.
