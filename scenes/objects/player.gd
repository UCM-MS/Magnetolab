class_name Player
extends GridObject
## Hráč: chodí po políčkach, posun medzi políčkami je animovaný Tweenom.

## Hráč sa pokúsil tlačiť bedňu, ktorá sa rukou nepohne (kovová).
signal push_blocked(box: Box)
## Hráč chcel zapnúť rukavicu alebo prepnúť pól, ale v leveli je rukavica vypnutá.
signal glove_locked_attempt

## Trvanie posunu o jedno políčko (sekundy).
const STEP_DURATION: float = 0.15
## Kam (nad hlavu hráča) priletí pritiahnutý predmet, kým zmizne v inventári.
const PICKUP_OFFSET: Vector2 = Vector2(0, -24)
## Pauza po otočení na mieste, kým sa pri držaní klávesu začne hráč pohybovať (sekundy).
const TURN_DELAY: float = 0.15

## Vstupná akcia -> smer na mriežke. Kvôli izometrii ide každý kláves
## po uhlopriečke obrazovky (W = hore-vpravo, D = dole-vpravo, S = dole-vľavo, A = hore-vľavo).
const INPUT_DIRECTIONS: Dictionary[StringName, Vector2i] = {
	&"move_up": Vector2i(0, -1),
	&"move_right": Vector2i(1, 0),
	&"move_down": Vector2i(0, 1),
	&"move_left": Vector2i(-1, 0),
}

## Obrázky Kuba (64x64, chodidlá na (32, 48) – preto má Body v player.tscn offset (0, -16)).
## Smery doľava sú nepovinné: ak chýbajú, použije sa zrkadlený smer doprava
## (vtedy sa ale rukavica presunie na druhú ruku).
@export var texture_down_right: Texture2D
@export var texture_up_right: Texture2D
@export var texture_down_left: Texture2D
@export var texture_up_left: Texture2D
## Samotná rukavica (svetlosivá, rovnaký rozmer a poloha ako obrázok Kuba).
## Hra ju zafarbí podľa pólu: vypnutá = bez zafarbenia, S = červená, J = modrá.
@export var glove_texture_down_right: Texture2D
@export var glove_texture_up_right: Texture2D
@export var glove_texture_down_left: Texture2D
@export var glove_texture_up_left: Texture2D

## Smer, ktorým sa hráč pozerá (neskôr v ňom bude pôsobiť rukavica).
var facing: Vector2i = Vector2i(1, 0)

## Počas animácie kroku nečítame vstup – hráč je vždy presne na políčku.
var _is_moving: bool = false
## Zostávajúci čas pauzy po otočení; kým je > 0, hráč nekráča.
var _turn_timer: float = 0.0
## Animácia iného objektu, počas ktorej Kubo stojí (kľúč letí do dverí) – pozri hold_during.
var _hold_tween: Tween

@onready var _facing_marker: Node2D = $FacingMarker
@onready var _body: Sprite2D = $Body
@onready var _glove_sprite: Sprite2D = $Body/GloveSprite
@onready var glove: Glove = $Glove
@onready var inventory: Inventory = $Inventory
@onready var _animator: PlayerAnimator = $Animator
@onready var _lamp: PointLight2D = $Lamp


func _ready() -> void:
	super._ready()
	glove.item_pulled.connect(collect)
	glove.state_changed.connect(_update_glove_color)
	glove.force_applied.connect(_on_glove_force_applied)
	_update_glove_color()


func place_on_grid() -> void:
	super.place_on_grid()
	_set_facing(facing)


## Iný smer než facing = len otočenie na mieste. Rovnaký smer = krok
## (pri držaní klávesu až po uplynutí pauzy TURN_DELAY od otočenia).
func _process(delta: float) -> void:
	if _is_moving or is_held():
		return
	_turn_timer = maxf(_turn_timer - delta, 0.0)
	var direction: Vector2i = _read_input_direction()
	if direction == Vector2i.ZERO:
		# Kláves pustený: ďalšie stlačenie v smere pohľadu kráča hneď.
		_turn_timer = 0.0
	elif direction != facing:
		_set_facing(direction)
		_turn_timer = TURN_DELAY
		_animator.play_turn()
		_use_glove()
	elif _turn_timer == 0.0:
		try_step(direction)


## Medzerník = rukavica zap/vyp, Q = prepnutie pólu, E = interakcia s objektom pred hráčom.
func _unhandled_input(event: InputEvent) -> void:
	if is_held():
		return
	if event.is_action_pressed(&"glove_toggle"):
		toggle_glove()
	elif event.is_action_pressed(&"glove_pole"):
		switch_glove_pole()
	elif event.is_action_pressed(&"interact"):
		interact_ahead()


