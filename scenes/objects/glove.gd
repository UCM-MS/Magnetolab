class_name Glove
extends Node2D
## Magnetická rukavica (elektromagnet). Stavy: vypnutá / zapnutá S / zapnutá J.
## Ikonka nad hráčom: sivá výplň = vypnutá, farebná = zapnutá; obrys vždy ukazuje zvolený pól.

## Rukavica pritiahla malý predmet (hráč si ho vezme do inventára).
signal item_pulled(item: Item)
## Lúč prešiel cez bedňu alebo predmet, na ktorý magnet nepôsobí (meď, hliník, drevo...).
## Rukavica o dialógoch nevie – či a čo Magnetón povie (a že len raz), rozhodne level.
signal no_effect(target: GridObject)
## Rukavica odpudila bedňu-magnet (`moved` = či sa pohla; ak nie, len sa zatriasla).
signal box_repelled(box: Box, moved: bool)
## Lúč zasiahol bedňu-magnet zboku (kolmo na jej os) – bedňa sa nepohne, len sa zatrasie.
## Či Magnetón niečo povie, rozhodne level.
signal magnet_side_hit(box: Box)
## Zmenil sa dosah rukavice (prázdne pole = rukavica je vypnutá). Počúva ho zvýraznenie dosahu.
signal beam_changed(cells: Array[Vector2i], pole: Magnetism.Pole)
## Rukavica pohla magnetickým objektom alebo ho zatriasla a lúč pritom prešiel cez
## nemagnetickú vec (`moved` = či sa objekt pohol). Pokus v A4 – rozhodne level.
signal acted_through_material(target: GridObject, moved: bool)
## Magnetický objekt je o políčko za okrajom dosahu a lúču po ceste nič nebráni
## (žiadna stena ani zatvorená mreža) – rukavica naň nepôsobí. Či Magnetón niečo povie, rozhodne level.
signal target_out_of_range(target: GridObject)
## Rukavica pohla objektom alebo ho zatriasla (`attract` = priťahuje ho). Počúva ho hráč –
## spätný ráz je len vzhľad. Zásah zboku ho nevyšle: bedňu otáča, neťahá ani netlačí.
signal force_applied(target: GridObject, attract: bool)
## Rukavica sa zapla / vypla alebo sa prepol pól. Počúva ho hráč (zafarbenie rukavice na Kubovi).
signal state_changed

## Dosah rukavice v políčkach. Objekt ďalej nereaguje.
const GLOVE_RANGE: int = 4
## Vzdialenosť „tesne za dosahom“ – na ňu sa ešte hľadá objekt pre signál target_out_of_range.
const OUT_OF_RANGE_DISTANCE: int = GLOVE_RANGE + 1

## Poloha a veľkosť ikonky nad hlavou hráča.
const ICON_OFFSET: Vector2 = Vector2(0, -52)
const ICON_RADIUS: float = 5.0
const ICON_OUTLINE_WIDTH: float = 2.0
const OFF_COLOR: Color = Color(0.3, 0.3, 0.3)

## Tečie prúd? (elektromagnet funguje len so zapnutým prúdom)
var is_on: bool = false
## Pól, ktorý rukavica vytvára. Q ho prepína aj vo vypnutom stave (predvoľba).
var pole: Magnetism.Pole = Magnetism.Pole.S
## Rukavica je v leveli vypnutá natrvalo (A5) – medzerník ani Q ju nezmenia.
## Nastaví ho level podľa LevelData.glove_disabled.
var locked: bool = false


func toggle() -> void:
	is_on = not is_on
	queue_redraw()
	state_changed.emit()


func switch_pole() -> void:
	pole = Magnetism.Pole.J if pole == Magnetism.Pole.S else Magnetism.Pole.S
	queue_redraw()
	state_changed.emit()


## Zapnutá rukavica pôsobí z políčka `origin` smerom `direction` na PRVÝ MAGNETICKÝ objekt
## v rade, ale len do vzdialenosti GLOVE_RANGE. Nemagnetické veci pole prepustí (a nezoslabí).
## O tom, či priťahuje alebo odpudzuje, rozhoduje Magnetism.force() (cez objekt).
func act(origin: Vector2i, direction: Vector2i) -> void:
	if is_on:
		# Veci, cez ktoré lúč prejde, zistíme pred pôsobením (potom sa môže niečo pohnúť).
		var passed: Array[GridObject] = _get_passed_objects(origin, direction)
		var target: GridObject = GridManager.find_first_magnetic_object(origin, direction, GLOVE_RANGE)
		var through_material: bool = not passed.is_empty()
		if target is Box:
			_act_on_box(target, origin, direction, through_material)
		elif target is Item:
			_act_on_item(target, direction, through_material)
		elif target == null:
			_check_out_of_range(origin, direction)
		for obj: GridObject in passed:
			no_effect.emit(obj)
	_update_beam(origin, direction)


