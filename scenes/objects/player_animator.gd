class_name PlayerAnimator
extends Node
## Živšia animácia Kuba: poskok pri kroku, dýchanie pri státí, poskok pri otočení a zdvihnutí,
## naklonenie pri tlačení, spätný ráz a záblesk rukavice. Mení LEN vzhľad (polohu obrázka
## `body`, veľkosť tieňa, snímky) – políčko Kuba a herná logika sa tým nikdy nemenia.
##
## Každý druh pohybu má vlastný „kanál“ (poskok, naklonenie) s najviac jedným Tweenom: nový
## pohyb starý zruší, takže sa nesčítavajú a Kubo sa vždy vráti presne na miesto. Výsledná
## poloha obrázka sa každý snímok poskladá z kanálov a zaokrúhli na celé pixely (pixel art).
##
## Snímky od grafičiek sú nepovinné (pozri README, „Animácia Kuba“): ak v art/characters/
## existuje kubo_<smer>_walk_1.png, kubo_<smer>_walk_2.png... (alebo _idle_), prehrávajú sa;
## ak nie, Kubo sa hýbe len posúvaním celého obrázka.

## Obrázok Kuba (Body) a rukavice (jeho dieťa) a tieň na zemi. Nastavené v player.tscn.
@export var body: Sprite2D
@export var glove_sprite: Sprite2D
@export var shadow: Node2D

## Poskok pri kroku (px). Celý krok trvá Player.STEP_DURATION.
## Bez kreslených snímok chôdze poskok naznačuje krok sám (3 px); so snímkami krok kreslí
## Roberta, poskok je len jemný (1 px), aby sa nebil s pohybom nôh na snímkach.
const STEP_HOP_HEIGHT: float = 3.0
const STEP_HOP_HEIGHT_WITH_FRAMES: float = 1.0
## Poskok pri otočení na mieste (px, s).
const TURN_HOP_HEIGHT: float = 1.0
const TURN_HOP_DURATION: float = 0.1
## Poskok, keď Kubovi pribudne predmet do inventára (px, s).
const PICKUP_HOP_HEIGHT: float = 2.0
const PICKUP_HOP_DURATION: float = 0.15
## Tlačenie: o koľko px sa Kubo nakloní k bedni (pri drevenej počas kroku, pri ťažkej
## sa nakloní a vráti) a ako dlho trvá náklon tam alebo späť pri ťažkej bedni.
const PUSH_LEAN: float = 2.0
const PUSH_LEAN_DURATION: float = 0.07
## Spätný ráz rukavice (px, s): magnet ťahá rukavicu k objektu alebo ju od neho odtláča.
const RECOIL_DISTANCE: float = 2.0
const RECOIL_DURATION: float = 0.06
## Záblesk rukavice pri zapnutí a prepnutí pólu: ako veľmi zosvetlie a ako dlho dohasína.
const GLOVE_FLASH_COLOR: Color = Color(1.8, 1.8, 1.8)
const GLOVE_FLASH_DURATION: float = 0.25
## Dýchanie: o 1 px hore a späť, jedno nadýchnutie za BREATH_PERIOD sekúnd.
## Začne až po IDLE_DELAY sekundách bez pohybu (pri chôdzi by rušilo).
const BREATH_HEIGHT: float = 1.0
const BREATH_PERIOD: float = 1.6
const IDLE_DELAY: float = 0.4
## Tieň sa pri najvyššom poskoku (STEP_HOP_HEIGHT) zmenší na tento násobok.
const SHADOW_MIN_SCALE: float = 0.7
## Rýchlosť prehrávania snímok od grafičiek (snímky za sekundu).
const WALK_FPS: float = 12.0
const IDLE_FPS: float = 3.0
## Medzi dvoma krokmi (kláves držaný) je chvíľa bez kroku – snímky chôdze vtedy nepreskočia
## na státie, ak ďalší krok príde do WALK_GRACE sekúnd.
const WALK_GRACE: float = 0.05
## Kde hľadať snímky a ako sa volajú (%s = smer, napr. down_right; %d = číslo od 1).
const FRAME_PATH: String = "res://art/characters/kubo_%s_%s_%d.png"
const GLOVE_FRAME_PATH: String = "res://art/characters/kubo_glove_%s_%s_%d.png"
## Viac snímok sa nehľadá (ochrana pred nekonečným hľadaním).
const MAX_FRAMES: int = 16

