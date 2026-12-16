class_name MagnetStand
extends Magnet
## Stojan na prenosný magnet (A5). Zaberá políčko a sám nie je magnetický – pole má len
## magnet, ktorý na ňom leží. Je to obyčajný permanentný magnet: ťahá hneď, ako ho Kubo
## položí, a prestane, keď ho zoberie (nič sa nezapína). Pôsobí ako Magnet s dosahom
## z údajov položeného magnetu (MagnetData).
##
## E pri stojane: plný stojan = Kubo magnet zoberie (pridá sa na koniec inventára, aj keď
## už jeden nesie); prázdny stojan = položí magnet, ktorý zobral najskôr (Inventory.find_magnet).
## Kubo unesie oba magnety. Výmena sú dve stlačenia E: zober, potom polož ten, čo nesieš.
##
## Meranie: stupnice (FloorScale), ktoré patria k stojanu, mu priradí level (`scales`).
## Po položení magnetu alebo sponky stojan zistí, či magnet na sponku dosiahne, a pošle
## `clip_measured`. Zapisuje a vyhodnocuje to tabuľa výsledkov (ResultsBoard).

## Kubo položil na stojan magnet / zobral ho.
signal magnet_placed(magnet: MagnetData)
signal magnet_taken(magnet: MagnetData)
## Reakcie pre dialógy (vyhodnotia sa po položení magnetu, rozhodne o nich level):
## magnet by dosiahol železo, ale drží ho iný magnet, ktorého sa železo dotýka,
signal iron_held(target: GridObject)
## v rade je zatvorená mreža a za ňou železo, na ktoré by inak dosiahol,
signal gate_blocked(target: GridObject)
## v rade je železo bez steny a mreže medzi nimi, ale ďalej, ako magnet dosiahne,
signal iron_too_far(target: GridObject)
## v žiadnom smere nie je v rade nič železné – ani v dosahu, ani za mrežou, ani ďalej
## (len stojan bez stupnice, pri meraní by to rušilo).
signal nothing_in_line
## Meranie: sponka leží na stupnici stojana na čísle `number` a magnet ju pritiahol
## (`pulled`) alebo ostala ležať. `clip` je sponka (level podľa nej počká, kým dobehne).
signal clip_measured(magnet: MagnetData, number: int, pulled: bool, clip: Item)

## Ako ďaleko sa hľadá železo pre reakciu „príliš ďaleko“ (stačí viac, než má miestnosť políčok).
const FAR_SEARCH_DISTANCE: int = 64

## Magnet, ktorý na stojane leží na začiatku (prázdne = prázdny stojan).
@export var magnet: MagnetData

## Stupnice, ktoré k stojanu patria (FloorScale.stand). Priradí ich level.
var scales: Array[FloorScale] = []

@onready var _magnet_look: Node2D = $MagnetLook


func _ready() -> void:
	super._ready()
	_update_look()


func has_field() -> bool:
	return magnet != null


func get_range() -> int:
	return magnet.range_cells if magnet != null else 0


## E: plný stojan = zobrať magnet, prázdny = položiť prvý zobraný (pozri popis triedy).
func interact(player: Player) -> void:
	if magnet != null:
		if not player.inventory.is_full():
			player.inventory.add(_take_magnet())
		return
	var carried: MagnetData = player.inventory.find_magnet()
	if carried != null:
		player.inventory.remove(carried)
		_place_magnet(carried)


## Plný stojan: magnet sa dá zobrať, ak je v inventári miesto. Prázdny: ak Kubo nesie magnet.
func can_interact(player: Player) -> bool:
	if magnet != null:
		return not player.inventory.is_full()
	return player.inventory.find_magnet() != null


func get_prompt_height() -> float:
	return 44.0


## Kubo zobral magnet: pole zmizne a železo, ktoré magnet držal, môže hneď pritiahnuť
## iný magnet v dosahu.
func _take_magnet() -> MagnetData:
	var taken: MagnetData = magnet
	magnet = null
	_update_look()
	magnet_taken.emit(taken)
	Magnet.refresh_all(get_tree())
	return taken


