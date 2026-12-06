class_name StuckWatch
extends Node
## Známe zaseknutie miestnosti (nájdené prehľadaním stavov): keď platia VŠETKY podmienky
## (deti StuckCondition), z miestnosti sa už nedá vyjsť bez reštartu a Magnetón poradí R.
## Level sa pýta všetkých StuckWatch po každom dobehnutom posune (Level._check_stuck).
## Nezaberá políčko a nič nekreslí. Podmienky musia byť overené modelom: nikdy nesmú platiť
## v stave, z ktorého sa dá ešte vyhrať.

## Skupina, cez ktorú level nájde všetky zaseknutia.
const GROUP: StringName = &"stuck_watches"


func _ready() -> void:
	add_to_group(GROUP)


## Platia všetky podmienky? (uzol bez podmienok neplatí nikdy)
func is_met(player: Player) -> bool:
	var conditions: Array[Node] = get_children().filter(func(n: Node) -> bool: return n is StuckCondition)
	if conditions.is_empty():
		return false
	for condition: StuckCondition in conditions:
		if not condition.is_met(player):
			return false
	return true