## Kanály pohybu: poskok (px nahor) a naklonenie (px na obrazovke).
var _hop: float = 0.0
var _lean: Vector2 = Vector2.ZERO
var _hop_tween: Tween
var _lean_tween: Tween
var _flash_tween: Tween
## Ako dlho Kubo nič nerobí (pre dýchanie a snímky státia) a ako dlho kráča (pre snímky chôdze).
var _idle_time: float = 0.0
var _walk_time: float = 0.0
var _is_walking: bool = false
## Smer obrázka (down_right...) a obrázky pre neho, ktoré vybral Player (bez animácie).
var _direction: String = ""
var _base_body: Texture2D
var _base_glove: Texture2D
## Nájdené snímky: kľúč „smer/druh“ (napr. down_right/walk) -> [snímky Kuba, snímky rukavice].
var _frame_cache: Dictionary = {}


func _process(delta: float) -> void:
	if _is_walking:
		_walk_time += delta
	else:
		_idle_time += delta
		if _idle_time > WALK_GRACE:
			_walk_time = 0.0
	_update_frame()
	_apply_offsets()


## Player vybral obrázky pre nový smer pohľadu (`direction` = down_right, up_left...).
func set_direction(direction: String) -> void:
	_direction = direction
	_base_body = body.texture
	_base_glove = glove_sprite.texture
	_update_frame()


## Krok na susedné políčko trvá `duration`. Pri tlačení drevenej bedne Kubo neposkočí,
## ale opiera sa do nej (`push_screen_dir` = smer kroku na obrazovke).
func play_step(duration: float, pushing: bool, push_screen_dir: Vector2) -> void:
	_is_walking = true
	_idle_time = 0.0
	if pushing:
		_set_lean(push_screen_dir * PUSH_LEAN, duration * 0.5, duration * 0.5)
	else:
		var height: float = STEP_HOP_HEIGHT_WITH_FRAMES if _has_frames("walk") else STEP_HOP_HEIGHT
		_play_hop(height, duration)


## Krok dobehol. Ak hneď nasleduje ďalší (kláves je stále stlačený), chôdza plynulo pokračuje.
func step_finished() -> void:
	_is_walking = false


func play_turn() -> void:
	_idle_time = 0.0
	_play_hop(TURN_HOP_HEIGHT, TURN_HOP_DURATION)


func play_pickup() -> void:
	_idle_time = 0.0
	_play_hop(PICKUP_HOP_HEIGHT, PICKUP_HOP_DURATION)


## Ťažká bedňa sa rukou nepohne: Kubo sa do nej oprie a vráti sa.
func play_push_blocked(screen_dir: Vector2) -> void:
	_idle_time = 0.0
	_set_lean(screen_dir * PUSH_LEAN, PUSH_LEAN_DURATION, PUSH_LEAN_DURATION)


## Rukavica pôsobí na objekt v smere `screen_dir` (smer pohľadu na obrazovke). Podľa zákona
## akcie a reakcie pôsobí rovnako veľká sila aj na rukavicu, opačným smerom: priťahovaný
## objekt ťahá rukavicu k sebe (Kubo sa nakloní dopredu), odpudzovaný ju odtláča (dozadu).
func play_recoil(screen_dir: Vector2, attract: bool) -> void:
	_idle_time = 0.0
	var direction: Vector2 = screen_dir if attract else -screen_dir
	_set_lean(direction * RECOIL_DISTANCE, RECOIL_DURATION, RECOIL_DURATION)


## Krátky záblesk rukavice (zapnutie, prepnutie pólu). Farbu pólu (modulate) nastavuje
## Player, záblesk mení len self_modulate – navzájom sa neprepisujú.
func flash_glove() -> void:
	if _flash_tween:
		_flash_tween.kill()
	glove_sprite.self_modulate = GLOVE_FLASH_COLOR
	_flash_tween = create_tween()
	_flash_tween.tween_property(glove_sprite, "self_modulate", Color.WHITE, GLOVE_FLASH_DURATION)


