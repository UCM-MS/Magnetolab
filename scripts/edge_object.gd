class_name EdgeObject
extends Node2D
## Základ pre všetko, čo stojí na HRANE medzi dvoma políčkami (dvere, mreža).
## Na rozdiel od GridObject nezaberá políčko – stojí v stene medzi políčkami.
##
## Level designér položí objekt na políčko podlahy PRED ním a v Inspectore vyberie stranu
## políčka (`side`). Pri štarte sa objekt prichytí na stred tej hrany a zaregistruje sa
## v GridManageri. Či hrana blokuje cestu a lúč, sa GridManager pýta cez blocks_passage().

## Skupina, cez ktorú level na začiatku umiestni všetky objekty na hranách.
const GROUP: StringName = &"edge_objects"

## Strana políčka, na ktorej objekt stojí (kláves, ktorým by k nej hráč išiel).
## Nové hodnoty len na koniec – scény si pamätajú číslo.
enum Side { UP, RIGHT, DOWN, LEFT }
## Smer na mriežke pre každú stranu v poradí enumu Side: UP, RIGHT, DOWN, LEFT
## (rovnaké smery ako ovládanie hráča W/D/S/A).
const SIDE_DIRECTIONS: Array[Vector2i] = [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]

## Typ píšeme celý (EdgeObject.Side): s krátkym „Side“ Godot 4.7 hlási chybu, lebo
## sa na túto triedu odkazuje GridManager (autoload) a ten zas odtiaľto (cyklus).
@export var side: EdgeObject.Side = EdgeObject.Side.UP

## Políčko pred objektom (to, na ktoré ho designér položil).
var cell: Vector2i


func _ready() -> void:
	add_to_group(GROUP)


## Smer z políčka `cell` cez hranu k políčku za objektom.
func get_direction() -> Vector2i:
	return SIDE_DIRECTIONS[side]


## Políčko na druhej strane hrany (za dverami).
func get_other_cell() -> Vector2i:
	return cell + get_direction()


## Leží hrana pozdĺž osi y mriežky? (strana LEFT/RIGHT – na obrazovke „/“).
## Placeholder obrázky sú nakreslené pre „\“, druhú orientáciu dostaneme zrkadlením.
func is_slash_oriented() -> bool:
	return side == Side.LEFT or side == Side.RIGHT


## Volá level po načítaní mriežky: zistí políčko z pozície, prichytí sa na stred hrany
## (bod pre Y Sort – rovnako ako úseky stien) a zaregistruje sa.
func place_on_grid() -> void:
	cell = GridManager.world_to_cell(global_position)
	global_position = (GridManager.cell_to_world(cell) + GridManager.cell_to_world(get_other_cell())) * 0.5
	GridManager.register_edge_object(self, cell, get_other_cell())
	_mirror_look_if_needed()


## Vzhľad objektu je v uzle `Look`, nakreslený pre hranu „\“. Na hrane „/“ ho zrkadlíme
## (neskôr rovnako obrázky od grafičiek, kým nebudú mať vlastnú orientáciu).
func _mirror_look_if_needed() -> void:
	var look: Node2D = get_node_or_null(^"Look") as Node2D
	if look != null and is_slash_oriented():
		look.scale.x = -1.0


## Zastaví objekt hráča, posun bedne aj lúč? Predvolene áno (ako stena).
func blocks_passage() -> bool:
	return true


## Do akej výšky (px) objekt nahrádza stenu. Stenu nad touto výškou (napr. nadpražie
## nad dverami) dokreslí RoomWalls. INF = stena sa na tejto hrane nekreslí vôbec.
func get_opening_height() -> float:
	return INF


## Hráč stojí pred objektom, pozerá sa naň a stlačil E. Predvolene sa nestane nič.
func interact(_player: Player) -> void:
	pass


## Dá sa objekt práve teraz použiť klávesom E? (ikonka E, pozri GridObject.can_interact)
func can_interact(_player: Player) -> bool:
	return false


## Ako vysoko nad stredom hrany (px) sa ukáže ikonka E.
func get_prompt_height() -> float:
	return 62.0
