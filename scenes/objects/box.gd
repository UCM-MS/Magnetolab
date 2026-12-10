class_name Box
extends GridObject
## Bedňa. Rukou sa dá tlačiť len drevená (o 1 políčko). Kovové sú príliš ťažké:
## železné a magnetické hýbe len rukavica, hliníkové, medené a zlaté sa nepohnú vôbec.
## Bedňa-magnet je ako školský tyčový magnet: na jednej strane pól S, na opačnej J.

## Strana bedne-magnetu, kde je severný pól S (opačná strana je J) – určuje aj os magnetu.
## NONE = obyčajná bedňa. Smery ako pri pohybe hráča: UP = W, RIGHT = D, DOWN = S, LEFT = A.
## Nové hodnoty len na koniec (scéna si pamätá číslo).
enum PoleSide { NONE, UP, RIGHT, DOWN, LEFT }
## Smer na mriežke pre každú stranu (NONE nemá smer).
const POLE_SIDE_DIRECTIONS: Dictionary[PoleSide, Vector2i] = {
	PoleSide.NONE: Vector2i.ZERO,
	PoleSide.UP: Vector2i(0, -1),
	PoleSide.RIGHT: Vector2i(1, 0),
	PoleSide.DOWN: Vector2i(0, 1),
	PoleSide.LEFT: Vector2i(-1, 0),
}

## Dočasné farby podľa materiálu (kým grafici nedodajú sprity).
const MATERIAL_COLORS: Dictionary[Magnetism.MaterialType, Color] = {
	Magnetism.MaterialType.IRON: Color(0.45, 0.49, 0.54),
	Magnetism.MaterialType.WOOD: Color(0.62, 0.42, 0.22),
	Magnetism.MaterialType.ALUMINIUM: Color(0.85, 0.88, 0.93),
	Magnetism.MaterialType.COPPER: Color(0.82, 0.46, 0.26),
	Magnetism.MaterialType.PLASTIC: Color(0.55, 0.8, 0.9),
	Magnetism.MaterialType.GOLD: Color("#e8c547"), # jasne žltá, aby sa nepomýlila s meďou
}
## Obrázky od grafikov. Materiál, ktorý tu nie je (zlato, plast), sa kreslí polygónmi.
## Stred políčka je v obrázku 64x64 na (32, 48) – offset Sprite2D nastaví _update_look.
const MATERIAL_TEXTURES: Dictionary[Magnetism.MaterialType, Texture2D] = {
	Magnetism.MaterialType.WOOD: preload("res://art/objects/box_wood.png"),
	Magnetism.MaterialType.IRON: preload("res://art/objects/box_iron.png"),
	Magnetism.MaterialType.ALUMINIUM: preload("res://art/objects/box_aluminium.png"),
	Magnetism.MaterialType.COPPER: preload("res://art/objects/box_copper.png"),
}
## Bedňa-magnet podľa strany s pólom S (na obrázku červená stena kocky; J je modrá).
const MAGNET_TEXTURES: Dictionary[PoleSide, Texture2D] = {
	PoleSide.UP: preload("res://art/objects/box_magnet_s_up.png"),
	PoleSide.RIGHT: preload("res://art/objects/box_magnet_s_right.png"),
	PoleSide.DOWN: preload("res://art/objects/box_magnet_s_down.png"),
	PoleSide.LEFT: preload("res://art/objects/box_magnet_s_left.png"),
}
## Malé kocky (zatiaľ 128 x 128, kreslia sa na polovicu – pozri OBJECT_TEXTURE_WIDTH).
const SMALL_TEXTURES: Dictionary[Magnetism.MaterialType, Texture2D] = {
	Magnetism.MaterialType.IRON: preload("res://art/objects/cube_iron.png"),
	Magnetism.MaterialType.COPPER: preload("res://art/objects/cube_copper.png"),
	Magnetism.MaterialType.ALUMINIUM: preload("res://art/objects/cube_aluminium.png"),
	Magnetism.MaterialType.GOLD: preload("res://art/objects/cube_gold.png"),
}
## Šírka obrázka objektu v hre (px). Väčší obrázok sa zmenší (kocky sú zatiaľ 128 x 128,
## kreslia sa na polovicu), kotva ostane v rovnakom mieste: (32, 48) z 64, (64, 96) zo 128.
const OBJECT_TEXTURE_WIDTH: float = 64.0
## O koľko svetlejšie/tmavšie sú steny kocky oproti základnej farbe.
const SHADE_AMOUNT: float = 0.2
## Vrch kocky (polygón Top v box.tscn): stred a polovičné rozmery v smere osí mriežky.
## Bod (u, v) na vrchu (u, v od -0,5 po 0,5 v smere +x a +y mriežky) je na obrazovke
## TOP_CENTER + u * TOP_AXIS_X + v * TOP_AXIS_Y. Podľa toho delíme vrch magnetu na polovice S a J.
const TOP_CENTER: Vector2 = Vector2(0, -24)
const TOP_AXIS_X: Vector2 = Vector2(24, 12)
const TOP_AXIS_Y: Vector2 = Vector2(-24, 12)
## Veľkosť políčka s písmenom pólu (Label) – na vycentrovanie.
const POLE_LETTER_SIZE: Vector2 = Vector2(16, 14)
## Výška vrchu kocky nad stredom políčka (px) = o koľko bedňa v jame klesne, aby bol
## jej vrch zarovno s podlahou. Obrázok od grafikov má kocku vyššiu než dočasné polygóny
## (polygón Top v box.tscn má stred na y = -24).
const SPRITE_TOP_HEIGHT: float = 32.0
const POLYGON_TOP_HEIGHT: float = 24.0
## Obrázok malej kocky: stred vrchu je asi 21 px nad stredom políčka (kocka 128 x 128
## zmenšená na polovicu: vrchný roh 30 px nad stredom, vrch široký asi 37 px).
const SMALL_SPRITE_TOP_HEIGHT: float = 21.0
## Malá kocka = bedňa zmenšená na polovicu. Polygóny sa zmenšia okolo stredu políčka (0, 0),
## takže kocka stojí na strede políčka.
const SMALL_SCALE: float = 0.5

