extends Node
## Autoload: hudba na pozadí.
## V hlavnom menu hrá pieseň stále dokola. V miestnosti hrá oveľa tichšie a po každom
## dohraní nasleduje prestávka. Kým hovorí profesor Magnetón, hudbu navyše stíši kompresor
## na zbernici Music (sidechain zo zbernice Voice v default_bus_layout.tres) – v kóde
## dialógov sa preto o hudbu netreba starať.

const SONG: AudioStream = preload("res://audio/music/hlavne_menu_song.ogg")
## Pieseň je nahlas zmastrovaná (asi -13 LUFS), dabing má -18 LUFS.
## V menu nikto nehovorí, v miestnosti musí byť hudba hlboko pod rečou.
const MENU_VOLUME_DB: float = -6.0
const LEVEL_VOLUME_DB: float = -22.0
## Prestávka v miestnosti medzi dvoma prehratiami piesne (sekundy).
const LEVEL_PAUSE: float = 60.0
## Plynulý prechod hlasitosti pri prechode z menu do miestnosti a späť (sekundy).
const FADE_TIME: float = 1.5

var _player := AudioStreamPlayer.new()
var _pause_timer := Timer.new()
var _in_level: bool = false
var _fade: Tween


func _ready() -> void:
	# Hudba hrá ďalej aj počas pauzy (otvorený dialóg zastaví hru).
	process_mode = Node.PROCESS_MODE_ALWAYS
	_player.stream = SONG
	_player.bus = &"Music"
	_player.finished.connect(_on_song_finished)
	add_child(_player)
	_pause_timer.one_shot = true
	_pause_timer.timeout.connect(_player.play)
	add_child(_pause_timer)


## Hlavné menu: pieseň naplno a dokola.
func play_menu() -> void:
	_in_level = false
	_pause_timer.stop()
	_fade_to(MENU_VOLUME_DB)
	if not _player.playing:
		_player.play()


## Miestnosť: rozohraná pieseň sa len stíši, po jej konci príde prestávka.
## Reštart miestnosti (R) volá túto funkciu znova – vtedy sa nič nezmení.
func play_level() -> void:
	if _in_level:
		return
	_in_level = true
	_fade_to(LEVEL_VOLUME_DB)
	if not _player.playing:
		_player.play()


func _on_song_finished() -> void:
	if _in_level:
		_pause_timer.start(LEVEL_PAUSE)
	else:
		_player.play()


func _fade_to(volume_db: float) -> void:
	if _fade != null:
		_fade.kill()
	if not _player.playing:
		_player.volume_db = volume_db
		return
	_fade = create_tween()
	_fade.tween_property(_player, "volume_db", volume_db, FADE_TIME)
