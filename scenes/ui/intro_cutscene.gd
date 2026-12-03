extends Control
## Úvodná animácia (Kubo zaspí) pred prvou miestnosťou. Prehrá sa raz za spustenie hry –
## o tom rozhoduje SaveManager.start_scene_path(). Po skončení alebo preskočení spustí A1.

## Po tomto čase od začiatku sa dá animácia preskočiť (aby ju neodklikol omylom
## kláves, ktorým hráč práve stlačil „Hrať“).
const SKIP_DELAY: float = 0.5

@onready var _video: VideoStreamPlayer = $Video/Player

var _elapsed: float = 0.0
var _finished: bool = false


func _ready() -> void:
	SaveManager.intro_played = true
	_video.finished.connect(_go_to_first_level)
	_video.play()


func _process(delta: float) -> void:
	_elapsed += delta


## Enter, medzerník, E, Esc alebo klik myšou animáciu preskočí.
func _unhandled_input(event: InputEvent) -> void:
	if _elapsed < SKIP_DELAY:
		return
	var skip: bool = event.is_action_pressed(&"ui_accept") \
		or event.is_action_pressed(&"ui_cancel") \
		or event.is_action_pressed(&"interact") \
		or (event is InputEventMouseButton and event.pressed)
	if skip:
		get_viewport().set_input_as_handled()
		_go_to_first_level()


func _go_to_first_level() -> void:
	if _finished:
		return
	_finished = true
	_video.stop()
	get_tree().change_scene_to_file.call_deferred(
		SaveManager.level_scene_path(SaveManager.FIRST_LEVEL_ID))
