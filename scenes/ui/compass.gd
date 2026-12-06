class_name CompassView
extends Control
## Kompas v HUD (A6): ukáže sa, kým Kubo nesie kompas. Kreslí sa izometricky – akoby ležal
## na podlahe –, takže písmená svetových strán ležia presne na smeroch chôdze a ručička ukazuje
## tam, kam v miestnosti. Ručička sa natáča podľa magnetického poľa (CompassField) v mieste,
## kde Kubo stojí; pri magnete sa odkloní. Kláves C otočí ciferník o štvrť otáčky – kompas je
## zorientovaný, keď je písmeno S pri severnom (červenom) konci ručičky.
## Len vzhľad a otázky pre level: na hernú logiku (mriežku) nepôsobí.

## Ručička sa prvýkrát výrazne odklonila od severu (`deflected` = true) alebo sa vrátila (false).
signal deflection_changed(deflected: bool)
## Ciferník sa natočil tak, že písmeno S je pri ručičke (true), alebo sa z tejto polohy otočil.
signal oriented_changed(oriented: bool)

## Rozmer ciferníka (polomer elipsy, px v základnej mierke 960 × 540) – 2 : 1 ako dlaždica.
const DIAL_RADIUS: Vector2 = Vector2(48.0, 24.0)
## Kde sú písmená (násobok polomeru) a dĺžka ručičky (násobok polomeru).
const LETTER_DISTANCE: float = 0.72
const NEEDLE_LENGTH: float = 0.55
const NEEDLE_HALF_WIDTH: float = 3.0
const FONT_SIZE: int = 15
const DIAL_COLOR: Color = Color(0.93, 0.9, 0.8)
const RIM_COLOR: Color = Color(0.55, 0.42, 0.2)
const RIM_WIDTH: float = 3.0
const LETTER_COLOR: Color = Color(0.15, 0.15, 0.2)
## Písmená v poradí v smere hodinových ručičiek: sever, východ, juh, západ.
const LETTERS: Array[String] = ["S", "V", "J", "Z"]
## Ručička: tuhosť a tlmenie pružiny (kompas sa pri zmene poľa trochu rozkmitá a ustáli).
const NEEDLE_STIFFNESS: float = 60.0
const NEEDLE_DAMPING: float = 7.0
## Od akej odchýlky od severu (stupne) je ručička „odklonená“ (pokus v A6).
const DEFLECTION_THRESHOLD_DEG: float = 25.0
## Otočenie ciferníka o štvrť otáčky (s).
const DIAL_TURN_DURATION: float = 0.15

## Koho poloha sa meria (Kubo) a kde je v miestnosti sever. Nastaví level cez `track`.
var _target: Node2D
var _north: Vector2i = Vector2i(0, -1)
## Uhol ručičky na mriežke (radiány; 0 = smer +x) a jej uhlová rýchlosť.
var _needle_angle: float = 0.0
var _needle_speed: float = 0.0
var _needle_ready: bool = false
## Smer na mriežke, kde je na ciferníku písmeno S, a jeho uhol pre animáciu otočenia.
var _dial_north: Vector2i = Vector2i(0, -1)
var _dial_angle: float = 0.0
## Uhol ciferníka na začiatku a počet otočení o štvrť otáčky (C).
var _dial_start_angle: float = 0.0
var _dial_turns: int = 0
var _dial_tween: Tween
var _deflected: bool = false
var _oriented: bool = false


func _ready() -> void:
	# Kompas stojí, keď hra stojí (dialóg, pauza).
	process_mode = Node.PROCESS_MODE_PAUSABLE
	_dial_angle = Vector2(_dial_north).angle()
	_dial_start_angle = _dial_angle


## Level: kompas meria pole v mieste `target` (Kubo), sever je smer `north` na mriežke.
## Ciferník je na začiatku pootočený o štvrť otáčky – Kubo ho musí zorientovať sám (C).
func track(target: Node2D, north: Vector2i) -> void:
	_target = target
	_north = north
	_needle_ready = false
	_dial_north = Vector2i(-north.y, north.x)
	_dial_angle = Vector2(_dial_north).angle()
	_dial_start_angle = _dial_angle
	_dial_turns = 0


func _process(delta: float) -> void:
	if not visible or _target == null:
		return
	var at: Vector2 = CompassField.world_to_grid(_target.global_position)
	var field: Vector2 = CompassField.field_at(get_tree(), at, _north)
	_update_needle(field.angle(), delta)
	_update_states(field)
	queue_redraw()


