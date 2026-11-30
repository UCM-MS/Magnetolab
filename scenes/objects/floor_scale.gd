class_name FloorScale
extends Node2D
## Stupnica na podlahe (A5): rad políčok v poradí od stojana na magnet, s číslami 1, 2, 3...
## Kubo na jej políčka nestúpi, bedne a predmety na nich ležať a kĺzať sa môžu.
## Na meraciu stupnicu (`allows_clip`) položí Kubo klávesom E železnú sponku.
## Bez sponky je to žliabok zámku; bez čísel koľajnica (políčka, po ktorých prejde len bedňa).
## Nie je GridObject – nezaberá políčko (ako TriggerZone), políčka len označí v GridManageri.
## Políčka sa zadávajú ako pri TriggerZone: `cells` relatívne k políčku, kde uzol stojí.

## Rovnaký signál ako tabuľa – level ho napojí na dialógové okno.
signal dialog_requested(dialog: DialogData)
## Kubo položil sponku na stupnicu (level ho napojí na stojan stupnice).
signal clip_placed(floor_scale: FloorScale, clip: Item)

## Skupina, cez ktorú level stupnice umiestni na mriežku a prepojí so stojanmi.
const GROUP: StringName = &"floor_scales"
## Predmet, ktorý sa dá položiť na meraciu stupnicu.
const CLIP_ITEM: ItemData = preload("res://resources/items/iron_clip.tres")
const ITEM_SCENE: PackedScene = preload("res://scenes/objects/item.tscn")
## Dočasný vzhľad (kým grafičky nenakreslia dlaždice): o koľko je kosoštvorec menší než
## políčko, farby a písmo čísel.
const CELL_INSET: float = 0.85
const SCALE_COLOR: Color = Color(0.93, 0.87, 0.62)
const GROOVE_COLOR: Color = Color(0.32, 0.3, 0.28)
const RAIL_COLOR: Color = Color(0.4, 0.36, 0.32)
const RAIL_LINE_COLOR: Color = Color(0.7, 0.7, 0.74)
const RAIL_LINE_WIDTH: float = 2.0
const NUMBER_FONT_SIZE: int = 10
const NUMBER_COLOR: Color = Color(0.15, 0.12, 0.1)
const GROOVE_NUMBER_COLOR: Color = Color(0.9, 0.88, 0.8)
## Čísla stoja v uzle s Y Sort o kúsok nad stredom políčka (px): kreslia sa nad podlahou
## aj nad tlačidlom na stupnici, ale pod predmetom na tom istom políčku a pod stenou pred ním.
const NUMBER_SORT_OFFSET: float = -1.0

## Políčka v poradí od stojana (relatívne k políčku uzla, (0, 0) = políčko uzla = číslo 1).
@export var cells: Array[Vector2i] = [Vector2i.ZERO]
## Stojan, ku ktorému stupnica patrí (meria sa magnet na ňom). Koľajnica ho nemá.
@export var stand: MagnetStand
## Kreslí čísla 1, 2, 3... (koľajnica nie).
@export var show_numbers: bool = true
## Dá sa na stupnicu položiť sponka? Áno pre meraciu stupnicu, nie pre žliabok zámku.
@export var allows_clip: bool = true

## Políčko uzla (ľavý horný roh zoznamu `cells`).
var _origin: Vector2i


func _ready() -> void:
	add_to_group(GROUP)
	add_to_group(Level.DIALOG_SOURCES_GROUP)


## Volá level po načítaní mriežky: označí políčka (Kubo na ne nestúpi) a presunie sa
## na úroveň podlahy, aby sa objekty kreslili nad ním.
func place_on_grid() -> void:
	_origin = GridManager.world_to_cell(global_position)
	global_position = GridManager.cell_to_world(_origin)
	for i: int in cells.size():
		GridManager.add_floor_mark(get_cell(i), self)
	GridManager.move_to_floor.call_deferred(self)
	queue_redraw()


## Políčko s číslom `index + 1`.
func get_cell(index: int) -> Vector2i:
	return _origin + cells[index]


