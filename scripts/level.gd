class_name Level
extends Node2D
## Spoločný skript pre všetky miestnosti: pri štarte načíta mriežku
## do GridManagera, umiestni na ňu všetky objekty a pospája signály s HUD.

## Krátke reakcie Magnetóna spoločné pre všetky levely.
const UI_TEXTS: UiTexts = preload("res://resources/ui_texts.tres")
## Skupina objektov, ktoré vedia vyžiadať dialóg (spúšťacie oblasti, tabule).
const DIALOG_SOURCES_GROUP: StringName = &"dialog_sources"
const MAIN_MENU_SCENE: String = "res://scenes/ui/main_menu.tscn"
## Zvýraznenie dosahu rukavice – level ho vloží sám, netreba ho pridávať do každej scény.
const GLOVE_HIGHLIGHT_SCENE: PackedScene = preload("res://scenes/objects/glove_range_highlight.tscn")
## Steny na hranách (štýl The Sims) kreslí kód podľa GridManagera, nie dlaždice.
const ROOM_WALLS_SCENE: PackedScene = preload("res://scenes/objects/room_walls.tscn")

## Vrstva s podlahou a priepasťami (podľa príznakov dlaždíc). Steny sa sem nekreslia –
## obvod miestnosti sa dopočíta z podlahy.
@export var room_layer: TileMapLayer
## Vrstva so značkami priečok na hranách (resources/wall_edges_tileset.tres).
## Nepovinná – level bez nej má len obvodové steny.
@export var wall_layer: TileMapLayer
@export var player: Player
@export var hud: Hud
## Údaje o leveli (spätná väzba k tipu, kartička „Čo si zistil“...).
@export var level_data: LevelData

## Reakcia na ťažkú bedňu sa ukáže len prvýkrát v leveli.
var _heavy_hint_shown: bool = false
## Ktorú možnosť hráč zvolil v otázke „odhadni“ (-1 = ešte netipoval).
var _guess_option: int = -1
## Spätná väzba k tipu sa ukáže len raz – po prvom pokuse.
var _guess_checked: bool = false
## Materiály, ku ktorým už Magnetón v tejto miestnosti povedal reakciu (raz pre každý).
var _shown_material_reactions: Array[Magnetism.MaterialType] = []
## Dialóg k prvému zatvoreniu mreže sa ukáže len raz.
var _gate_closed_seen: bool = false
## Ukázal sa už dialóg o zásahu bedne-magnetu zboku?
var _magnet_side_seen: bool = false
## Rukavica práve pritiahla kľúč – dialóg o tom príde, keď kľúč dorazí do inventára.
var _key_pull_pending: bool = false
## Dialóg o pritiahnutí kľúča sa ukáže len raz.
var _key_pulled_seen: bool = false
## Dialóg „príliš ďaleko“ (objekt tesne za dosahom rukavice) sa ukáže len raz.
var _out_of_range_seen: bool = false
## Dialógy, ktoré sa ukážu len prvýkrát a už sa ukázali (A5: reakcie stojanov, meranie...).
var _shown_once: Array[DialogData] = []
## Tabuľa výsledkov merania (A5), ak ju level má.
var _results_board: ResultsBoard
## Kubo už správne odpovedal na otázku záveru (E pri tabuli potom len ukáže výsledky).
var _conclusion_solved: bool = false
## Rada „stlač R“ pri zaseknutí sa ukáže najviac raz za pokus (R načíta scénu nanovo).
var _stuck_hint_shown: bool = false
## Tma v miestnosti (A6), ak ju level má.
var _darkness: Darkness


func _ready() -> void:
	MusicPlayer.play_level()
	_add_glove_highlight()
	_add_interact_prompts()
	_connect_signals()
	player.glove.locked = level_data.glove_disabled
	GridManager.setup(room_layer, wall_layer)
	# Stupnice označia svoje políčka skôr, než sa magnety prvýkrát pozrú do radov.
	get_tree().call_group(FloorScale.GROUP, "place_on_grid")
	get_tree().call_group(FloorScale.GROUP, "add_numbers", player.get_parent())
	# Objekty na hranách pred kreslením stien – RoomWalls na ich hranách stenu vynechá.
	get_tree().call_group(EdgeObject.GROUP, "place_on_grid")
	_add_room_walls()
	get_tree().call_group(GridObject.GROUP, "place_on_grid")