## C = otoč ciferník o štvrť otáčky v smere hodinových ručičiek.
func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"compass_rotate"):
		_dial_north = Vector2i(-_dial_north.y, _dial_north.x)
		_dial_turns += 1
		if _dial_tween:
			_dial_tween.kill()
		# Cieľ sa počíta z počtu otočení (nie z rozbehnutého uhla), aby rýchle stláčanie C
		# nenechalo ciferník nakrivo. Dotočí sa aj počas dialógu (napr. a6_oriented hneď po otočení).
		_dial_tween = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		var target_angle: float = _dial_start_angle + _dial_turns * PI / 2.0
		_dial_tween.tween_method(_set_dial_angle, _dial_angle, target_angle, DIAL_TURN_DURATION)
		get_viewport().set_input_as_handled()


## Počas dialógu (pauza) _process nebeží – ciferník sa prekreslí sám.
func _set_dial_angle(angle: float) -> void:
	_dial_angle = angle
	queue_redraw()


## Ručička sa k smeru poľa dotočí ako na pružine (najkratšou cestou), pri prvom zobrazení hneď.
func _update_needle(target_angle: float, delta: float) -> void:
	if not _needle_ready:
		_needle_angle = target_angle
		_needle_speed = 0.0
		_needle_ready = true
		return
	var difference: float = wrapf(target_angle - _needle_angle, -PI, PI)
	_needle_speed += (difference * NEEDLE_STIFFNESS - _needle_speed * NEEDLE_DAMPING) * delta
	_needle_angle += _needle_speed * delta


## Odklonená ručička (porovnáva sa smer poľa so severom, nie kmitajúca ručička) a zorientovaný
## ciferník (S je pri tom smere chôdze, ktorý je ručičke najbližšie). Pri magnete sa kompas
## zorientovať nedá – ručička vtedy neukazuje na sever.
func _update_states(field: Vector2) -> void:
	var deflected: bool = absf(field.angle_to(Vector2(_north))) > deg_to_rad(DEFLECTION_THRESHOLD_DEG)
	if deflected != _deflected:
		_deflected = deflected
		deflection_changed.emit(deflected)
	var oriented: bool = not deflected and _dial_north == _nearest_grid_direction(field)
	if oriented != _oriented:
		_oriented = oriented
		oriented_changed.emit(oriented)


static func _nearest_grid_direction(direction: Vector2) -> Vector2i:
	if absf(direction.x) >= absf(direction.y):
		return Vector2i(int(signf(direction.x)), 0)
	return Vector2i(0, int(signf(direction.y)))


func _draw() -> void:
	var center: Vector2 = (size * 0.5).round()
	_draw_dial(center)
	for i: int in LETTERS.size():
		var angle: float = _dial_angle + i * PI / 2.0
		_draw_letter(center + _project(Vector2.from_angle(angle) * LETTER_DISTANCE), LETTERS[i])
	var tip: Vector2 = _project(Vector2.from_angle(_needle_angle) * NEEDLE_LENGTH)
	var side: Vector2 = tip.orthogonal().normalized() * NEEDLE_HALF_WIDTH
	# Severný koniec ručičky je červený (pól S), južný modrý (pól J) – ako magnety v hre.
	draw_colored_polygon(PackedVector2Array([center + side, center + tip, center - side]),
		Magnetism.POLE_COLORS[Magnetism.Pole.S])
	draw_colored_polygon(PackedVector2Array([center - side, center - tip, center + side]),
		Magnetism.POLE_COLORS[Magnetism.Pole.J])


## Ciferník: elipsa 2 : 1 (kruh „ležiaci na podlahe“) s okrajom.
func _draw_dial(center: Vector2) -> void:
	draw_set_transform(center, 0.0, Vector2(1.0, DIAL_RADIUS.y / DIAL_RADIUS.x))
	draw_circle(Vector2.ZERO, DIAL_RADIUS.x + RIM_WIDTH, RIM_COLOR)
	draw_circle(Vector2.ZERO, DIAL_RADIUS.x, DIAL_COLOR)
	draw_set_transform(Vector2.ZERO)


func _draw_letter(at: Vector2, letter: String) -> void:
	var font: Font = get_theme_default_font()
	var text_size: Vector2 = font.get_string_size(letter, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE)
	var baseline: Vector2 = at + Vector2(-text_size.x * 0.5, font.get_ascent(FONT_SIZE) - text_size.y * 0.5)
	draw_string(font, baseline.round(), letter, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, LETTER_COLOR)


## Smer na mriežke (dĺžka v násobkoch polomeru) -> bod na ciferníku v px. Rovnaká izometria
## ako miestnosť, zmenšená na veľkosť ciferníka.
func _project(grid_vector: Vector2) -> Vector2:
	var screen: Vector2 = CompassField.grid_to_screen_direction(grid_vector)
	var unit: float = CompassField.grid_to_screen_direction(Vector2(1, 0)).length()
	return screen / unit * DIAL_RADIUS.length() / sqrt(2.0) if unit > 0.0 else Vector2.ZERO
