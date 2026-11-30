class_name Magnet
extends GridObject
## Permanentný magnet na podlahe. Priťahuje obyčajné železo (bedne, kľúče, sponky...),
## ktoré je v rade vedľa neho najviac `get_range()` políčok ďaleko. Ďalej jeho pole nesiaha.
## Je to aj základ stojana na magnet (MagnetStand) – ten má pole, len kým na ňom magnet leží.

## Štyri smery na mriežke – magnet pôsobí okolo seba na všetky strany.
const DIRECTIONS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
## Skupina všetkých magnetov – po zmene (položenie magnetu, otvorenie mreže...) sa znova
## pozrú do svojich radov (refresh_all).
const MAGNETS_GROUP: StringName = &"magnets"

## Dosah magnetu v políčkach (silnejší magnet = väčší dosah).
@export_range(1, 10) var range_cells: int = 2


func _ready() -> void:
	super._ready()
	add_to_group(MAGNETS_GROUP)


## Všetky magnety v scéne sa hneď pozrú do svojich radov (nečakajú na ďalší krok Kuba).
static func refresh_all(tree: SceneTree) -> void:
	tree.call_group(MAGNETS_GROUP, &"attract_in_range")


## Po umiestnení na mriežku pritiahne železo, ktoré je už v dosahu, a odteraz sleduje,
## či sa na mriežke niečo nepohlo (príchod aj odchod – napr. zdvihnutý predmet uvoľní cestu).
## CONNECT_DEFERRED: reagujeme až po dokončení posunu, nie uprostred neho (posun iného
## objektu môže spustiť ďalší posun).
func place_on_grid() -> void:
	super.place_on_grid()
	GridManager.object_entered_cell.connect(_on_grid_changed, CONNECT_DEFERRED)
	GridManager.object_left_cell.connect(_on_grid_changed, CONNECT_DEFERRED)
	attract_in_range()


## Má magnet práve pole? Pevný magnet vždy, stojan len s položeným magnetom.
func has_field() -> bool:
	return true


## Dosah v políčkach (stojan ho berie z údajov položeného magnetu).
func get_range() -> int:
	return range_cells


## Magnet je zo železa – lúč rukavice sa na ňom zastaví. Prázdny stojan nie je magnetický.
func is_magnetic() -> bool:
	return has_field()


func _on_grid_changed(_obj: GridObject, _cell: Vector2i) -> void:
	attract_in_range()


## V každom smere nájde prvý magnetický objekt v dosahu (cez nemagnetické veci pole prejde,
## stena a zatvorená mreža ho zastavia). Ak je to obyčajné železo a nedrží ho iný magnet,
## pritiahne ho k sebe (posúva sa, kým nie je na susednom políčku alebo nenarazí; priepasť
## ho zastaví). Najviac (vzdialenosť - 1) krokov – to ho dovedie presne vedľa magnetu.
func attract_in_range() -> void:
	if not has_field():
		return
	for direction: Vector2i in DIRECTIONS:
		var target: GridObject = GridManager.find_first_magnetic_object(cell, direction, get_range())
		if is_plain_iron(target) and not is_held_by_other_magnet(target):
			target.slide_until_blocked(-direction, GridManager.cell_distance(cell, target.cell) - 1)


## Obyčajné (nezmagnetizované) železo priťahujú OBA póly – tak ho spoznáme bez toho,
## aby sme riešili, ktorým pólom je magnet otočený. Bedne s pólom neťahá – v dosahu
## Magnetu ich podľa pravidiel návrhu levelov ani nesmie byť. Závora zámku je obyčajné železo.
static func is_plain_iron(target: GridObject) -> bool:
	if target is LockBolt:
		return true
	if not (target is Box or target is Item):
		return false
	return target.get_magnetic_force(Magnetism.Pole.S) == Magnetism.Force.ATTRACT \
		and target.get_magnetic_force(Magnetism.Pole.J) == Magnetism.Force.ATTRACT


## Železo, ktoré sa dotýka INÉHO magnetu, ostane pri ňom: sila magnetu s diaľkou rýchlo
## slabne, takže ho z diaľky neodtiahne ani silnejší magnet (a dva magnety si ho nebudú
## donekonečna preťahovať). Magnet za stenou či zatvorenou mrežou sa nepočíta – cez ňu
## jeho pole nedosiahne. Keď magnet zoberieme, železo už nedrží (has_field).
func is_held_by_other_magnet(target: GridObject) -> bool:
	for direction: Vector2i in DIRECTIONS:
		var neighbor: Vector2i = target.cell + direction
		if GridManager.has_wall_between(target.cell, neighbor):
			continue
		var other: Magnet = GridManager.get_object_at(neighbor) as Magnet
		if other != null and other != self and other.has_field():
			return true
	return false