@export var material_type: Magnetism.MaterialType = Magnetism.MaterialType.IRON
## Kde má bedňa-magnet pól S (opačná strana je J). NONE = obyčajná bedňa.
@export var s_side: PoleSide = PoleSide.NONE
## Malá kocka: menší vzhľad, inak sa správa ako bedňa (padá do jamy, stláča tlačidlo,
## kovová sa rukou nedá tlačiť).
@export var is_small: bool = false


func _ready() -> void:
	super._ready()
	if is_bar_magnet() and not Magnetism.is_magnetic(material_type):
		push_warning("%s: permanentný magnet musí byť zo železa, póly sa ignorujú." % name)
		s_side = PoleSide.NONE
	_update_look()


## Je bedňa permanentný magnet (má póly S a J)?
func is_bar_magnet() -> bool:
	return s_side != PoleSide.NONE


## Ktorým pólom je bedňa-magnet otočená k magnetu, ktorý je od nej smerom `toward_magnet`
## (smer na mriežke od bedne k rukavici). Zboku (kolmo na os) alebo bez smeru vráti NONE.
func get_pole_toward(toward_magnet: Vector2i) -> Magnetism.Pole:
	var s_direction: Vector2i = POLE_SIDE_DIRECTIONS[s_side]
	if s_direction == Vector2i.ZERO:
		return Magnetism.Pole.NONE
	if toward_magnet == s_direction:
		return Magnetism.Pole.S
	if toward_magnet == -s_direction:
		return Magnetism.Pole.J
	return Magnetism.Pole.NONE


## Rukou sa dá tlačiť len drevená bedňa – kovové sú príliš ťažké.
func can_be_pushed() -> bool:
	return material_type == Magnetism.MaterialType.WOOD


## Bedňa, ktorá sa posunie na priepasť (rukavicou, magnetom aj rukou), do nej spadne
## a vyplní ju – vznikne z nej podlaha (most).
func can_fall_into_abyss() -> bool:
	return true


## Bedňa v jame klesne o celú svoju výšku – podľa toho, či sa kreslí obrázok alebo polygóny
## (malá kocka je nižšia, preto klesne menej).
func get_fall_depth() -> float:
	if $Sprite2D.visible:
		return SMALL_SPRITE_TOP_HEIGHT if is_small else SPRITE_TOP_HEIGHT
	return POLYGON_TOP_HEIGHT * _get_look_scale()


## Zmenšenie vzhľadu: malá kocka je polovičná, bedňa v plnej veľkosti.
func _get_look_scale() -> float:
	return SMALL_SCALE if is_small else 1.0


## Lúč rukavice sa zastaví len na železnej bedni (aj s pólom); cez ostatné prejde.
func is_magnetic() -> bool:
	return Magnetism.is_magnetic(material_type)


