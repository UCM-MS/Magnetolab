class_name StuckCondition
extends Node
## Jedna podmienka zaseknutia (dieťa uzla StuckWatch): objekt `target` stojí na jednom
## z políčok `cells` (súradnice mriežky ako v mapách miestností). Prázdny `target` = Kubo.
## Prázdne `cells` = na políčku nezáleží. `in_pit` = bedňa spadla do jamy (vyplnila ju) –
## bez neho sa bedňa v jame nepočíta, je to už podlaha.
## Zdvihnutý predmet (napr. kľúč v inventári) podmienku nesplní – už neleží na mriežke.

@export var target: GridObject
@export var cells: Array[Vector2i] = []
@export var in_pit: bool = false


## Platí podmienka? `player` = Kubo (keď `target` nie je nastavený).
func is_met(player: Player) -> bool:
	var obj: GridObject = target if target != null else player
	if not is_instance_valid(obj):
		return false # predmet už zmizol (zdvihnutý)
	# Bedňa v jame je z mriežky odhlásená (vyplnila jamu), predmet v lete tiež.
	var fallen: bool = obj is Box and not obj.is_on_grid()
	var placed: bool = fallen if in_pit else obj.is_on_grid()
	return placed and (cells.is_empty() or cells.has(obj.cell))
