class_name InteractPrompts
extends Node2D
## Ikonka „E v krúžku“ nad každou vecou, ktorú Kubo môže použiť klávesom E (tabuľa, predmet
## na zemi, stojan na magnet, istič...; dvere nie, s kľúčom sa otvoria samy), keď je blízko
## nej: stojí na mieste, odkiaľ ju môže použiť, alebo je od takého miesta najviac
## STEPS_AWAY krokov. Cez stenu ani zatvorenú mrežu sa ikonka neukáže (rovnako ako E – Player.interact_ahead).
## Či sa vec dá práve použiť, rozhoduje sama vec (can_interact), výšku ikonky tiež
## (get_prompt_height). Level ho vloží sám. Kreslí sa nad všetkým v miestnosti, svieti aj
## v tme (A6) a počas dialógu a pauzy sa skryje.

## Koľko krokov môže Kubo ešte potrebovať, aby vec použil.
const STEPS_AWAY: int = 1
## Polomer krúžku, hrúbka obruby a písmo (px).
const RADIUS: float = 7.0
const OUTLINE_WIDTH: float = 1.5
const FONT_SIZE: int = 10
const FILL_COLOR: Color = Color(0.1, 0.12, 0.16, 0.85)
const OUTLINE_COLOR: Color = Color(0.92, 0.94, 0.97)
const LETTER_COLOR: Color = Color(0.92, 0.94, 0.97)
## Jemné poskakovanie hore-dole: o koľko px a ako rýchlo (kmity za sekundu).
const BOB_AMOUNT: float = 1.5
const BOB_SPEED: float = 1.5

var player: Player

## Pozície ikoniek na obrazovke (stred krúžku), prepočítané každý snímok.
var _positions: Array[Vector2] = []
var _time: float = 0.0


func _ready() -> void:
	# Ikonky sa kreslia nad stenami aj nad Kubom.
	z_index = 10
	# Bežíme aj počas pauzy, aby sme ikonky pri dialógu skryli.
	process_mode = Node.PROCESS_MODE_ALWAYS
	# Tma (CanvasModulate) ikonky nestmaví.
	var unshaded := CanvasItemMaterial.new()
	unshaded.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = unshaded


func _process(delta: float) -> void:
	_time += delta
	_positions.clear()
	if player != null and not get_tree().paused and not player.is_held():
		_find_usable_objects()
	queue_redraw()


func _find_usable_objects() -> void:
	var near_cells: Array[Vector2i] = _get_near_cells()
	for node: Node in get_tree().get_nodes_in_group(GridObject.GROUP):
		var obj: GridObject = node as GridObject
		if obj == player or not obj.is_on_grid() or not _can_reach(obj.cell, near_cells):
			continue
		if obj.can_interact(player):
			_positions.append(obj.global_position + Vector2(0.0, -obj.get_prompt_height()))
	for node: Node in get_tree().get_nodes_in_group(EdgeObject.GROUP):
		var edge_obj: EdgeObject = node as EdgeObject
		# Objekt na hrane by Kubo použil z políčka pred ním (dvere ani mreža ikonku nemajú).
		if near_cells.has(edge_obj.cell) and edge_obj.can_interact(player):
			_positions.append(edge_obj.global_position + Vector2(0.0, -edge_obj.get_prompt_height()))


## Políčka, na ktoré sa Kubo dostane najviac na STEPS_AWAY krokov (aj to, kde stojí).
func _get_near_cells() -> Array[Vector2i]:
	var cells: Array[Vector2i] = [player.cell]
	var last: Array[Vector2i] = [player.cell]
	for step: int in STEPS_AWAY:
		var next: Array[Vector2i] = []
		for cell: Vector2i in last:
			for direction: Vector2i in Player.INPUT_DIRECTIONS.values():
				var target: Vector2i = cell + direction
				if not cells.has(target) and GridManager.can_enter(cell, direction):
					cells.append(target)
					next.append(target)
		last = next
	return cells


## Dá sa na objekt na `cell` siahnuť (E) z niektorého susedného políčka v `near_cells`?
func _can_reach(cell: Vector2i, near_cells: Array[Vector2i]) -> bool:
	for direction: Vector2i in Player.INPUT_DIRECTIONS.values():
		var from: Vector2i = cell - direction
		if near_cells.has(from) and not GridManager.has_wall_between(from, cell):
			return true
	return false


func _draw() -> void:
	var bob: Vector2 = Vector2(0.0, roundf(sin(_time * TAU * BOB_SPEED) * BOB_AMOUNT))
	var font: Font = ThemeDB.fallback_font
	var letter_size: Vector2 = font.get_string_size("E", HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE)
	for pos: Vector2 in _positions:
		var center: Vector2 = to_local(pos) + bob
		draw_circle(center, RADIUS, FILL_COLOR)
		draw_arc(center, RADIUS, 0.0, TAU, 24, OUTLINE_COLOR, OUTLINE_WIDTH, true)
		var baseline: Vector2 = center + Vector2(-letter_size.x * 0.5, font.get_ascent(FONT_SIZE) * 0.5 - 1.0)
		draw_string(font, baseline, "E", HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, LETTER_COLOR)