## Poskok výšky `height` s trvaním `duration` (hore a dole po oblúku). Starý poskok zruší.
func _play_hop(height: float, duration: float) -> void:
	if _hop_tween:
		_hop_tween.kill()
	_hop_tween = create_tween()
	_hop_tween.tween_method(func(t: float) -> void: _hop = sin(t * PI) * height, 0.0, 1.0, duration)
	_hop_tween.finished.connect(func() -> void: _hop = 0.0)


## Naklonenie na `offset` (za `there` sekúnd) a späť na miesto (za `back` sekúnd).
## Staré naklonenie zruší – vždy sa začína od aktuálnej polohy a končí na nule.
func _set_lean(offset: Vector2, there: float, back: float) -> void:
	if _lean_tween:
		_lean_tween.kill()
	_lean_tween = create_tween()
	_lean_tween.tween_property(self, "_lean", offset, there)
	_lean_tween.tween_property(self, "_lean", Vector2.ZERO, back)


## Poskladá polohu obrázka z kanálov (zaokrúhlenú na celé pixely) a veľkosť tieňa.
func _apply_offsets() -> void:
	var breath: float = 0.0
	if _idle_time >= IDLE_DELAY and not _has_frames("idle"):
		# Prvú polovicu periódy je Kubo o pixel vyššie (nádych), druhú na mieste.
		breath = BREATH_HEIGHT if fmod(_idle_time - IDLE_DELAY, BREATH_PERIOD) < BREATH_PERIOD * 0.5 else 0.0
	var offset: Vector2 = _lean + Vector2(0.0, -_hop - breath)
	body.position = offset.round()
	var lift: float = clampf(_hop / STEP_HOP_HEIGHT, 0.0, 1.0)
	shadow.scale = Vector2.ONE * lerpf(1.0, SHADOW_MIN_SCALE, lift)


## Vyberie snímku od grafičiek (chôdza / státie), ak existuje; inak základný obrázok smeru.
func _update_frame() -> void:
	if _direction.is_empty():
		return
	var body_texture: Texture2D = _base_body
	var glove_texture: Texture2D = _base_glove
	if (_is_walking or _walk_time > 0.0) and _has_frames("walk"):
		var frames: Array = _get_frames("walk")
		var index: int = int(_walk_time * WALK_FPS) % frames[0].size()
		body_texture = frames[0][index]
		glove_texture = frames[1][index]
	elif _idle_time >= IDLE_DELAY and _has_frames("idle"):
		var frames: Array = _get_frames("idle")
		var index: int = int((_idle_time - IDLE_DELAY) * IDLE_FPS) % frames[0].size()
		body_texture = frames[0][index]
		glove_texture = frames[1][index]
	body.texture = body_texture
	glove_sprite.texture = glove_texture


func _has_frames(kind: String) -> bool:
	return not _get_frames(kind)[0].is_empty()


## Snímky pre aktuálny smer a druh: [snímky Kuba, snímky rukavice]. Hľadajú sa raz
## (kubo_<smer>_<druh>_1.png, _2...) až po prvé chýbajúce číslo. Chýbajúca snímka
## rukavice sa nahradí základnou rukavicou smeru.
func _get_frames(kind: String) -> Array:
	var key: String = _direction + "/" + kind
	if not _frame_cache.has(key):
		var bodies: Array[Texture2D] = []
		var gloves: Array[Texture2D] = []
		for number: int in range(1, MAX_FRAMES + 1):
			var path: String = FRAME_PATH % [_direction, kind, number]
			if not ResourceLoader.exists(path):
				break
			bodies.append(load(path))
			var glove_path: String = GLOVE_FRAME_PATH % [_direction, kind, number]
			gloves.append(load(glove_path) if ResourceLoader.exists(glove_path) else _base_glove)
		_frame_cache[key] = [bodies, gloves]
	return _frame_cache[key]
