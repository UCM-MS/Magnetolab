class_name LevelData
extends Resource
## Údaje o jednom leveli (resources/level_xx/level_xx.tres).
## Bádateľský postup: odhad (otázka v dialógu) -> pokus -> spätná väzba k tipu -> kartička.

## Čo je v leveli „pokusom“, po ktorom príde spätná väzba k tipu.
## Nové udalosti pridávaj na koniec (.tres si pamätá číslo).
enum GuessCheck {
	ITEM_PULLED, ## prvé pritiahnutie predmetu guess_check_item (A1)
	BOX_ON_PLATE, ## bedňa prvýkrát dorazí na tlačidlo (A2)
	FIRST_REPEL, ## rukavica prvýkrát odpudí bedňu-magnet (A3)
	THROUGH_MATERIAL, ## rukavica prvýkrát pohne / zatrasie magnetickým objektom cez nemagnetickú vec (A4)
	PICKUP_QUESTION, ## spätná väzba hneď po odpovedi na otázku pickup_question_dialog (A5)
	COMPASS_DEFLECTED, ## ručička kompasu sa prvýkrát výrazne odkloní od severu – pri magnete (A6)
}

@export var level_name: String = ""
## Miestnosť, ktorá sa odomkne po dokončení tejto (napr. "A2"); prázdne = žiadna.
@export var next_level_id: String = ""
@export var guess_check: GuessCheck = GuessCheck.ITEM_PULLED
## Pri ITEM_PULLED: predmet, ktorého prvé pritiahnutie je pokusom.
@export var guess_check_item: ItemData
## Spätná väzba podľa odpovede na otázku: index = číslo zvolenej možnosti (od 0).
@export var guess_feedback: Array[DialogPage] = []
## Dialóg hneď po spätnej väzbe, nech hráč odpovedal hocičo (A5: a5_how_to_measure –
## ako merať). Prázdne = nič.
@export var guess_feedback_after: DialogData
## Reakcie Magnetóna, keď rukavica zasiahne nemagnetický materiál (materiál -> dialóg).
## Každá sa v miestnosti ukáže len prvýkrát. Materiál bez textu = bez reakcie.
@export var material_reactions: Dictionary[Magnetism.MaterialType, DialogData] = {}
## Dialóg pri prvom zatvorení mreže (v A2 vysvetlenie, že na tlačidle musí niečo ostať).
## Prázdne = bez dialógu.
@export var gate_closed_dialog: DialogData
## Dialóg, keď rukavica prvýkrát pritiahne kľúč (v A3: železo priťahujú oba póly).
## Ukáže sa, až keď kľúč dorazí do inventára. Prázdne = bez dialógu.
@export var key_pulled_dialog: DialogData
## Dialóg pri prvom zásahu bedne-magnetu zboku (stred magnetu nepôsobí). Prázdne = bez dialógu.
@export var magnet_side_dialog: DialogData
## Dialóg, keď hráč prvýkrát mieri na magnetický objekt tesne za dosahom rukavice
## (o políčko ďalej, lúču nič nebráni). Prázdne = bez dialógu.
@export var out_of_range_dialog: DialogData
## Kartička „Čo si zistil“ po otvorení dverí – len zhrnutie, bez hodnotenia tipu.
@export var info_card: DialogPage

@export_group("Magnety na stojanoch (A5)")
## Rukavica je v leveli vypnutá: medzerník ani Q ju nezapnú (Kubo ju má na ruke ďalej).
@export var glove_disabled: bool = false
## Hláška pri prvom pokuse zapnúť vypnutú rukavicu (A5: a5_glove_off). Prázdne = bez hlášky.
@export var glove_disabled_dialog: DialogData
## Otázka (odhad) pri prvom zdvihnutí predmetu `pickup_question_item` (A5: sponka -> a5_question).
@export var pickup_question_item: ItemData
@export var pickup_question_dialog: DialogData
## Reakcie stojanov po položení magnetu (každá len prvýkrát):
## železo v dosahu drží iný magnet (a5_held),
@export var magnet_held_dialog: DialogData
## v rade je zatvorená mreža a za ňou železo v dosahu (a5_gate_closed),
@export var magnet_gate_blocked_dialog: DialogData
## v rade je železo, ale ďalej, než magnet dosiahne (a5_too_far),
@export var magnet_too_far_dialog: DialogData
## stojan bez stupnice nemá v žiadnom smere v rade nič železné (a5_nothing_in_line).
@export var magnet_nothing_in_line_dialog: DialogData
## Meranie sponkou: prvé „nepritiahol“ (a5_clip_stays) a prvé „pritiahol“ (a5_clip_pulled).
@export var clip_stays_dialog: DialogData
@export var clip_pulled_dialog: DialogData
## Magnet sponku pritiahol, ale hranica ešte nie je nájdená – skús číslo o jedno ďalej
## (a5_clip_pulled_go_further). Len prvýkrát; ak sa výsledok práve zapísal, nepríde.
@export var clip_pulled_go_further_dialog: DialogData
## Dialóg, keď sa zapíše výsledok magnetu (A5: Megamagnet -> a5_measure_big, Drobec -> a5_measure_small).
@export var measured_dialogs: Dictionary[MagnetData, DialogData] = {}
## Otázka záveru, keď sú zmerané všetky magnety (a5_conclusion). Správnu možnosť určuje
## `correct_option` jej strany s otázkou.
@export var conclusion_dialog: DialogData
## Správna odpoveď (a5_conclusion_ok, otvorí sa mreža tabule) / zlá (a5_conclusion_wrong,
## otázka sa dá zopakovať klávesom E pri tabuli).
@export var conclusion_ok_dialog: DialogData
@export var conclusion_wrong_dialog: DialogData

@export_group("Kompas a tma (A6)")
## Smer na mriežke, ktorý je v miestnosti sever (UP (0,-1) = kláves W, RIGHT (1,0) = D...).
## Podľa neho ukazuje ručička kompasu, kým pri nej nie je magnet.
@export var north_direction: Vector2i = Vector2i(0, -1)
## Dialóg, keď Kubo prvýkrát otočí kompas tak, že písmeno S je pri ručičke (zorientovaný kompas).
@export var compass_oriented_dialog: DialogData
## Dialóg po prvom rozsvietení ističom (prázdne = bez dialógu).
@export var lights_on_dialog: DialogData

@export_group("Grafika")
## Sada obrázkov stien: priečinok art/tiles/steny/<sada>/ (A1 = "lvl1"...). Prázdne = steny
## sa kreslia dočasnými polygónmi (aj keď v sade niektorý obrázok chýba, kreslí sa polygón).
@export var wall_art_set: String = ""
## Najviac ozdobných zadných stien (obrázky _extraN) v miestnosti. -1 = predvolený počet
## (RoomWalls.MAX_DECORATIONS_PER_ROOM), 0 = žiadne. Pri nastavenom počte sa ozdoby rozložia
## rovnomerne, varianty sa môžu opakovať a zakryté úseky sa vynechajú.
@export var wall_decorations_max: int = -1