## Steny nakreslí RoomWalls podľa GridManagera (obvod + priečky zo značiek). Značky sú
## len pomôcka pre editor – v hre ich skryjeme. Uzol stien vložíme vedľa hráča
## (do uzla s Y Sort), aby sa steny správne prekrývali s Kubom a bedňami.
func _add_room_walls() -> void:
	if wall_layer != null:
		wall_layer.visible = false
	var walls: RoomWalls = ROOM_WALLS_SCENE.instantiate()
	walls.art_set = level_data.wall_art_set
	walls.decorations_max = level_data.wall_decorations_max
	player.add_sibling(walls)
	walls.build()


## R = reštart miestnosti (načíta scénu znova od začiatku).
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"restart"):
		_restart()


## Zvýraznenie vložíme hneď za vrstvu miestnosti: kreslí sa po podlahe,
## ale pred objektmi, takže bedne a hráč sú vždy nad ním.
func _add_glove_highlight() -> void:
	var highlight: GloveRangeHighlight = GLOVE_HIGHLIGHT_SCENE.instantiate()
	room_layer.add_sibling(highlight)
	player.glove.beam_changed.connect(highlight.show_beam)


## Ikonky E nad vecami, ktoré Kubo môže použiť (InteractPrompts) – rovnako ako zvýraznenie.
func _add_interact_prompts() -> void:
	var prompts := InteractPrompts.new()
	prompts.name = "InteractPrompts"
	prompts.player = player
	add_child(prompts)


## Objekty o sebe nevedia – level ich signály napojí na HUD.
func _connect_signals() -> void:
	player.inventory.changed.connect(hud.show_inventory)
	player.inventory.item_added.connect(_on_item_added)
	player.push_blocked.connect(_on_push_blocked)
	player.glove.no_effect.connect(_on_glove_no_effect)
	player.glove.magnet_side_hit.connect(_on_magnet_side_hit)
	player.glove.box_repelled.connect(_on_box_repelled)
	player.glove.item_pulled.connect(_on_item_pulled)
	player.glove.acted_through_material.connect(_on_acted_through_material)
	player.glove.target_out_of_range.connect(_on_target_out_of_range)
	player.glove_locked_attempt.connect(_on_glove_locked_attempt)
	hud.menu_requested.connect(_return_to_menu)
	hud.restart_requested.connect(_restart)
	hud.next_level_requested.connect(_go_to_next_level)
	hud.dialog_box.question_answered.connect(_on_question_answered)
	# Zaseknutie sa zisťuje po každom dobehnutom posune (krok Kuba, bedňa).
	GridManager.object_entered_cell.connect(_on_object_entered_cell)
	for source: Node in get_tree().get_nodes_in_group(DIALOG_SOURCES_GROUP):
		source.dialog_requested.connect(hud.show_dialog)
	# Dvere a mreže stoja na hranách medzi políčkami.
	for node: Node in get_tree().get_nodes_in_group(EdgeObject.GROUP):
		if node is Door:
			node.locked_attempt.connect(hud.show_dialog.bind(UI_TEXTS.locked_door))
			# Príchod pred dvere bez kľúča: hláška len prvýkrát v miestnosti (E ju povie vždy).
			node.locked_arrival.connect(_show_dialog_once.bind(UI_TEXTS.locked_door))
			node.opened.connect(_on_door_opened)
			# Kľúč pribudol, kým Kubo stojí pred dverami (napr. ho pritiahol) – dvere sa otvoria.
			player.inventory.item_added.connect(node.on_item_added.bind(player))
		elif node is Gate:
			node.closed.connect(_on_gate_closed)
			# Otvorená / zatvorená mreža mení, kam magnety dosiahnu – hneď sa pozrú znova.
			node.opened.connect(_refresh_magnets)
			node.closed.connect(_refresh_magnets)
	# Tlačidlo na podlahe -> mreža: stlačenie ju otvorí, pustenie zatvorí.
	for node: Node in get_tree().get_nodes_in_group(PressurePlate.GROUP):
		var plate: PressurePlate = node as PressurePlate
		if plate.gate == null:
			push_warning("%s: tlačidlo nemá nastavenú mrežu (gate)." % plate.name)
			continue
		plate.pressed.connect(plate.gate.open)
		plate.pressed.connect(_on_plate_pressed.bind(plate))
		plate.released.connect(plate.gate.close)
	_connect_magnet_stands()
	_connect_compass_and_darkness()


