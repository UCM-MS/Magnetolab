class_name EdgeDoor
extends EdgeObject
## Zamknuté dvere v stene (na hrane medzi políčkami). Otvorí ich hráč, ktorý má kľúč
## v inventári: stojí pred dverami, pozerá sa na ne a stlačí E. Kľúč sa z inventára odstráni.
## Zatvorené sú ako stena (blokujú cestu aj lúč), otvorené cez hranu pustia.
##
## Dočasne vedľa starých dverí (door.tscn, GridObject na políčku), kým sa A1 a A2
## neprevedú na steny na hranách (kroky 6 a 7 plánu steny-sims).

signal opened
## Hráč skúsil otvoriť dvere bez kľúča.
signal locked_attempt

## Výška otvoru dverí (px). Polygóny v edge_door.tscn sú nakreslené na túto výšku,
## stenu nad ňou (nadpražie) dokreslí RoomWalls.
const OPENING_HEIGHT: float = 48.0

var is_open: bool = false

@onready var _look: Node2D = $Look


func place_on_grid() -> void:
	super.place_on_grid()
	# Dvere patria do zadnej (vysokej) steny – v nízkom leme vpredu by vyzerali zle.
	if side == Side.RIGHT or side == Side.DOWN:
		push_warning("%s: dvere majú byť v zadnej stene (strana UP alebo LEFT)." % name)
	# Placeholder je nakreslený pre hranu „\“; hranu „/“ dostaneme zrkadlením.
	if is_slash_oriented():
		_look.scale.x = -1.0


func blocks_passage() -> bool:
	return not is_open


func get_opening_height() -> float:
	return OPENING_HEIGHT


func interact(player: Player) -> void:
	if is_open:
		return
	var key: ItemData = player.inventory.find_key()
	if key == null:
		locked_attempt.emit()
		return
	player.inventory.remove(key)
	_open()


## Otvorenie len prepne is_open – GridManager sa na priechod pýta cez blocks_passage().
func _open() -> void:
	is_open = true
	$Look/Closed.visible = false
	$Look/Open.visible = true
	opened.emit()