## Kubo položil magnet: najprv zmeriame sponky (ešte ležia tam, kam ich Kubo dal) a zistíme
## reakcie, potom magnet (aj ostatné) hneď potiahne, čo dosiahne.
func _place_magnet(placed: MagnetData) -> void:
	magnet = placed
	_update_look()
	var measurements: Array[Dictionary] = []
	for floor_scale: FloorScale in scales:
		measurements.append_array(_measure(floor_scale))
	_report_reactions()
	Magnet.refresh_all(get_tree())
	magnet_placed.emit(placed)
	_emit_measurements(measurements)


## Kubo položil sponku na stupnicu `floor_scale` tohto stojana (signál FloorScale.clip_placed).
func on_clip_placed(floor_scale: FloorScale, _clip: Item) -> void:
	if magnet == null:
		return
	var measurements: Array[Dictionary] = _measure(floor_scale)
	Magnet.refresh_all(get_tree())
	_emit_measurements(measurements)


## Leží na stupnici sponka? Ak áno, dosiahne na ňu magnet? Rovnaké pravidlo ako pri
## priťahovaní: prvý magnetický objekt v rade v dosahu, ktorý nedrží iný magnet.
## (Sponku na čísle 1 magnet drží – aj to je „pritiahol“.) Vráti 0 alebo 1 záznam.
func _measure(floor_scale: FloorScale) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var index: int = floor_scale.find_clip_index()
	if magnet == null or index < 0:
		return result
	var clip: Item = GridManager.get_object_at(floor_scale.get_cell(index)) as Item
	var direction: Vector2i = floor_scale.get_cell(0) - cell
	var first: GridObject = GridManager.find_first_magnetic_object(cell, direction, get_range())
	var pulled: bool = first == clip and not is_held_by_other_magnet(clip)
	result.append({"number": index + 1, "pulled": pulled, "clip": clip})
	return result


func _emit_measurements(measurements: Array[Dictionary]) -> void:
	for m: Dictionary in measurements:
		clip_measured.emit(magnet, m["number"], m["pulled"], m["clip"])


## Reakcie po položení magnetu, v každom smere najviac jedna: železo v dosahu drží iný
## magnet / železo v dosahu je za zatvorenou mrežou / železo je v rade, ale ďalej, než
## magnet dosiahne. Sponka na vlastnej stupnici sa nepočíta – o tej hovorí meranie.
func _report_reactions() -> void:
	for direction: Vector2i in DIRECTIONS:
		var target: GridObject = GridManager.find_first_magnetic_object(cell, direction, get_range())
		if target != null:
			# Na susednom políčku už niet čo ťahať – tam ho drží aj tento magnet.
			if is_plain_iron(target) and GridManager.cell_distance(cell, target.cell) > 1 \
					and is_held_by_other_magnet(target):
				iron_held.emit(target)
			continue
		var behind_gate: GridObject = GridManager.find_first_magnetic_object(cell, direction, get_range(), true)
		if is_plain_iron(behind_gate):
			gate_blocked.emit(behind_gate)
			continue
		var far: GridObject = GridManager.find_first_magnetic_object(cell, direction, FAR_SEARCH_DISTANCE)
		if is_plain_iron(far) and not _is_clip_on_own_scale(far):
			iron_too_far.emit(far)
	if scales.is_empty() and not _has_iron_in_line():
		nothing_in_line.emit()


## Je v niektorom smere v rade železo (v akejkoľvek vzdialenosti, aj za zatvorenou mrežou)?
func _has_iron_in_line() -> bool:
	for direction: Vector2i in DIRECTIONS:
		if is_plain_iron(GridManager.find_first_magnetic_object(cell, direction, FAR_SEARCH_DISTANCE, true)):
			return true
	return false


func _is_clip_on_own_scale(target: GridObject) -> bool:
	for floor_scale: FloorScale in scales:
		var index: int = floor_scale.find_clip_index()
		if index >= 0 and GridManager.get_object_at(floor_scale.get_cell(index)) == target:
			return true
	return false


## Dočasný vzhľad: magnet (polovica S červená, polovica J modrá) vo veľkosti z údajov.
func _update_look() -> void:
	_magnet_look.visible = magnet != null
	if magnet != null:
		_magnet_look.scale = Vector2.ONE * magnet.look_scale
