class_name Hud
extends CanvasLayer
## HUD: inventár (sloty s ikonami predmetov), kompas, dialógové okno profesora Magnetóna a pauza.

## Hráč v pauze alebo po dokončení miestnosti zvolil Hlavné menu.
signal menu_requested
## Hráč v pauze alebo po dokončení miestnosti chce miestnosť odznova.
signal restart_requested
## Hráč po dokončení miestnosti zvolil Ďalšia miestnosť.
signal next_level_requested

## Veľkosť jedného slotu inventára (px). Slot má v Theme okraj 4 px, ikona má teda presne
## 32 × 32 = svoju skutočnú veľkosť – pri 2× zväčšení okna ostane ostrá (celé pixely).
const SLOT_SIZE: Vector2 = Vector2(40, 40)
## Vzhľad slotu je v Theme (resources/ui_theme.tres) pod týmto názvom.
const SLOT_THEME_TYPE: StringName = &"InventorySlot"
## Slot s magnetom, ktorý Kubo položí na stojan ako ďalší (žltý rámček, A5).
const NEXT_SLOT_THEME_TYPE: StringName = &"InventorySlotNext"

## Sloty a ich ikony (v poradí zľava).
var _slot_panels: Array[PanelContainer] = []
var _slot_icons: Array[TextureRect] = []

@onready var dialog_box: DialogBox = $DialogBox
@onready var compass: CompassView = $Compass
@onready var _slots: Container = $InventoryPanel/Margin/Content/Slots
@onready var _pause_menu: PauseMenu = $PauseMenu
@onready var _complete_menu: LevelCompleteMenu = $LevelCompleteMenu


func _ready() -> void:
	for i: int in Inventory.MAX_SLOTS:
		_slots.add_child(_create_slot())
	show_inventory([])
	_pause_menu.resume_requested.connect(_set_paused.bind(false))
	_pause_menu.restart_requested.connect(restart_requested.emit)
	_pause_menu.menu_requested.connect(menu_requested.emit)
	_complete_menu.next_requested.connect(next_level_requested.emit)
	_complete_menu.restart_requested.connect(restart_requested.emit)
	_complete_menu.menu_requested.connect(menu_requested.emit)


## Esc riešime tu, lebo HUD beží stále – Esc tak funguje aj pri otvorenom dialógu,
## keď je zvyšok hry pozastavený.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel") and not _complete_menu.visible:
		_set_paused(not _pause_menu.visible)
		get_viewport().set_input_as_handled()


## Pauza zastaví hru aj otvorený dialóg (nereaguje na klávesy a jeho dabing stíchne).
## Po pauze ostane hra stáť, ak je dialóg ešte otvorený – ten si pauzu riadi sám.
func _set_paused(paused: bool) -> void:
	if paused:
		_pause_menu.open()
	else:
		_pause_menu.close()
	dialog_box.process_mode = Node.PROCESS_MODE_PAUSABLE if paused else Node.PROCESS_MODE_ALWAYS
	get_tree().paused = paused or dialog_box.is_open()


## Prázdny slot: rámček s miestom na ikonu.
func _create_slot() -> Control:
	var slot := PanelContainer.new()
	slot.custom_minimum_size = SLOT_SIZE
	slot.theme_type_variation = SLOT_THEME_TYPE
	var icon := TextureRect.new()
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	slot.add_child(icon)
	_slot_panels.append(slot)
	_slot_icons.append(icon)
	return slot


## Prekreslí sloty podľa obsahu inventára (prázdne sloty ostanú prázdne). Magnet, ktorý
## Kubo položí na stojan ako ďalší, má zvýraznený slot.
func show_inventory(items: Array[ItemData]) -> void:
	var next_magnet: int = Inventory.next_magnet_index(items)
	for i: int in _slot_icons.size():
		var has_item: bool = i < items.size()
		_slot_icons[i].texture = items[i].icon if has_item else null
		_slot_icons[i].tooltip_text = items[i].display_name if has_item else ""
		_slot_panels[i].theme_type_variation = NEXT_SLOT_THEME_TYPE if i == next_magnet else SLOT_THEME_TYPE
	# Kompas v rohu obrazovky, kým ho Kubo nesie.
	compass.visible = items.any(func(item: ItemData) -> bool: return item.is_compass)


## Obrazovka výhry. Hra stojí, kým si hráč nevyberie, čo ďalej.
func show_level_complete(has_next_level: bool) -> void:
	get_tree().paused = true
	_complete_menu.open(has_next_level)


## Všetky texty pre hráča idú cez dialógové okno.
func show_dialog(dialog: DialogData) -> void:
	dialog_box.show_dialog(dialog)