## A6: kompas v HUD meria pole tam, kde stojí Kubo. Tma: kým nesvieti, Kubovi svieti lampa;
## istič svetlo zapne a zhasne.
func _connect_compass_and_darkness() -> void:
	hud.compass.track(player, level_data.north_direction)
	hud.compass.deflection_changed.connect(_on_compass_deflection_changed)
	hud.compass.oriented_changed.connect(_on_compass_oriented_changed)
	_darkness = get_tree().get_first_node_in_group(Darkness.GROUP) as Darkness
	if _darkness != null:
		player.set_lamp(not _darkness.is_lit())
		_darkness.lights_changed.connect(_on_lights_changed)
	for node: Node in get_tree().get_nodes_in_group(GridObject.GROUP):
		var breaker: CircuitBreaker = node as CircuitBreaker
		if breaker == null:
			continue
		if _darkness != null:
			breaker.switched.connect(_darkness.set_lights)
		if breaker.gate != null:
			breaker.switched.connect(_on_breaker_switched.bind(breaker.gate))
			# Mreža na elektrinu je na začiatku zatvorená; otvorená, len ak je istič už zapnutý.
			if breaker.is_on:
				breaker.gate.open.call_deferred()


func _on_breaker_switched(on: bool, gate: Gate) -> void:
	if on:
		gate.open()
	else:
		gate.close()


func _on_lights_changed(lit: bool) -> void:
	player.set_lamp(not lit)
	if lit:
		_show_dialog_once(level_data.lights_on_dialog)


## Pokus v A6: ručička sa prvýkrát výrazne odklonila od severu (Kubo je pri magnete).
func _on_compass_deflection_changed(deflected: bool) -> void:
	if deflected and level_data.guess_check == LevelData.GuessCheck.COMPASS_DEFLECTED:
		_show_guess_feedback()


## Kubo prvýkrát otočil ciferník tak, že písmeno S je pri ručičke.
func _on_compass_oriented_changed(oriented: bool) -> void:
	if oriented:
		_show_dialog_once(level_data.compass_oriented_dialog)


## A5: stojany na magnety, stupnice, zámky so závorou a tabuľa výsledkov.
func _connect_magnet_stands() -> void:
	for node: Node in get_tree().get_nodes_in_group(Magnet.MAGNETS_GROUP):
		var stand: MagnetStand = node as MagnetStand
		if stand == null:
			continue
		stand.iron_held.connect(_show_dialog_once.bind(level_data.magnet_held_dialog).unbind(1))
		stand.gate_blocked.connect(_show_dialog_once.bind(level_data.magnet_gate_blocked_dialog).unbind(1))
		stand.iron_too_far.connect(_show_dialog_once.bind(level_data.magnet_too_far_dialog).unbind(1))
		stand.nothing_in_line.connect(_show_dialog_once.bind(level_data.magnet_nothing_in_line_dialog))
		stand.clip_measured.connect(_on_clip_measured)
	# Stupnica vie, ku ktorému stojanu patrí – stojan dostane jej políčka na meranie.
	for node: Node in get_tree().get_nodes_in_group(FloorScale.GROUP):
		var floor_scale: FloorScale = node as FloorScale
		if floor_scale.stand == null:
			continue
		floor_scale.stand.scales.append(floor_scale)
		floor_scale.clip_placed.connect(floor_scale.stand.on_clip_placed)
	# Závora odtiahnutá zo svojho miesta = mreža otvorená. Magnet zo stojana preč = pružina ju vráti.
	for node: Node in get_tree().get_nodes_in_group(LockBolt.BOLTS_GROUP):
		var bolt: LockBolt = node as LockBolt
		if bolt.gate != null:
			bolt.pulled_away.connect(bolt.gate.open)
			bolt.returned_home.connect(bolt.gate.close)
		if bolt.stand != null:
			bolt.stand.magnet_taken.connect(bolt.spring_back.unbind(1))
	for node: Node in get_tree().get_nodes_in_group(ResultsBoard.BOARDS_GROUP):
		_results_board = node as ResultsBoard
		_results_board.read_requested.connect(_on_results_board_read)