## Čísla 1, 2, 3... ako samostatné uzly v uzle s Y Sort (kde sú objekty a steny). Keby sa
## kreslili s dlaždicami stupnice, zakrylo by ich tlačidlo na stupnici (A5: tlačidlo zámku
## na čísle 1 žliabku). Volá level po place_on_grid.
func add_numbers(y_sort_parent: Node2D) -> void:
	if not show_numbers:
		return
	for i: int in cells.size():
		var number := Node2D.new()
		number.name = "%sNumber%d" % [name, i + 1]
		y_sort_parent.add_child(number)
		number.global_position = GridManager.cell_to_world(get_cell(i)) + Vector2(0.0, NUMBER_SORT_OFFSET)
		number.draw.connect(_draw_number.bind(number, i + 1))
		number.queue_redraw()


## Index políčka, na ktorom leží sponka, alebo -1.
func find_clip_index() -> int:
	for i: int in cells.size():
		var item: Item = GridManager.get_object_at(get_cell(i)) as Item
		if item != null and item.data == CLIP_ITEM:
			return i
	return -1


## E pred voľným políčkom stupnice: ak Kubo nesie sponku a stupnica ju povoľuje, položí ju.
## So zapnutou rukavicou nie – aj ona je magnet a pokazila by meranie.
func interact(player: Player) -> void:
	if not allows_clip or not player.inventory.has_item(CLIP_ITEM):
		return
	var target: Vector2i = player.cell + player.facing
	if not GridManager.is_free(target):
		return
	if player.glove.is_on:
		dialog_requested.emit(Level.UI_TEXTS.clip_glove_on)
		return
	player.inventory.remove(CLIP_ITEM)
	var clip: Item = ITEM_SCENE.instantiate()
	clip.data = CLIP_ITEM
	player.add_sibling(clip) # do uzla s Y Sort, kde sú ostatné objekty
	clip.global_position = GridManager.cell_to_world(target)
	clip.place_on_grid()
	clip_placed.emit(self, clip)


func _draw() -> void:
	var half: Vector2 = Vector2(GridManager.get_tile_size()) * 0.5 * CELL_INSET
	for i: int in cells.size():
		var center: Vector2 = to_local(GridManager.cell_to_world(get_cell(i)))
		var diamond := PackedVector2Array([center + Vector2(-half.x, 0), center + Vector2(0, -half.y),
			center + Vector2(half.x, 0), center + Vector2(0, half.y)])
		draw_colored_polygon(diamond, _get_color())
		if not show_numbers:
			_draw_rails(center)


## Jedno číslo stupnice v uzle `node` (stojí v strede políčka, posunutý o NUMBER_SORT_OFFSET).
func _draw_number(node: Node2D, value: int) -> void:
	var font: Font = ThemeDB.fallback_font
	var text: String = str(value)
	var size: Vector2 = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, NUMBER_FONT_SIZE)
	var color: Color = NUMBER_COLOR if allows_clip else GROOVE_NUMBER_COLOR
	node.draw_string(font, Vector2(-size.x * 0.5, size.y * 0.35 - NUMBER_SORT_OFFSET), text,
		HORIZONTAL_ALIGNMENT_LEFT, -1, NUMBER_FONT_SIZE, color)


func _get_color() -> Color:
	if not show_numbers:
		return RAIL_COLOR
	return SCALE_COLOR if allows_clip else GROOVE_COLOR


## Koľajnica: dve koľajnice v smere radu políčok (pri jedinom políčku v smere osi x).
func _draw_rails(center: Vector2) -> void:
	var axis: Vector2i = cells[1] - cells[0] if cells.size() > 1 else Vector2i(1, 0)
	var along: Vector2 = (to_local(GridManager.cell_to_world(get_cell(0) + axis)) \
		- to_local(GridManager.cell_to_world(get_cell(0)))) * 0.5 * CELL_INSET
	var across: Vector2 = Vector2(-along.x, along.y) * 0.35 # druhá os mriežky na obrazovke
	for side: float in [-1.0, 1.0]:
		draw_line(center - along + across * side, center + along + across * side, RAIL_LINE_COLOR, RAIL_LINE_WIDTH)
