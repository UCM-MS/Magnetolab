class_name TriggerZone
extends Node2D
## Spúšťacia oblasť: keď do nej hráč prvýkrát vstúpi, požiada o zobrazenie dialógu.
## Oblasť je obdĺžnik políčok – ľavý horný roh je políčko, kde zóna stojí, veľkosť je `size`.
## Ak treba len niekoľko vybraných políčok (napr. tie priamo pred jamami), vyplní sa `cells`.
## Nezaberá políčko (nie je GridObject), takže nič neblokuje.

signal dialog_requested(dialog: DialogData)

@export var size: Vector2i = Vector2i.ONE
## Vybrané políčka oblasti, relatívne k políčku zóny ((0, 0) = políčko zóny).
## Ak nie je prázdne, oblasť tvoria len tieto políčka a `size` sa nepoužije.
## Dialóg sa aj tak ukáže len raz (pri prvom vstupe na ktorékoľvek z nich).
@export var cells: Array[Vector2i] = []
@export var dialog: DialogData

## Každá oblasť sa spustí len raz.
var _fired: bool = false


func _ready() -> void:
	add_to_group(Level.DIALOG_SOURCES_GROUP)
	GridManager.object_entered_cell.connect(_on_object_entered_cell)


func _on_object_entered_cell(obj: GridObject, cell: Vector2i) -> void:
	if _fired or not obj is Player:
		return
	if _contains(cell):
		_fired = true
		dialog_requested.emit(dialog)


## Patrí políčko do oblasti?
func _contains(cell: Vector2i) -> bool:
	var origin: Vector2i = GridManager.world_to_cell(global_position)
	if not cells.is_empty():
		return cells.has(cell - origin)
	return Rect2i(origin, size).has_point(cell)
