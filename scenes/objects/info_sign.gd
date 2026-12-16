class_name InfoSign
extends GridObject
## Tabuľa s textom. Hráč ju prečíta klávesom E (stojí pred ňou a pozerá sa na ňu).
## Tabuľa s nápovedami (`reveal_one_by_one`) ukáže pri každom E o jednu stranu viac:
## 1. E stranu 1, 2. E strany 1 a 2... a po poslednej už stále všetky.

signal dialog_requested(dialog: DialogData)

@export var dialog: DialogData
## Strany pribúdajú po jednej (nápovedy).
@export var reveal_one_by_one: bool = false

## Koľko strán už tabuľa ukázala (pri reveal_one_by_one).
var _revealed: int = 0


func _ready() -> void:
	super._ready()
	add_to_group(Level.DIALOG_SOURCES_GROUP)


func interact(_player: Player) -> void:
	if not reveal_one_by_one:
		dialog_requested.emit(dialog)
		return
	_revealed = mini(_revealed + 1, dialog.pages.size())
	var shown := DialogData.new()
	shown.pages = dialog.pages.slice(0, _revealed)
	dialog_requested.emit(shown)


func can_interact(_player: Player) -> bool:
	return true
