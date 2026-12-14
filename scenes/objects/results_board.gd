class_name ResultsBoard
extends GridObject
## Tabuľa výsledkov merania (A5). Pre každý magnet ukazuje jeho dosah zmeraný sponkou,
## kým nie je zmeraný, „?“. Meno magnetu je z jeho údajov (MagnetData).
## Výsledok sa zapíše, až keď je nájdená hranica: magnet sponku pritiahol z čísla n
## a z čísla n + 1 už nie. Pamätá sa to pre magnet, nie pre stojan (magnety sa dajú vymeniť).
## O dialógoch (otázka záveru, spätná väzba) rozhoduje level; tabuľa po správnej odpovedi
## len otvorí svoju mrežu.

## Kubo stlačil E pri tabuli.
signal read_requested(board: ResultsBoard)

## Skupina, cez ktorú level nájde tabuľu.
const BOARDS_GROUP: StringName = &"results_boards"
## Čo sa ukáže namiesto čísla, kým magnet nie je zmeraný.
const UNKNOWN_RESULT: String = "?"

## Magnety, ktoré sa merajú (v poradí riadkov na tabuli).
@export var magnets: Array[MagnetData] = []
## Mreža, ktorá sa otvorí po správnej odpovedi na otázku záveru.
@export var gate: Gate
## Nadpis dialógu, keď si Kubo tabuľu prečíta (E).
@export var title: String = "Výsledky merania"

## Čísla, z ktorých magnet sponku pritiahol / nepritiahol.
var _pulled_from: Dictionary[MagnetData, Array] = {}
var _stayed_at: Dictionary[MagnetData, Array] = {}
## Zapísané výsledky: magnet -> dosah.
var _results: Dictionary[MagnetData, int] = {}

@onready var _text: Label = $Board/Text


func _ready() -> void:
	super._ready()
	add_to_group(BOARDS_GROUP)
	_update_text()


func interact(_player: Player) -> void:
	read_requested.emit(self)


func can_interact(_player: Player) -> bool:
	return true


func get_prompt_height() -> float:
	return 58.0


## Zapíše jedno meranie. Vráti true, ak sa ním práve našla hranica (výsledok sa zapísal).
func record(magnet: MagnetData, number: int, pulled: bool) -> bool:
	if _results.has(magnet) or not magnets.has(magnet):
		return false
	var entries: Dictionary[MagnetData, Array] = _pulled_from if pulled else _stayed_at
	if not entries.has(magnet):
		entries[magnet] = []
	if not entries[magnet].has(number):
		entries[magnet].append(number)
	for n: int in _pulled_from.get(magnet, []):
		if _stayed_at.get(magnet, []).has(n + 1):
			_results[magnet] = n
			_update_text()
			return true
	return false


func is_measured(magnet: MagnetData) -> bool:
	return _results.has(magnet)


## Sú zmerané všetky magnety?
func is_complete() -> bool:
	for magnet: MagnetData in magnets:
		if not _results.has(magnet):
			return false
	return true


## Správna odpoveď na otázku záveru – otvorí sa mreža.
func solve() -> void:
	if gate != null:
		gate.open()


## Riadky tabule: „Megamagnet: 2“, „Drobec: ?“.
func get_results_text() -> String:
	var lines: PackedStringArray = []
	for magnet: MagnetData in magnets:
		var value: String = str(_results[magnet]) if _results.has(magnet) else UNKNOWN_RESULT
		lines.append("%s: %s" % [magnet.display_name, value])
	return "\n".join(lines)


## Dialóg s výsledkami (E pri tabuli).
func get_results_dialog() -> DialogData:
	var page := DialogPage.new()
	page.title = title
	page.text = get_results_text()
	return DialogData.from_page(page)


func _update_text() -> void:
	_text.text = get_results_text()
