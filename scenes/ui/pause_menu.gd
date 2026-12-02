class_name PauseMenu
extends Control
## Pauza v miestnosti (Esc): pokračovať, reštartovať miestnosť alebo sa vrátiť do menu.
## Samotné pozastavenie hry rieši HUD, toto okno len ukazuje tlačidlá.

signal resume_requested
signal restart_requested
signal menu_requested


func _ready() -> void:
	visible = false
	%ResumeButton.pressed.connect(resume_requested.emit)
	%RestartButton.pressed.connect(restart_requested.emit)
	%MenuButton.pressed.connect(menu_requested.emit)


func open() -> void:
	visible = true
	%ResumeButton.grab_focus()


func close() -> void:
	visible = false