## Všetky magnety sa hneď pozrú do svojich radov (napr. po otvorení mreže).
func _refresh_magnets() -> void:
	Magnet.refresh_all(get_tree())


func _on_push_blocked(_box: Box) -> void:
	if _heavy_hint_shown:
		return
	_heavy_hint_shown = true
	hud.show_dialog(UI_TEXTS.heavy_box)


## Rukavica zasiahla nemagnetický materiál: ak má level k nemu text a ešte ho neukázal,
## Magnetón ho povie. Rukavica pôsobí po každom kroku, preto len prvýkrát.
func _on_glove_no_effect(target: GridObject) -> void:
	if level_data == null:
		return
	var material: Magnetism.MaterialType
	if target is Box:
		material = (target as Box).material_type
	elif target is Item:
		material = (target as Item).data.material_type
	else:
		return
	if material in _shown_material_reactions or not level_data.material_reactions.has(material):
		return
	_shown_material_reactions.append(material)
	hud.show_dialog(level_data.material_reactions[material])


## Rukavica zasiahla bedňu-magnet zboku: ak má level k tomu text, Magnetón ho povie
## (len prvýkrát – rukavica pôsobí po každom kroku).
func _on_magnet_side_hit(_box: Box) -> void:
	if _magnet_side_seen or level_data == null or level_data.magnet_side_dialog == null:
		return
	_magnet_side_seen = true
	hud.show_dialog(level_data.magnet_side_dialog)


## Odhad z bádateľského postupu: zapamätáme si, čo hráč tipoval.
## Otázka záveru (A5) nie je odhad – tú vyhodnotí _on_conclusion_answered.
## V A5 príde spätná väzba hneď po odpovedi na otázku pri zdvihnutí sponky (PICKUP_QUESTION).
func _on_question_answered(page: DialogPage, option_index: int) -> void:
	if level_data.conclusion_dialog != null and page in level_data.conclusion_dialog.pages:
		_on_conclusion_answered(page, option_index)
		return
	_guess_option = option_index
	if level_data.guess_check == LevelData.GuessCheck.PICKUP_QUESTION \
			and level_data.pickup_question_dialog != null \
			and page in level_data.pickup_question_dialog.pages:
		_show_guess_feedback()


## Pokus v A1: prvé pritiahnutie skúmaného predmetu.
## Ak predmet pritiahla rukavica a je to kľúč, môže prísť aj dialóg o kľúči (A3).
func _on_item_added(item: ItemData) -> void:
	if item == level_data.pickup_question_item:
		_show_dialog_once(level_data.pickup_question_dialog)
	var is_check_event: bool = level_data.guess_check == LevelData.GuessCheck.ITEM_PULLED
	if is_check_event and item == level_data.guess_check_item:
		_show_guess_feedback()
	if item.is_key and _key_pull_pending:
		_key_pull_pending = false
		_show_key_pulled_dialog()


## Rukavica pritiahla predmet – ak je to kľúč, zapamätáme si to (zdvihnutie rukou sa nepočíta).
func _on_item_pulled(item: Item) -> void:
	if item.data.is_key:
		_key_pull_pending = true


func _show_key_pulled_dialog() -> void:
	if _key_pulled_seen or level_data.key_pulled_dialog == null:
		return
	_key_pulled_seen = true
	hud.show_dialog(level_data.key_pulled_dialog)


## Pokus v A3: prvé odpudenie bedne-magnetu.
func _on_box_repelled(box: Box, moved: bool) -> void:
	if level_data.guess_check != LevelData.GuessCheck.FIRST_REPEL or _guess_checked:
		return
	_show_guess_feedback_after(box, moved)


## Pokus v A4: rukavica prvýkrát pohla magnetickým objektom alebo ho zatriasla
## a lúč pritom prešiel cez nemagnetickú vec.
func _on_acted_through_material(target: GridObject, moved: bool) -> void:
	if level_data.guess_check != LevelData.GuessCheck.THROUGH_MATERIAL or _guess_checked:
		return
	_show_guess_feedback_after(target, moved)


