class_name Darkness
extends CanvasModulate
## Tma v miestnosti (A6): stmaví všetko, čo sa kreslí v hre (podlaha, steny, objekty). HUD je
## v inej vrstve (CanvasLayer), tma ho nezakryje. Kubo vidí len kúsok okolo seba – svetlo
## lampy (PointLight2D Lamp v player.tscn) zapne level, kým je tma. Svetlo zapne istič
## (CircuitBreaker) – level ich prepojí. Len vzhľad: herná logika (mriežka) sa nemení.

## Svetlo sa zaplo (true) alebo zhaslo (false).
signal lights_changed(lit: bool)

## Skupina, cez ktorú tmu nájde level (v miestnosti je najviac jedna).
const GROUP: StringName = &"darkness"

## Farba tmy (čím tmavšia, tým menej vidno mimo lampy) a ako dlho trvá rozsvietenie.
const DARK_COLOR: Color = Color(0.05, 0.05, 0.09)
const FADE_DURATION: float = 0.4

## Je na začiatku tma? (test_room: nie, aby sa dalo hrať aj bez ističa)
@export var start_dark: bool = true

var _lit: bool = false
var _tween: Tween
## Farba pozadia mimo miestnosti pred stmavením – vrátime ju, keď level skončí.
var _clear_color: Color


func _ready() -> void:
	add_to_group(GROUP)
	_clear_color = RenderingServer.get_default_clear_color()
	_lit = not start_dark
	_set_color(Color.WHITE if _lit else DARK_COLOR)


## Pozadie (prázdno mimo miestnosti) CanvasModulate nestmaví – stmavíme ho rovnako.
func _exit_tree() -> void:
	RenderingServer.set_default_clear_color(_clear_color)


func _set_color(value: Color) -> void:
	color = value
	RenderingServer.set_default_clear_color(_clear_color * value)


func is_lit() -> bool:
	return _lit


## Zapne alebo zhasne svetlo (plynulo).
func set_lights(lit: bool) -> void:
	if lit == _lit:
		return
	_lit = lit
	if _tween:
		_tween.kill()
	# Svetlo sa rozsvieti aj počas dialógu, ktorý sa pri rozsvietení ukáže (dialóg pozastaví hru).
	_tween = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_tween.tween_method(_set_color, color, Color.WHITE if lit else DARK_COLOR, FADE_DURATION)
	lights_changed.emit(lit)