## Interakcia s tým, na čo sa hráč pozerá: najprv zatvorený objekt na hrane pred ním
## (zamknuté dvere, zatvorená mreža), inak objekt na susednom políčku (tabuľa, predmet...),
## a ak tam nič nestojí, označené políčko (stupnica – položenie sponky).
## Cez stenu ani zatvorenú mrežu sa nedá – tabuľa či predmet za nimi nereaguje.
## Otvorené dvere a mreža E nezachytia, takže sa dá zdvihnúť predmet hneď za nimi.
func interact_ahead() -> void:
	var edge_object: EdgeObject = GridManager.get_edge_object(cell, cell + facing)
	if edge_object != null and edge_object.blocks_passage():
		edge_object.interact(self)
		return
	if GridManager.has_wall_between(cell, cell + facing):
		return
	var target: GridObject = GridManager.get_object_at(cell + facing)
	if target != null:
		target.interact(self)
		return
	var floor_scale: FloorScale = GridManager.get_floor_mark(cell + facing) as FloorScale
	if floor_scale != null:
		floor_scale.interact(self)


func toggle_glove() -> void:
	if glove.locked:
		glove_locked_attempt.emit()
		return
	glove.toggle()
	if glove.is_on:
		_animator.flash_glove()
	_use_glove()


func switch_glove_pole() -> void:
	if glove.locked:
		glove_locked_attempt.emit()
		return
	glove.switch_pole()
	if glove.is_on:
		_animator.flash_glove()
	_use_glove()


## Kubo stojí (nekráča, nepoužíva rukavicu ani E), kým beží animácia `tween` iného objektu
## (dvere: kľúč letí do zámky). Logika sa tým nemení, len sa nečíta vstup.
func hold_during(tween: Tween) -> void:
	_hold_tween = tween
	tween.finished.connect(func() -> void: _hold_tween = null)


## V tme (A6) svieti okolo Kuba lampa – vidí len kúsok okolo seba. Zapína ju level.
## Kosoštvorcový tvar svetla (2 : 1) sedí na izometrické políčka.
func set_lamp(on: bool) -> void:
	_lamp.enabled = on


## Beží animácia, počas ktorej Kubo stojí?
func is_held() -> bool:
	return _hold_tween != null


## Malý predmet (pritiahnutý rukavicou alebo zdvihnutý klávesom E) preletí k hráčovi
## a uloží sa do inventára. Ak je inventár plný, predmet ostane ležať.
func collect(item: Item) -> void:
	if inventory.is_full():
		return
	var tween: Tween = item.fly_to(global_position + PICKUP_OFFSET)
	tween.finished.connect(_store_in_inventory.bind(item))


func _store_in_inventory(item: Item) -> void:
	inventory.add(item.data)
	item.queue_free()
	_animator.play_pickup()


## Rukavica pohla objektom alebo ho zatriasla – Kubo pocíti spätný ráz (len vzhľad).
func _on_glove_force_applied(_target: GridObject, attract: bool) -> void:
	_animator.play_recoil(_screen_direction(facing), attract)


## Elektromagnet pôsobí stále, kým je zapnutý – preto ho „použijeme“ po každej zmene
## (zapnutie, prepnutie pólu, otočenie, krok). Vypnutá rukavica nerobí nič.
func _use_glove() -> void:
	glove.act(cell, facing)


## Vráti smer podľa práve držaného klávesu (alebo ZERO).
func _read_input_direction() -> Vector2i:
	for action: StringName in INPUT_DIRECTIONS:
		if Input.is_action_pressed(action):
			return INPUT_DIRECTIONS[action]
	return Vector2i.ZERO


## Otočí sa a ak je cieľové políčko voľné (alebo sa bedňa dá odtlačiť), prejde naň.
## Stenu kontrolujeme ešte pred tlačením – inak by hráč odtlačil bedňu za stenou
## (alebo by dostal hlášku o ťažkej bedni, na ktorú ani nedosiahne).
func try_step(direction: Vector2i) -> void:
	_set_facing(direction)
	var target: Vector2i = cell + direction
	if GridManager.has_wall_between(cell, target):
		return
	var pushed: bool = _try_push(target, direction)
	if not GridManager.can_enter(cell, direction):
		return
	# Najprv sa zmení logika (okamžite), animácia ju len dobehne.
	_is_moving = true
	var tween: Tween = slide_to(target, STEP_DURATION)
	tween.finished.connect(_on_step_finished)
	_animator.play_step(STEP_DURATION, pushed, _screen_direction(direction))
	_use_glove()