## Ak sa objekt posúva, spätnú väzbu ukážeme, až keď dobehne (dialóg by zastavil hru
## uprostred posunu); ak sa len zatriasol, hneď.
func _show_guess_feedback_after(target: GridObject, moved: bool) -> void:
	if not moved:
		_show_guess_feedback()
	elif not target.slide_finished.is_connected(_show_guess_feedback):
		target.slide_finished.connect(_show_guess_feedback, CONNECT_ONE_SHOT)


## Hráč mieri na magnetický objekt tesne za dosahom: Magnetón povie, že je príliš ďaleko
## (len prvýkrát – rukavica pôsobí po každom kroku).
func _on_target_out_of_range(_target: GridObject) -> void:
	if _out_of_range_seen or level_data.out_of_range_dialog == null:
		return
	_out_of_range_seen = true
	hud.show_dialog(level_data.out_of_range_dialog)


## Pokus v A2: na tlačidlo dorazila bedňa (hráč sa nepočíta). Spätnú väzbu ukážeme,
## až keď bedňa dobehne – aby dialóg nezastavil hru uprostred posunu.
## Ak bedňa na tlačidlo dorazí znova skôr, než dobehol jej predchádzajúci posun (posun sa
## prerušil a `slide_finished` neprišiel), čakanie už je napojené – druhýkrát ho nenapájame.
func _on_plate_pressed(plate: PressurePlate) -> void:
	if level_data.guess_check != LevelData.GuessCheck.BOX_ON_PLATE:
		return
	var box: Box = GridManager.get_object_at(plate.get_cell()) as Box
	if box != null and not box.slide_finished.is_connected(_show_guess_feedback):
		box.slide_finished.connect(_show_guess_feedback, CONNECT_ONE_SHOT)


## Po prvom pokuse Magnetón povie, či tip sedel. Ak hráč ešte netipoval, preskočí sa.
func _show_guess_feedback() -> void:
	if _guess_checked or _guess_option < 0:
		return
	_guess_checked = true
	hud.show_dialog(DialogData.from_page(level_data.guess_feedback[_guess_option]))
	if level_data.guess_feedback_after != null:
		hud.show_dialog(level_data.guess_feedback_after)


## Prvé zatvorenie mreže: Magnetón vysvetlí, prečo sa zavrela (bez prezradenia riešenia).
func _on_gate_closed() -> void:
	if _gate_closed_seen:
		return
	_gate_closed_seen = true
	if level_data.gate_closed_dialog != null:
		hud.show_dialog(level_data.gate_closed_dialog)


## Otvorené dvere = dokončený level: odomkne sa ďalšia miestnosť, ukáže sa kartička
## a po jej zatvorení obrazovka výhry (ďalšia miestnosť / zopakovať / menu).
func _on_door_opened() -> void:
	if not level_data.next_level_id.is_empty():
		SaveManager.unlock_level(level_data.next_level_id)
	hud.dialog_box.closed.connect(_on_level_completed, CONNECT_ONE_SHOT)
	hud.show_dialog(DialogData.from_page(level_data.info_card))


## Kubo chce zapnúť rukavicu, ktorá je v leveli vypnutá (len prvýkrát).
func _on_glove_locked_attempt() -> void:
	_show_dialog_once(level_data.glove_disabled_dialog)


## Ukáže dialóg, ak ešte v tejto miestnosti nebol (prázdny sa preskočí).
func _show_dialog_once(dialog: DialogData) -> void:
	var once: DialogData = _once(dialog)
	if once != null:
		hud.show_dialog(once)


## Vráti dialóg, ak sa ešte neukázal (a zapamätá si ho), inak null.
func _once(dialog: DialogData) -> DialogData:
	if dialog == null or dialog in _shown_once:
		return null
	_shown_once.append(dialog)
	return dialog


