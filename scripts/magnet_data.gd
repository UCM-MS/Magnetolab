class_name MagnetData
extends ItemData
## Údaje o prenosnom magnete (Megamagnet, Drobec...). Jeden .tres na magnet – ďalší magnet
## pribudne novým súborom. Kubo ho nosí v inventári ako predmet (meno a ikona sú z ItemData),
## položí ho na stojan (MagnetStand) a tam magnet pôsobí. Magnet je zo železa (material_type).

## Dosah magnetu v políčkach (silnejší magnet = väčší dosah).
@export_range(1, 10) var range_cells: int = 2
## Veľkosť dočasného vzhľadu na stojane (1 = plná veľkosť). Veľký magnet nemusí byť silnejší.
@export_range(0.2, 1.5) var look_scale: float = 1.0