## Ako na bedňu pôsobí magnet s daným pólom, ktorý je od bedne smerom `toward_magnet`
## (rozhoduje Magnetism). Obyčajné železo priťahujú oba póly z ktorejkoľvek strany.
## Bedňa-magnet: rozhoduje pól otočený k magnetu (opačný priťahuje, rovnaký odpudzuje);
## zboku ju pole neposúva (len by ju otáčalo – rukavica ju zatrasie). Bez smeru (ZERO) nie:
## tak ju Magnet na podlahe nepovažuje za obyčajné železo.
func get_magnetic_force(magnet_pole: Magnetism.Pole, toward_magnet: Vector2i = Vector2i.ZERO) -> Magnetism.Force:
	if not is_bar_magnet():
		return Magnetism.force(magnet_pole, material_type, Magnetism.Pole.NONE)
	var facing: Magnetism.Pole = get_pole_toward(toward_magnet)
	if facing == Magnetism.Pole.NONE:
		return Magnetism.Force.NONE
	return Magnetism.force(magnet_pole, material_type, facing)


## Nastaví vzhľad bedne: obrázok, ak ho materiál (malá kocka, magnet podľa pólu S) má,
## inak prefarbené polygóny (malá kocka zmenšené). Polygónovému magnetu vyfarbí vrch na
## polovice S a J.
func _update_look() -> void:
	var texture: Texture2D = _get_texture()
	var use_sprite: bool = texture != null
	$Sprite2D.texture = texture
	$Sprite2D.visible = use_sprite
	if use_sprite:
		$Sprite2D.scale = Vector2.ONE * (OBJECT_TEXTURE_WIDTH / texture.get_width())
		# Kotva (stred podstavy) je štvrtinu výšky pod stredom obrázka: (32, 48) v 64 x 64,
		# (64, 96) v 128 x 128. Offset je v pixeloch obrázka (pred zmenšením).
		$Sprite2D.offset = Vector2(0.0, -texture.get_height() * 0.25)
	var look_scale: Vector2 = Vector2.ONE * _get_look_scale()
	for face: Node2D in [$Left, $Right, $Top, $MagnetTop]:
		face.scale = look_scale
	for face: Polygon2D in [$Left, $Right, $Top]:
		face.visible = not use_sprite

	var base: Color = MATERIAL_COLORS[material_type]
	$Top.color = base.lightened(SHADE_AMOUNT)
	$Left.color = base
	$Right.color = base.darkened(SHADE_AMOUNT)
	$MagnetTop.visible = is_bar_magnet() and not use_sprite
	if $MagnetTop.visible:
		var s_direction: Vector2i = POLE_SIDE_DIRECTIONS[s_side]
		_paint_pole_half($MagnetTop/SHalf, $MagnetTop/SLetter, s_direction, Magnetism.Pole.S)
		_paint_pole_half($MagnetTop/JHalf, $MagnetTop/JLetter, -s_direction, Magnetism.Pole.J)


## Obrázok bedne podľa druhu (null = obrázok ešte nie je, kreslí sa polygónmi).
func _get_texture() -> Texture2D:
	if is_small:
		return SMALL_TEXTURES.get(material_type)
	if is_bar_magnet():
		return MAGNET_TEXTURES.get(s_side)
	return MATERIAL_TEXTURES.get(material_type)


## Vyfarbí polovicu vrchu bedne-magnetu, ktorá je na strane `direction` (smer na mriežke),
## a doprostred nej dá písmeno pólu. Delí sa kolmo na os magnetu.
func _paint_pole_half(half: Polygon2D, letter: Label, direction: Vector2i, half_pole: Magnetism.Pole) -> void:
	var along := Vector2(direction)
	var across := Vector2(-direction.y, direction.x)
	half.polygon = PackedVector2Array([
		_top_point(-0.5 * across),
		_top_point(0.5 * along - 0.5 * across),
		_top_point(0.5 * along + 0.5 * across),
		_top_point(0.5 * across),
	])
	half.color = Magnetism.POLE_COLORS[half_pole]
	letter.text = "S" if half_pole == Magnetism.Pole.S else "J"
	letter.position = _top_point(0.25 * along) - POLE_LETTER_SIZE * 0.5


## Bod na vrchu kocky: (u, v) v jednotkách mriežky od stredu vrchu -> poloha na obrazovke.
func _top_point(uv: Vector2) -> Vector2:
	return TOP_CENTER + uv.x * TOP_AXIS_X + uv.y * TOP_AXIS_Y