## Meranie sponkou (A5): prvé „nepritiahol“ / „pritiahol“, zápis výsledku na tabuľu
## (dialóg pre magnet) a keď sú zmerané všetky magnety, hneď otázka záveru.
## Kým hranica nie je nájdená, Magnetón radí, kam sponku položiť: „ostala“ = o číslo bližšie,
## „pritiahol“ = skús o číslo ďalej. Keď sa výsledok práve zapísal, rada by bola zbytočná.
## Ak sa sponka k magnetu posúva, dialógy počkajú, kým dobehne.
func _on_clip_measured(magnet: MagnetData, number: int, pulled: bool, clip: Item) -> void:
	var recorded: bool = _results_board != null and _results_board.record(magnet, number, pulled)
	var dialogs: Array[DialogData] = []
	if pulled:
		dialogs.append(_once(level_data.clip_pulled_dialog))
		if not recorded:
			dialogs.append(_once(level_data.clip_pulled_go_further_dialog))
	elif not recorded:
		dialogs.append(_once(level_data.clip_stays_dialog))
	if recorded:
		dialogs.append(_once(level_data.measured_dialogs.get(magnet)))
		if _results_board.is_complete():
			dialogs.append(level_data.conclusion_dialog)
	if clip.is_sliding():
		await clip.slide_finished
	for dialog: DialogData in dialogs:
		if dialog != null:
			hud.show_dialog(dialog)


## E pri tabuli výsledkov: kým nie je záver správne zodpovedaný a všetko je zmerané,
## zopakuje sa otázka záveru; inak sa ukážu výsledky.
func _on_results_board_read(board: ResultsBoard) -> void:
	if board.is_complete() and not _conclusion_solved and level_data.conclusion_dialog != null:
		hud.show_dialog(level_data.conclusion_dialog)
	else:
		hud.show_dialog(board.get_results_dialog())


## Správna odpoveď na otázku záveru otvorí mrežu tabule, zlá sa dá skúsiť znova (E pri tabuli).
func _on_conclusion_answered(page: DialogPage, option_index: int) -> void:
	if option_index == page.correct_option:
		_conclusion_solved = true
		if level_data.conclusion_ok_dialog != null:
			hud.show_dialog(level_data.conclusion_ok_dialog)
		if _results_board != null:
			_results_board.solve()
	elif level_data.conclusion_wrong_dialog != null:
		hud.show_dialog(level_data.conclusion_wrong_dialog)


func _on_level_completed() -> void:
	hud.show_level_complete(SaveManager.level_exists(level_data.next_level_id))


## Niečo sa pohlo – keď to dobehne, pozrieme sa, či sa Kubo nezasekol. Predmety sa
## nepočítajú: zdvihnutie ani prelet predmetu zaseknutie nespôsobí. Logika kroku sa mení
## skôr než animácia, preto až na konci snímku (rovnako ako TriggerZone s `target`).
func _on_object_entered_cell(obj: GridObject, _cell: Vector2i) -> void:
	if _stuck_hint_shown or obj is Item:
		return
	_check_stuck_after_move.call_deferred(obj)


func _check_stuck_after_move(obj: GridObject) -> void:
	if obj.is_sliding():
		await obj.slide_finished
	_check_stuck()


## Zaseknutie = Kubo sa nemôže pohnúť žiadnym smerom, alebo platí niektoré známe zaseknutie
## miestnosti (StuckWatch, nájdené prehľadaním stavov). Magnetón vtedy poradí R.
func _check_stuck() -> void:
	if _stuck_hint_shown:
		return
	var stuck: bool = not player.can_move_anywhere()
	for node: Node in get_tree().get_nodes_in_group(StuckWatch.GROUP):
		stuck = stuck or (node as StuckWatch).is_met(player)
	if stuck:
		_stuck_hint_shown = true
		hud.show_dialog(UI_TEXTS.stuck_restart)


## Ak ďalšia miestnosť ešte nie je hotová (napr. A6), hráč sa vráti do menu.
func _go_to_next_level() -> void:
	var id: String = level_data.next_level_id
	if not SaveManager.level_exists(id):
		_return_to_menu()
		return
	SaveManager.set_current_level(id)
	_change_scene(SaveManager.start_scene_path(id))


func _return_to_menu() -> void:
	_change_scene(MAIN_MENU_SCENE)


## R alebo Reštartovať miestnosť v pauze.
func _restart() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene.call_deferred()


## Scénu meníme až na konci snímku (call_deferred): volá sa to počas spracovania
## klávesu a uzly, ktoré ho spracúvajú, musia dovtedy ostať v strome.
## Pauzu zrušíme, inak by nová scéna ostala zastavená.
func _change_scene(path: String) -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file.call_deferred(path)