## Nemagnetické bedne a predmety na ceste lúča (pole cez ne prejde, nepohnú sa).
func _get_passed_objects(origin: Vector2i, direction: Vector2i) -> Array[GridObject]:
	var passed: Array[GridObject] = []
	for beam_cell: Vector2i in GridManager.get_beam_cells(origin, direction, GLOVE_RANGE):
		var obj: GridObject = GridManager.get_object_at(beam_cell)
		if (obj is Box or obj is Item) and not obj.is_magnetic():
			passed.append(obj)
	return passed


## Oznámi DOSAH rukavice: plné políčka v smere pohľadu, zastaví ich len stena, zatvorené
## dvere / mreža a prázdno – objekty nie (nezávisí teda od toho, či sa niečo pohlo).
## Vypnutá rukavica nesiaha nikam.
func _update_beam(origin: Vector2i, direction: Vector2i) -> void:
	var cells: Array[Vector2i] = []
	if is_on:
		cells = GridManager.get_reach_cells(origin, direction, GLOVE_RANGE)
	beam_changed.emit(cells, pole)


## `origin` = políčko hráča. Z neho počítame, ako ďaleko je bedňa a kam až ju pole dosiahne.
## Ak by sa bedňa mala pohnúť, ale nemá kam (napr. železo za drevenou bedňou), zatrasie sa.
## `through_material` = lúč k bedni prešiel cez nemagnetickú vec.
func _act_on_box(box: Box, origin: Vector2i, direction: Vector2i, through_material: bool) -> void:
	var distance: int = GridManager.cell_distance(origin, box.cell)
	var move_direction: Vector2i
	var max_steps: int
	# Bedni-magnetu záleží, ktorou stranou je otočená k rukavici (smer od bedne k hráčovi).
	match box.get_magnetic_force(pole, -direction):
		Magnetism.Force.ATTRACT:
			# K hráčovi, kým nie je na susednom políčku alebo nenarazí.
			# (distance - 1 krokov ju dovedie presne vedľa hráča.)
			move_direction = -direction
			max_steps = distance - 1
		Magnetism.Force.REPEL:
			# Od hráča, kým nenarazí na prekážku – ale najďalej na okraj dosahu rukavice.
			# Za okrajom už pole nepôsobí, takže bedňa tam zastane.
			move_direction = direction
			max_steps = GLOVE_RANGE - distance
		_:
			# Železo má vždy silu; NONE dostane len bedňa-magnet zasiahnutá zboku.
			if box.is_bar_magnet():
				_shake_from_side(box, through_material)
			return
	# max_steps 0 = bedňa už je vedľa hráča alebo na okraji dosahu – nemá sa kam hýbať.
	if max_steps <= 0:
		return
	var moved: bool = box.slide_until_blocked(move_direction, max_steps) > 0
	if not moved:
		box.shake(move_direction)
	force_applied.emit(box, move_direction != direction)
	if through_material:
		acted_through_material.emit(box, moved)
	if move_direction == direction:
		box_repelled.emit(box, moved)


## Bedňa-magnet zasiahnutá zboku: jeden jej pól rukavica priťahuje a druhý odpudzuje,
## takže by sa chcela otočiť – je však príliš ťažká, preto sa len zatrasie. Konce magnetu
## by sa pri otáčaní hýbali pozdĺž jeho osi, preto sa trasie v smere osi (k pólu S).
## Trasie sa aj tesne vedľa hráča – otáčať ju chce pole, nie posúvať.
func _shake_from_side(box: Box, through_material: bool) -> void:
	box.shake(Box.POLE_SIDE_DIRECTIONS[box.s_side])
	if through_material:
		acted_through_material.emit(box, false)
	magnet_side_hit.emit(box)


## Malý predmet sa nehýbe po zemi – ak ho magnet priťahuje, preletí k hráčovi.
## Železo priťahujú oba póly (predmety nemajú póly, takže sa nikdy neodpudzujú).
## Ak mu cestu zavadzia nemagnetická vec (`path_blocked`), preletieť nemôže – len sa zatrasie.
func _act_on_item(item: Item, direction: Vector2i, path_blocked: bool) -> void:
	if item.get_magnetic_force(pole) != Magnetism.Force.ATTRACT:
		return
	if path_blocked:
		item.shake(-direction)
		acted_through_material.emit(item, false)
	else:
		item_pulled.emit(item)
	force_applied.emit(item, true)


## V dosahu nie je nič magnetické: je magnetický objekt hneď za okrajom dosahu? Hľadá sa
## rovnako ako pri pôsobení (stena či zatvorená mreža lúč zastavia, nemagnetické veci nie).
## Objekt bližšie to byť nemôže – ten by rukavica našla v dosahu.
func _check_out_of_range(origin: Vector2i, direction: Vector2i) -> void:
	var far: GridObject = GridManager.find_first_magnetic_object(origin, direction, OUT_OF_RANGE_DISTANCE)
	if far != null:
		target_out_of_range.emit(far)


func _draw() -> void:
	var pole_color: Color = Magnetism.POLE_COLORS[pole]
	draw_circle(ICON_OFFSET, ICON_RADIUS, pole_color if is_on else OFF_COLOR)
	draw_circle(ICON_OFFSET, ICON_RADIUS, pole_color, false, ICON_OUTLINE_WIDTH)
