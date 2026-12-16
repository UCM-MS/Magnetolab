class_name CircuitBreaker
extends GridObject
## Istič (A6): skrinka na stojane. E páčku prepne – svetlo sa zapne alebo zhasne. Zaberá
## políčko a nie je magnetický. O tme ani mreži nevie: signál `switched` prepojí level
## s Darkness a s mrežou `gate`.
## Dočasný vzhľad: sivá skrinka s páčkou (zelená = zapnuté, červená = vypnuté), kreslí _draw.

## Kubo prepol páčku (`on` = svetlo zapnuté).
signal switched(on: bool)

## Rozmery dočasného vzhľadu (px): stĺpik, skrinka a páčka.
const POST_SIZE: Vector2 = Vector2(4, 20)
const BOX_SIZE: Vector2 = Vector2(18, 16)
const LEVER_SIZE: Vector2 = Vector2(4, 7)
const POST_COLOR: Color = Color(0.35, 0.35, 0.4)
const BOX_COLOR: Color = Color(0.6, 0.62, 0.66)
const ON_COLOR: Color = Color(0.3, 0.8, 0.35)
const OFF_COLOR: Color = Color(0.85, 0.25, 0.2)

## Je istič na začiatku zapnutý?
@export var is_on: bool = false
## Mreža na elektrinu (A6): otvorená, kým je istič zapnutý. Nepovinná – prepojí ju level.
@export var gate: Gate


func interact(_player: Player) -> void:
	is_on = not is_on
	queue_redraw()
	switched.emit(is_on)


func can_interact(_player: Player) -> bool:
	return true


func get_prompt_height() -> float:
	return 46.0


func _draw() -> void:
	var post_top: float = -POST_SIZE.y
	draw_rect(Rect2(Vector2(-POST_SIZE.x * 0.5, post_top), POST_SIZE), POST_COLOR)
	var box_origin: Vector2 = Vector2(-BOX_SIZE.x * 0.5, post_top - BOX_SIZE.y)
	draw_rect(Rect2(box_origin, BOX_SIZE), BOX_COLOR)
	# Páčka hore = zapnuté, dole = vypnuté.
	var lever_y: float = box_origin.y + 2.0 if is_on else box_origin.y + BOX_SIZE.y - LEVER_SIZE.y - 2.0
	draw_rect(Rect2(Vector2(-LEVER_SIZE.x * 0.5, lever_y), LEVER_SIZE), ON_COLOR if is_on else OFF_COLOR)
