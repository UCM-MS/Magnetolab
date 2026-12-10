class_name Gate
extends EdgeObject
## Mreža na hrane medzi políčkami, ovládaná tlačidlom na podlahe. Zatvorená blokuje cestu
## aj lúč rukavice (ako stena), otvorená cez hranu pustí. Môže stáť v ľubovoľnej hrane,
## aj vo vnútri miestnosti v priečke. Mreža o tlačidle nevie: open() a close() na signály
## tlačidla napojí level.

signal opened
signal closed

var is_open: bool = false
## Zatvorenie čaká do konca snímku (pozri close()). Kým čaká, open() ho môže zrušiť.
var _close_requested: bool = false


## Hranu nič neobsadí (mreža nestojí na políčku), takže pri zatváraní netreba čakať,
## kým sa niečo pohne – stačí prepnúť stav.
func blocks_passage() -> bool:
	return not is_open


func open() -> void:
	_close_requested = false
	if is_open:
		return
	is_open = true
	_update_look()
	opened.emit()


## Zatvorenie počkáme do konca snímku (call_deferred): keď hráč zíde z tlačidla a v tom
## istom kroku naň dorazí bedňa, tlačidlo vyšle released a hneď pressed. Mreža sa rozhodne
## až podľa konečného stavu – zbytočne necvakne ani nevyšle signál closed.
func close() -> void:
	_close_requested = true
	_finish_close.call_deferred()


func _finish_close() -> void:
	if not _close_requested or not is_open:
		return
	_close_requested = false
	is_open = false
	_update_look()
	closed.emit()


## Vzhľad = dva obrázky v uzle Look (zatvorená / otvorená mreža), zrkadlí ich EdgeObject.
func _update_look() -> void:
	$Look/Closed.visible = not is_open
	$Look/Open.visible = is_open
