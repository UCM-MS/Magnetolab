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

## Ako hra nahrávky prehráva

`DialogPage.get_voice()` odvodí cestu k nahrávke z `resource_path` strany
(`res://resources/level_a1/dialog_intro.tres::Resource_p0` → `audio/voice/level_a1/dialog_intro__Resource_p0.wav`),
manifest na to nepotrebuje. `DialogBox` pri každej strane prehrá jej nahrávku na zbernici **Voice**
(posiela sa do SFX, takže hlasitosť riadi posuvník efektov) a pri ďalšej strane alebo zatvorení ju zastaví.
Nová nahrávka sa v hre ozve sama, stačí ju uložiť týmto nástrojom.

Kým hrá zbernica Voice, kompresor na zbernici Music (sidechain z Voice, `default_bus_layout.tres`)
stíši hudbu asi o 13 dB.

Po nahratí treba repliky zjednotiť na rovnakú hlasitosť (−18 LUFS, špička najviac −1,5 dBFS),
nahrávač to zatiaľ nerobí sám.
