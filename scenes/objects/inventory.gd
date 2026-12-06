class_name Inventory
extends Node
## Inventár hráča: malé predmety (kľúče, mince...), ktoré pritiahla rukavica.
## Pamätá si len druh predmetu (ItemData) – samotný uzol predmetu po zdvihnutí zmizne.

## Zmenil sa obsah inventára (HUD prekreslí sloty).
signal changed(items: Array[ItemData])
## Pribudol predmet (level podľa toho napr. ukáže spätnú väzbu k tipu).
signal item_added(item: ItemData)

## Počet slotov v inventári.
const MAX_SLOTS: int = 6

var items: Array[ItemData] = []


func is_full() -> bool:
	return items.size() >= MAX_SLOTS


func add(item: ItemData) -> void:
	items.append(item)
	changed.emit(items)
	item_added.emit(item)


func remove(item: ItemData) -> void:
	items.erase(item)
	changed.emit(items)


func has_item(item: ItemData) -> bool:
	return items.has(item)


## Magnet, ktorý Kubo položí na prázdny stojan ako ďalší, alebo null. Kubo unesie viac
## magnetov (A5: oba) a kladie ich v poradí, v akom ich zobral – zobraný magnet sa pridá
## na koniec inventára, takže ďalší na položenie je prvý magnet zľava.
func find_magnet() -> MagnetData:
	var index: int = next_magnet_index(items)
	return items[index] as MagnetData if index >= 0 else null


## Index magnetu, ktorý sa položí ako ďalší (-1 = Kubo nenesie magnet). Statická, aby
## HUD zvýraznil ten istý slot podľa rovnakého pravidla ako stojan.
static func next_magnet_index(list: Array[ItemData]) -> int:
	for i: int in list.size():
		if list[i] is MagnetData:
			return i
	return -1


## Prvý kľúč v inventári, alebo null.
func find_key() -> ItemData:
	for item: ItemData in items:
		if item.is_key:
			return item
	return null
