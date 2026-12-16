class_name Door
extends EdgeObject
## Zamknuté dvere v stene (na hrane medzi políčkami). Otvoria sa samy, keď Kubo stojí na
## políčku pred nimi (`cell`) a má v inventári kľúč – po dokončení kroku na toto políčko
## alebo keď mu kľúč pribudne, kým tam stojí. Na smere pohľadu nezáleží. Kľúč najprv
## preletí od Kuba do zámky, až potom sa dvere otvoria. Funguje aj E pred dverami.
## Zatvorené sú ako stena (blokujú cestu aj lúč), otvorené cez hranu pustia.
## Dvere patria do zadnej (vysokej) steny – strana UP alebo LEFT.

signal opened
## Hráč skúsil otvoriť dvere bez kľúča (E).
signal locked_attempt
## Kubo prišiel na políčko pred dverami bez kľúča (level ukáže hlášku len prvýkrát).
signal locked_arrival

## Výška otvoru dverí (px). Obrázky dverí (art/objects/door_*.png, kotva (16, 56)) sú
## nakreslené na túto výšku, stenu nad ňou (nadpražie) dokreslí RoomWalls.
const OPENING_HEIGHT: float = 48.0
## Ako dlho letí kľúč od Kuba do zámky (sekundy).
const KEY_FLY_DURATION: float = 0.3

var is_open: bool = false
## Kľúč práve letí do zámky – dvere sa nemajú otvárať druhýkrát.
var _opening: bool = false


func _ready() -> void:
	super._ready()
	GridManager.object_entered_cell.connect(_on_object_entered_cell)


func place_on_grid() -> void:
	super.place_on_grid()
	# Dvere patria do zadnej (vysokej) steny – v nízkom leme vpredu by vyzerali zle.
	if side == Side.RIGHT or side == Side.DOWN:
		push_warning("%s: dvere majú byť v zadnej stene (strana UP alebo LEFT)." % name)


func blocks_passage() -> bool:
	return not is_open


func get_opening_height() -> float:
	return OPENING_HEIGHT


## E pred dverami: s kľúčom sa otvoria rovnako ako samy, bez kľúča Magnetón povie, že treba kľúč.
func interact(player: Player) -> void:
	if is_open or _opening:
		return
	if player.inventory.find_key() == null:
		locked_attempt.emit()
		return
	_open_with_key(player)


## Dvere ikonku E nemajú: s kľúčom sa otvoria samy a bez kľúča by lákala len na hlášku,
## ktorú Magnetón povie sám pri prvom príchode. E pred dverami (interact) funguje ďalej.
func can_interact(_player: Player) -> bool:
	return false


## Kubovi pribudol predmet (level napojí Inventory.item_added). Reaguje sa len na kľúč –
## zdvihnutie iného predmetu pred dverami nemá vyvolať hlášku o zamknutých dverách.
func on_item_added(item: ItemData, player: Player) -> void:
	if item.is_key:
		check_player_in_front(player)


## Kubo stojí na políčku pred dverami (dokončil krok alebo dostal kľúč).
## S kľúčom sa dvere otvoria, bez neho príde locked_arrival.
func check_player_in_front(player: Player) -> void:
	if is_open or _opening or player.cell != cell:
		return
	if player.inventory.find_key() == null:
		locked_arrival.emit()
		return
	_open_with_key(player)


## Hráč vstúpil na políčko pred dverami. Logika kroku sa mení skôr než animácia –
## dvere sa preto pozrú až na konci snímku a počkajú, kým Kubo krok dokončí.
func _on_object_entered_cell(obj: GridObject, entered_cell: Vector2i) -> void:
	if obj is Player and entered_cell == cell:
		_check_after_step.call_deferred(obj)


func _check_after_step(player: Player) -> void:
	if player.is_sliding():
		await player.slide_finished
	check_player_in_front(player)


## Kľúč zmizne z inventára a preletí (ikona) od Kuba do zámky, potom sa dvere otvoria.
## Kým kľúč letí, Kubo stojí (Player.hold_during).
func _open_with_key(player: Player) -> void:
	var key: ItemData = player.inventory.find_key()
	_opening = true
	player.inventory.remove(key)
	var flying_key := Sprite2D.new()
	flying_key.texture = key.icon
	# Kľúč letí ponad Kuba aj stenu (v Y Sort by sa schoval za Kuba, ktorý stojí pred dverami).
	flying_key.z_index = 1
	add_child(flying_key)
	flying_key.global_position = player.global_position + Player.PICKUP_OFFSET
	var tween: Tween = create_tween()
	tween.tween_property(flying_key, "global_position", $Look/KeyHole.global_position, KEY_FLY_DURATION) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.finished.connect(flying_key.queue_free)
	tween.finished.connect(_open)
	player.hold_during(tween)


## Otvorenie len prepne is_open a obrázok (Look/Closed → Look/Open) – GridManager sa na
## priechod pýta cez blocks_passage().
func _open() -> void:
	_opening = false
	is_open = true
	$Look/Closed.visible = false
	$Look/Open.visible = true
	opened.emit()
