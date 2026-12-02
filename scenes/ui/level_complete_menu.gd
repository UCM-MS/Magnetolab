class_name LevelCompleteMenu
extends Control
## Obrazovka výhry po kartičke „Čo si zistil“: ďalšia miestnosť, zopakovať alebo menu.

signal next_requested
signal restart_requested
signal menu_requested


func _ready() -> void:
	visible = false
	%NextButton.pressed.connect(next_requested.emit)
	%RestartButton.pressed.connect(restart_requested.emit)
	%MenuButton.pressed.connect(menu_requested.emit)


## Ak ďalšia miestnosť ešte nie je hotová, tlačidlo Ďalej vedie do menu.
func open(has_next_level: bool) -> void:
	%NextButton.visible = has_next_level
	visible = true
	if has_next_level:
		%NextButton.grab_focus()
	else:
		%MenuButton.grab_focus()
