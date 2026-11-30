class_name LockBolt
extends GridObject
## Železná závora zámku (A5). Leží na konci žliabku (FloorScale bez sponky) pod stojanom.
## Je to obyčajné železo: magnet na stojane ju podľa bežných pravidiel pritiahne a lúč
## sa na nej zastaví. Kým je odtiahnutá zo svojho miesta, mreža zámku je otvorená.
## Keď Kubo magnet zo stojana zoberie, pružina ju vráti späť a mreža sa zatvorí.
## Závora o stojane ani mreži nevie – signály prepojí level (ako pri tlačidle).
##
## Pravidlo pre návrh levelov: závoru smie ťahať len magnet na jej stojane – žliabok musí
## byť ohradený tak, aby na závoru v rade nedosiahol iný stojan ani rukavica
## (rukavica na závoru nepôsobí, lúč sa na nej len zastaví).

## Závora opustila svoje miesto (mreža sa otvorí) / vrátila sa naň (mreža sa zatvorí).
signal pulled_away
signal returned_home

## Skupina, cez ktorú level nájde závory a prepojí ich so stojanom a mrežou.
const BOLTS_GROUP: StringName = &"lock_bolts"

## Stojan, ktorého magnet závoru ťahá (keď z neho magnet zoberú, pružina ju vráti).
@export var stand: MagnetStand
## Mreža, ktorú závora drží zatvorenú.
@export var gate: Gate

## Políčko, kde závora leží na začiatku (sem ju vracia pružina).
var _home: Vector2i
var _is_home: bool = true


func _ready() -> void:
	super._ready()
	add_to_group(BOLTS_GROUP)


func place_on_grid() -> void:
	super.place_on_grid()
	_home = cell


## Závora je zo železa.
func is_magnetic() -> bool:
	return true


## Po každom posune (logika sa zmení hneď) zistíme, či závora opustila svoje miesto.
func slide_to(target: Vector2i, duration: float) -> Tween:
	var tween: Tween = super.slide_to(target, duration)
	_update_home_state()
	return tween


## Pružina: magnet zo stojana zobrali – závora sa po žliabku vráti na svoje miesto.
func spring_back() -> void:
	if cell == _home:
		return
	var direction := Vector2i(signi(_home.x - cell.x), signi(_home.y - cell.y))
	slide_until_blocked(direction, GridManager.cell_distance(cell, _home))


func _update_home_state() -> void:
	var at_home: bool = cell == _home
	if at_home == _is_home:
		return
	_is_home = at_home
	if at_home:
		returned_home.emit()
	else:
		pulled_away.emit()
