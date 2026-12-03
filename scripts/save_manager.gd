extends Node
## Autoload: pamäť hry medzi spusteniami – postup hráča a nastavenia.
## Údaje držíme v premenných a do súboru user://save.cfg ich zapisuje save_game().

const SAVE_PATH: String = "user://save.cfg"

## Sekcie a kľúče v uloženom súbore.
const SECTION_PROGRESS: String = "progress"
const SECTION_SETTINGS: String = "settings"
const KEY_UNLOCKED_LEVELS: String = "unlocked_levels"
const KEY_LAST_LEVEL: String = "last_level"
const KEY_MUSIC_VOLUME: String = "music_volume"
const KEY_SFX_VOLUME: String = "sfx_volume"
const KEY_FULLSCREEN: String = "fullscreen"

## Prvá miestnosť je odomknutá vždy.
const FIRST_LEVEL_ID: String = "A1"
## Úvodná animácia pred prvou miestnosťou (prehrá sa raz za spustenie hry).
const INTRO_SCENE: String = "res://scenes/ui/intro_cutscene.tscn"
## Cesta k scéne miestnosti podľa jej identifikátora ("A1" -> level_a1.tscn).
const LEVEL_SCENE_FORMAT: String = "res://scenes/levels/level_%s.tscn"
## Hlasitosť je číslo od 0.0 (ticho) po 1.0 (naplno).
const DEFAULT_VOLUME: float = 1.0
const MUSIC_BUS: StringName = &"Music"
const SFX_BUS: StringName = &"SFX"

## Identifikátory odomknutých miestností, napr. ["A1", "A2"].
var unlocked_levels: PackedStringArray = [FIRST_LEVEL_ID]
## Posledná hraná miestnosť (prázdne = hráč ešte nehral).
var last_level: String = ""
var music_volume: float = DEFAULT_VOLUME
var sfx_volume: float = DEFAULT_VOLUME
var fullscreen: bool = false
## Úvodná animácia sa už v tomto spustení hry prehrala. Neukladá sa do súboru –
## po vypnutí a zapnutí hry sa pred A1 prehrá znova.
var intro_played: bool = false


## Autoload sa spustí pri štarte hry – hneď načítame uložené údaje.
func _ready() -> void:
	# Beží aj počas pauzy (otvorený dialóg zastaví hru) – kvôli F11.
	process_mode = Node.PROCESS_MODE_ALWAYS
	load_game()


## F11 prepne celú obrazovku kdekoľvek v hre (v menu aj v miestnosti) a nastavenie sa uloží.
## Autoload beží stále, preto je to tu a nie v každej scéne zvlášť.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"toggle_fullscreen"):
		set_fullscreen(not fullscreen)
		get_viewport().set_input_as_handled()


# --- Uloženie a načítanie ---

## Existuje uložená hra? Súbor nestačí: vzniká už pri zmene nastavení,
## preto sa pýtame, či hráč už nejakú miestnosť hral.
func has_save() -> bool:
	return not last_level.is_empty()


## Zapíše všetky údaje do súboru.
func save_game() -> void:
	var config := ConfigFile.new()
	config.set_value(SECTION_PROGRESS, KEY_UNLOCKED_LEVELS, unlocked_levels)
	config.set_value(SECTION_PROGRESS, KEY_LAST_LEVEL, last_level)
	config.set_value(SECTION_SETTINGS, KEY_MUSIC_VOLUME, music_volume)
	config.set_value(SECTION_SETTINGS, KEY_SFX_VOLUME, sfx_volume)
	config.set_value(SECTION_SETTINGS, KEY_FULLSCREEN, fullscreen)
	var error: Error = config.save(SAVE_PATH)
	if error != OK:
		push_error("Hru sa nepodarilo uložiť (chyba %d)" % error)


## Načíta údaje zo súboru a použije nastavenia. Bez súboru ostanú predvolené hodnoty.
## Kľúče, ktoré už nepoužívame (napr. „variant“ zo starších verzií), sa jednoducho ignorujú
## a pri najbližšom uložení zo súboru zmiznú.
func load_game() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) == OK:
		unlocked_levels = config.get_value(SECTION_PROGRESS, KEY_UNLOCKED_LEVELS, PackedStringArray([FIRST_LEVEL_ID]))
		last_level = config.get_value(SECTION_PROGRESS, KEY_LAST_LEVEL, "")
		music_volume = config.get_value(SECTION_SETTINGS, KEY_MUSIC_VOLUME, DEFAULT_VOLUME)
		sfx_volume = config.get_value(SECTION_SETTINGS, KEY_SFX_VOLUME, DEFAULT_VOLUME)
		fullscreen = config.get_value(SECTION_SETTINGS, KEY_FULLSCREEN, false)
	_apply_settings()


# --- Postup hráča ---

func unlock_level(id: String) -> void:
	if not is_level_unlocked(id):
		unlocked_levels.append(id)
		save_game()


func is_level_unlocked(id: String) -> bool:
	return unlocked_levels.has(id)


func level_scene_path(id: String) -> String:
	return LEVEL_SCENE_FORMAT % id.to_lower()


## Scéna, ktorou sa miestnosť spúšťa: pred prvou miestnosťou je raz za spustenie hry
## úvodná animácia (tá potom sama spustí A1), inak rovno scéna miestnosti.
func start_scene_path(id: String) -> String:
	if id == FIRST_LEVEL_ID and not intro_played:
		return INTRO_SCENE
	return level_scene_path(id)


## Existuje už scéna miestnosti? (Odomknutá miestnosť ešte nemusí byť hotová, napr. A6.)
func level_exists(id: String) -> bool:
	return not id.is_empty() and ResourceLoader.exists(level_scene_path(id))


## Hráč vstupuje do miestnosti: zapamätáme si ju (tlačidlo Pokračovať).
func set_current_level(id: String) -> void:
	last_level = id
	save_game()


## Vymaže postup hráča. Nastavenia (hlasitosť, celá obrazovka) ostanú.
func reset_progress() -> void:
	unlocked_levels = [FIRST_LEVEL_ID]
	last_level = ""
	save_game()


# --- Nastavenia: každá zmena sa hneď použije aj uloží ---

func set_music_volume(volume: float) -> void:
	music_volume = volume
	_apply_bus_volume(MUSIC_BUS, volume)
	save_game()


func set_sfx_volume(volume: float) -> void:
	sfx_volume = volume
	_apply_bus_volume(SFX_BUS, volume)
	save_game()


func set_fullscreen(enabled: bool) -> void:
	fullscreen = enabled
	_apply_fullscreen(enabled)
	save_game()


func _apply_settings() -> void:
	_apply_bus_volume(MUSIC_BUS, music_volume)
	_apply_bus_volume(SFX_BUS, sfx_volume)
	_apply_fullscreen(fullscreen)


func _apply_bus_volume(bus: StringName, volume: float) -> void:
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index(bus), volume)


func _apply_fullscreen(enabled: bool) -> void:
	# V okne štartujeme maximalizovaní: okno 1920 × 1080 sa na Full HD obrazovke s lištou
	# a titulkom okna nezmestí, Windows ho oreže a obraz aj klikanie sa posunú.
	var mode: DisplayServer.WindowMode = DisplayServer.WINDOW_MODE_FULLSCREEN if enabled else DisplayServer.WINDOW_MODE_MAXIMIZED
	DisplayServer.window_set_mode(mode)