func _on_step_finished() -> void:
	_is_moving = false
	_animator.step_finished()


## Môže Kubo ešte niekam ísť? Áno, ak môže vstúpiť na niektoré susedné políčko, odtlačiť
## drevenú bedňu alebo zdvihnúť predmet vedľa seba (políčko sa tým uvoľní – A6: kompas pred
## Kubom na štarte). Ak nie, je uväznený (napr. na moste so železnou bedňou za sebou)
## a level poradí reštart. (Prehľadaním stavov A1–A6 overené: keď sa nemôže pohnúť
## žiadnym smerom, z miestnosti sa už nedostane.)
func can_move_anywhere() -> bool:
	for direction: Vector2i in INPUT_DIRECTIONS.values():
		var target: Vector2i = cell + direction
		if GridManager.can_enter(cell, direction) or _can_push(target, direction) or _can_pick_up(target):
			return true
	return false


## Dá sa predmet na `target` zdvihnúť rukou (E)? Rovnaké podmienky ako Item.interact.
func _can_pick_up(target: Vector2i) -> bool:
	if GridManager.has_wall_between(cell, target) or inventory.is_full():
		return false
	return GridManager.get_object_at(target) is Item


## Dá sa bedňa na `target` odtlačiť rukou smerom `direction`? (bez steny pred ňou, drevená,
## za ňou voľno alebo jama)
func _can_push(target: Vector2i, direction: Vector2i) -> bool:
	if GridManager.has_wall_between(cell, target):
		return false
	var box: Box = GridManager.get_object_at(target) as Box
	return box != null and box.can_be_pushed() \
		and GridManager.can_slide_into(target, direction, box.can_fall_into_abyss())


## Tlačenie rukou (ako Sokoban): bedňu na `target` posunie o 1 políčko, ak je za ňou voľno.
## Len drevené bedne; pri kovovej sa vyšle signál push_blocked (level ukáže hlášku).
## Ak je za bedňou priepasť, bedňa do nej spadne a vyplní ju. Stena za bedňou ju zastaví.
## Vráti, či sa bedňa pohla.
func _try_push(target: Vector2i, direction: Vector2i) -> bool:
	var box: Box = GridManager.get_object_at(target) as Box
	if box == null:
		return false
	if not box.can_be_pushed():
		_animator.play_push_blocked(_screen_direction(direction))
		push_blocked.emit(box)
		return false
	if GridManager.can_slide_into(target, direction, box.can_fall_into_abyss()):
		box.slide_to(target + direction, STEP_DURATION)
		return true
	return false


## Uloží smer pohľadu a natočí šípku pod hráčom na obrazovke.
func _set_facing(direction: Vector2i) -> void:
	facing = direction
	var screen_dir: Vector2 = _screen_direction(direction)
	_facing_marker.rotation = screen_dir.angle()
	_update_body_sprite(screen_dir)


## Smer na mriežke prevedený na smer na obrazovke (jednotkový vektor po uhlopriečke).
func _screen_direction(direction: Vector2i) -> Vector2:
	return (GridManager.cell_to_world(cell + direction) - GridManager.cell_to_world(cell)).normalized()


## Vyberie obrázok Kuba a rukavice podľa smeru na obrazovke: hore = pohľad zozadu,
## dole = spredu. Doľava sa použije vlastný obrázok, a ak nie je, zrkadlí sa smer doprava.
## Animátor dostane meno smeru (down_right...), podľa neho hľadá snímky chôdze a státia.
func _update_body_sprite(screen_dir: Vector2) -> void:
	var up: bool = screen_dir.y < 0.0
	var left: bool = screen_dir.x < 0.0
	var left_texture: Texture2D = texture_up_left if up else texture_down_left
	var mirror: bool = left and left_texture == null
	if left and not mirror:
		_body.texture = left_texture
		_glove_sprite.texture = glove_texture_up_left if up else glove_texture_down_left
	else:
		_body.texture = texture_up_right if up else texture_down_right
		_glove_sprite.texture = glove_texture_up_right if up else glove_texture_down_right
	_body.flip_h = mirror
	_glove_sprite.flip_h = mirror
	var direction_name: String = ("up_" if up else "down_") + ("left" if left and not mirror else "right")
	_animator.set_direction(direction_name)


## Zapnutá rukavica má farbu pólu (S červená, J modrá), vypnutá ostane sivá.
func _update_glove_color() -> void:
	_glove_sprite.modulate = Magnetism.POLE_COLORS[glove.pole] if glove.is_on else Color.WHITE
