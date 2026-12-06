class_name CompassField
extends RefCounted
## Magnetické pole pre kompas (A6): kam sa natočí ručička na danom mieste.
##
## Fyzika: ručička kompasu je malý magnet, ktorý sa natočí v smere výsledného magnetického
## poľa – jej severný koniec (S, červený) ukáže tam, kam pole smeruje. Pole Zeme smeruje na
## sever (preto kompas ukazuje sever). Magnety v miestnosti k nemu pridajú svoje pole:
## každý pól počítame ako bod, ktorého pole slabne s druhou mocninou vzdialenosti, od pólu S
## smeruje von, do pólu J dnu. Severný koniec ručičky preto ťahá pól J magnetu a pól S ho
## odpudzuje – ako pri dvoch magnetoch v A3.
##
## Zjednodušenia (pravidlo pre návrh levelov s kompasom): železo, ktoré nie je magnet, ručičku
## v hre neodkláňa – pri ceste s kompasom preto nedávaj železné bedne. Rukavica sa do poľa
## nepočíta – v miestnosti s kompasom je vypnutá.
## Všetko sa počíta na mriežke (súradnice políčok, aj neceločíselné), izometria je len vzhľad.

## Pole Zeme (jednotka, s ktorou porovnávame magnety).
const EARTH_FIELD: float = 1.0
## Póly magnetu sú o toľko políčok od jeho stredu (bedňa je kocka s pólmi na dvoch stranách).
const POLE_OFFSET: float = 0.4
## Vzdialenosť v políčkach (na osi magnetu), kde je pole bedne-magnetu rovnako silné ako pole
## Zeme. Bližšie magnet ručičku prevládne, ďalej ju už len trochu odkloní.
const BOX_COMPASS_REACH: float = 3.0
## Magnet na stojane: o koľko políčok ďalej, než pritiahne železo (MagnetData.range_cells),
## je jeho pole ešte rovnako silné ako pole Zeme. Kompas je citlivejší než sponka.
const STAND_COMPASS_REACH_EXTRA: float = 1.0
## Na stojane je pól S nakreslený na strane −x (pozri MagnetLook v magnet_stand.tscn).
const STAND_S_DIRECTION: Vector2i = Vector2i(-1, 0)
## Bližšie k pólu sa nepočíta (stred kocky; Kubo k pólu bližšie nepríde).
const MIN_POLE_DISTANCE: float = 0.3


## Výsledné pole (vektor na mriežke) v bode `at` (súradnice políčok), sever = `north`.
static func field_at(tree: SceneTree, at: Vector2, north: Vector2i) -> Vector2:
	var field: Vector2 = Vector2(north) * EARTH_FIELD
	for magnet: Dictionary in _collect_magnets(tree):
		field += _bar_magnet_field(at, magnet["center"], magnet["s_direction"], magnet["reach"])
	return field


## Poloha na obrazovke -> súradnice políčok (aj neceločíselné, napr. Kubo uprostred kroku).
static func world_to_grid(world: Vector2) -> Vector2:
	var origin: Vector2 = GridManager.cell_to_world(Vector2i.ZERO)
	var axis_x: Vector2 = GridManager.cell_to_world(Vector2i(1, 0)) - origin
	var axis_y: Vector2 = GridManager.cell_to_world(Vector2i(0, 1)) - origin
	return Transform2D(axis_x, axis_y, origin).affine_inverse() * world


## Smer na mriežke -> smer na obrazovke (izometria), nenormalizovaný.
static func grid_to_screen_direction(direction: Vector2) -> Vector2:
	var origin: Vector2 = GridManager.cell_to_world(Vector2i.ZERO)
	var axis_x: Vector2 = GridManager.cell_to_world(Vector2i(1, 0)) - origin
	var axis_y: Vector2 = GridManager.cell_to_world(Vector2i(0, 1)) - origin
	return axis_x * direction.x + axis_y * direction.y


## Všetky magnety v miestnosti: bedne-magnety (aj spadnuté v jame – magnetom ostanú)
## a magnety položené na stojanoch.
static func _collect_magnets(tree: SceneTree) -> Array[Dictionary]:
	var magnets: Array[Dictionary] = []
	for node: Node in tree.get_nodes_in_group(GridObject.GROUP):
		if node is Box and node.is_bar_magnet():
			magnets.append({"center": world_to_grid(node.global_position),
				"s_direction": Box.POLE_SIDE_DIRECTIONS[node.s_side], "reach": BOX_COMPASS_REACH})
		elif node is MagnetStand and node.magnet != null:
			magnets.append({"center": world_to_grid(node.global_position),
				"s_direction": STAND_S_DIRECTION,
				"reach": node.magnet.range_cells + STAND_COMPASS_REACH_EXTRA})
	return magnets


## Pole tyčového magnetu: pól S (náboj +m) a pól J (−m). Sila m je zvolená tak, aby bolo pole
## na osi vo vzdialenosti `reach` rovnako silné ako pole Zeme (ďaleko od magnetu je pole
## na osi približne 4·m·POLE_OFFSET / r³).
static func _bar_magnet_field(at: Vector2, center: Vector2, s_direction: Vector2i, reach: float) -> Vector2:
	var strength: float = EARTH_FIELD * pow(reach, 3.0) / (4.0 * POLE_OFFSET)
	var s_pole: Vector2 = center + Vector2(s_direction) * POLE_OFFSET
	var j_pole: Vector2 = center - Vector2(s_direction) * POLE_OFFSET
	return _pole_field(at, s_pole, strength) - _pole_field(at, j_pole, strength)


## Pole jedného pólu S v bode `at`: smeruje od pólu, slabne s druhou mocninou vzdialenosti.
static func _pole_field(at: Vector2, pole: Vector2, strength: float) -> Vector2:
	var offset: Vector2 = at - pole
	var distance: float = maxf(offset.length(), MIN_POLE_DISTANCE)
	return offset.normalized() * strength / (distance * distance)
