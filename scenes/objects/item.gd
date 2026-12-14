class_name Item
extends GridObject
## Malý predmet na zemi (kľúč, kocka, fľaša...). Kým leží, zaberá políčko ako bedňa.
## Železný predmet rukavica pritiahne – preletí (aj ponad priepasť) k hráčovi do inventára.
## Akýkoľvek predmet na susednom políčku pred hráčom zdvihne aj ruka (E).

## Ako dlho trvá prelet predmetu k hráčovi (sekundy).
const FLY_DURATION: float = 0.35

@export var data: ItemData


func _ready() -> void:
	super._ready()
	$Sprite2D.texture = data.icon


## E: hráč stojí pred predmetom a pozerá sa naň – zdvihne ho rukou do inventára
## (Player.interact_ahead už overil, že medzi nimi nie je stena ani zatvorená mreža).
func interact(player: Player) -> void:
	player.collect(self)


## Zdvihnúť sa dá, kým má Kubo v inventári miesto.
func can_interact(player: Player) -> bool:
	return not player.inventory.is_full()


func get_prompt_height() -> float:
	return 36.0


## Železný predmet lúč zastaví (pôsobí naň), cez drevený či plastový prejde.
func is_magnetic() -> bool:
	return Magnetism.is_magnetic(data.material_type)


## Ako na predmet pôsobí magnet (rozhoduje Magnetism; malé predmety nemajú póly).
func get_magnetic_force(magnet_pole: Magnetism.Pole) -> Magnetism.Force:
	return Magnetism.force(magnet_pole, data.material_type, Magnetism.Pole.NONE)


## Predmet opustí mriežku a preletí na pozíciu `target`. Letí priamo, nie po políčkach –
## preto mu priepasť nevadí. Vráti Tween, aby volajúci vedel, kedy prelet skončil.
func fly_to(target: Vector2) -> Tween:
	GridManager.unregister_object(self)
	$Shadow.visible = false
	_stop_shake()
	if _move_tween:
		_move_tween.kill()
	_move_tween = create_tween()
	_move_tween.tween_property(self, "global_position", target, FLY_DURATION)
	return _move_tween
