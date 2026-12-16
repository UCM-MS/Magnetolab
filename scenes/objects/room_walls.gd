class_name RoomWalls
extends Node2D
## Kreslí steny miestnosti na hranách medzi políčkami (štýl The Sims). KDE steny sú, rozhoduje
## GridManager (obvod miestnosti z podlahy + nakreslené priečky); tento uzol ich len nakreslí.
## Vzhľad: obrázky zo sady `art_set` (art/tiles/steny/<sada>/<kus>_<sada>.png, sadu vyberá
## LevelData.wall_art_set). Kus, ktorý v sade chýba (alebo prázdna sada), sa kreslí dočasnými
## polygónmi – obrázok sedí presne na polygón, ktorý nahrádza.
##
## Každý úsek steny (jedna hrana) a každý stĺpik je samostatný uzol. Uzol stojí v strede
## hrany, takže ho Y Sort zaradí medzi objekty: objekt na políčku ZA stenou sa kreslí
## pred ňou (stena ho prekryje), objekt na políčku PRED stenou až po nej.
##
## Súradnice v tomto skripte sú „súradnice mriežky“ ako Vector2 – aj s polovicami
## (stred hrany, roh políčka). Na obrazovku ich prevedie _grid_to_local().

# --- Výšky stien v pixeloch nad podlahou: JEDINÉ miesto, kde sa menia (rozhodnú grafičky) ---
## Vysoká zadná stena – len na zadnom okraji CELÉHO levelu (na obrazovke hore vľavo a hore
## vpravo). Steny okolo prázdna vo vnútri levelu (napr. pri chodbe v A3) určuje
## _perimeter_height: za podlahou výška priečky, pred podlahou lem.
const BACK_WALL_HEIGHT: float = 64.0
## Lem – nízka stena na prednom obvode (nezakrýva Kuba ani bedne pred ňou).
const FRONT_WALL_HEIGHT: float = 8.0
## Priečka vo vnútri miestnosti (placeholder 24 px – pri 8 px bola za bedňami takmer neviditeľná).
const PARTITION_HEIGHT: float = 24.0
## Nízka priečka (značky „wall_low“) – rovnako vysoká ako lem, aby nezakrývala, čo je za ňou
## (v A5 žliabok so závorou). Logicky je to stena, mení sa len výška.
const LOW_PARTITION_HEIGHT: float = FRONT_WALL_HEIGHT

## Hrúbka steny v políčkach (1/8 políčka = 4 px na šírku obrazovky).
const WALL_THICKNESS: float = 0.125
## Stĺpik je o kúsok vyšší než najvyššia stena, ktorá v ňom končí – zakryje spoj stien.
const POST_EXTRA_HEIGHT: float = 2.0
## O koľko px (Y Sort) sa zárubňa zaradí pred dvere / mrežu – stačí, aby bola tesne pred nimi.
const JAMB_SORT_GAP: float = 0.5

## Smery k susedom na mriežke.
const DIRECTIONS: Array[Vector2i] = [Vector2i(-1, 0), Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1)]
## Obvodová stena v týchto smeroch je vzadu (za políčkom) – tá je vysoká. Ostatné sú lem.
const BACK_DIRECTIONS: Array[Vector2i] = [Vector2i(-1, 0), Vector2i(0, -1)]

## Smer steny (os). Stena na ľavej/pravej hrane leží pozdĺž osi y mriežky („/“ na obrazovke),
## stena na hornej/dolnej hrane pozdĺž osi x („\“). Čísla sú bity, aby sa dali spájať.
const AXIS_SLASH: int = 1     # „/“ – hrana v smere ±x
const AXIS_BACKSLASH: int = 2 # „\“ – hrana v smere ±y

## Dočasné farby (svetlo zľava hore: plocha natočená doprava je tmavšia).
const FACE_SLASH_COLOR: Color = Color(0.66, 0.68, 0.74)
const FACE_BACKSLASH_COLOR: Color = Color(0.83, 0.85, 0.9)
const TOP_COLOR: Color = Color(0.45, 0.47, 0.53)

## --- Obrázky stien od grafičiek ---
## Priečinok a meno súboru: art/tiles/steny/lvl1/wall_back_slash_lvl1.png (kus, sada).
const ART_PATH: String = "res://art/tiles/steny/%s/%s_%s.png"
## Ozdobný variant zadnej steny: wall_back_slash_lvl3_extra1.png (kus, sada, číslo od 1).
const DECORATION_PATH: String = "res://art/tiles/steny/%s/%s_%s_extra%d.png"
## Najviac toľko ozdobných stien (s kresbami) v jednej miestnosti, ak level neurčí inak
## (LevelData.wall_decorations_max).
const MAX_DECORATIONS_PER_ROOM: int = 2
## Ozdobné varianty sa hľadajú podľa mena od extra1 po toto číslo.
const MAX_DECORATION_VARIANTS: int = 9
## Najmenší rozostup ozdôb pri rovnomernom rozložení, v dvojnásobných súradniciach: susedné
## úseky sú od seba 2, takže 4 = medzi dvoma ozdobami je vždy aspoň jeden obyčajný úsek.
const MIN_DECORATION_GAP: int = 4

## Kus steny podľa výšky. Obrázok kreslí stenu so zvislou stranou a vrchom presne ako polygón:
## `size` = rozmer obrázka, `anchor` = bod na stred hrany na podlahe (pre orientáciu „\“),
## `center` = kde leží stred hrúbky steny v obrázku (v hrúbkach od hrany smerom ku kamere,
## +x / +y): zadná stena je za hranou (−½), priečka na hrane (0), lem pred hranou (+½).
## Výška obrázka = výška steny + 18 px (vrch steny a spodný roh hrany).
## Nízka priečka má výšku lemu, preto použije obrázok lemu, len ho hra posunie na stred hrany.
const WALL_PIECES: Dictionary[float, Dictionary] = {
	BACK_WALL_HEIGHT: {
		"slash": "wall_back_slash", "backslash": "wall_back_backslash", "size": Vector2i(36, 82),
		"anchor_slash": Vector2i(20, 74), "anchor_backslash": Vector2i(16, 74), "center": -0.5,
	},
	PARTITION_HEIGHT: {
		"slash": "wall_partition_slash", "backslash": "wall_partition_backslash", "size": Vector2i(36, 42),
		"anchor_slash": Vector2i(18, 33), "anchor_backslash": Vector2i(18, 33), "center": 0.0,
	},
	# Lem má jeden obrázok („\“), „/“ je zrkadlený (prázdne meno = zrkadliť „\“).
	FRONT_WALL_HEIGHT: {
		"slash": "", "backslash": "wall_trim", "size": Vector2i(36, 26),
		"anchor_slash": Vector2i(16, 16), "anchor_backslash": Vector2i(20, 16), "center": 0.5,
	},
}
## Stĺpik podľa najvyššej steny, ktorá v rohu končí: kus, rozmer, kotva (stred kosoštvorca na spodku).
const POST_PIECES: Dictionary[float, Dictionary] = {
	BACK_WALL_HEIGHT: {"name": "post_high", "size": Vector2i(16, 74), "anchor": Vector2i(8, 70)},
	PARTITION_HEIGHT: {"name": "post_partition", "size": Vector2i(16, 34), "anchor": Vector2i(8, 30)},
	FRONT_WALL_HEIGHT: {"name": "post_low", "size": Vector2i(16, 18), "anchor": Vector2i(8, 14)},
}

## Sada obrázkov stien (LevelData.wall_art_set, napr. "lvl1"). Prázdne = len polygóny.
var art_set: String = ""
## Najviac ozdôb v miestnosti (LevelData.wall_decorations_max). Záporné = predvolený počet.
var decorations_max: int = -1
## Načítané obrázky sady (meno kusu -> textúra, null = obrázok nie je).
var _art_cache: Dictionary[String, Texture2D] = {}
## Ozdobné zadné steny: hrana (stred v dvojnásobných súradniciach) -> obrázok s kresbou.
var _decorations: Dictionary[Vector2i, Texture2D] = {}

## Údaje o vrcholoch (rohy políčok), kde končia steny – podľa nich sa postavia stĺpiky.
## Kľúč = vrchol v dvojnásobných súradniciach mriežky (aby bol celočíselný).
var _vertex_heights: Dictionary[Vector2i, float] = {}
var _vertex_axes: Dictionary[Vector2i, int] = {}
var _vertex_wall_counts: Dictionary[Vector2i, int] = {}
## Vrcholy na koncoch hrán s dverami / mrežou -> najväčšie Y Sort, ktoré tam stĺpik smie mať
## (tesne pred objektom na hrane, aby sa stĺpik kreslil POD ním).
var _jamb_sort_y: Dictionary[Vector2i, float] = {}


## Postaví všetky steny a stĺpiky. Volá level po načítaní mriežky (GridManager.setup)
## a po umiestnení objektov na hranách.
func build() -> void:
	_decorations.clear()
	if decorations_max < 0:
		_choose_decorations()
	else:
		_spread_decorations(decorations_max)
	_build_perimeter()
	_build_partitions()
	_collect_edge_object_ends()
	_build_posts()


## Obvod: stena na každej hrane medzi políčkom miestnosti a prázdnom. Level designér ju
## nekreslí – dopočíta sa z podlahy. Hrúbka ide von z miestnosti, aby nezakrývala podlahu.
func _build_perimeter() -> void:
	var open_cells: Array[Vector2i] = GridManager.get_open_cells()
	var bounds: Rect2i = _open_bounds(open_cells)
	for cell: Vector2i in open_cells:
		for direction: Vector2i in DIRECTIONS:
			if GridManager.is_open(cell + direction):
				continue
			var height: float = _perimeter_height(cell, direction, bounds)
			_add_wall(cell, direction, height, 0.0, WALL_THICKNESS, _get_wall_bottom(cell, direction))


## Obdĺžnik, v ktorom sú všetky otvorené políčka levelu (prázdno mimo neho je „vonku“).
func _open_bounds(open_cells: Array[Vector2i]) -> Rect2i:
	var low: Vector2i = open_cells[0]
	var high: Vector2i = open_cells[0]
	for cell: Vector2i in open_cells:
		low = low.min(cell)
		high = high.max(cell)
	return Rect2i(low, high - low + Vector2i.ONE)


## Výška obvodovej steny na hrane políčka `cell` v smere `direction` (za hranou je prázdno).
## Pravidlo: vysoká stena len na vonkajšom zadnom okraji levelu (prázdno mimo obdĺžnika
## `bounds`, v ktorom sú všetky otvorené políčka); pri prázdne vo vnútri obdĺžnika
## výška priečky, ak prázdno z pohľadu kamery leží ZA podlahou (pred ním je podlaha
## v smere +x aj +y), inak lem – stena by zakrývala podlahu, ktorá je za ňou.
## V A3: zadné „U“ okolo prázdna za chodbou má 24 px, predné „U“ pred chodbou 8 px.
func _perimeter_height(cell: Vector2i, direction: Vector2i, bounds: Rect2i) -> float:
	var empty: Vector2i = cell + direction
	if not bounds.has_point(empty):
		return BACK_WALL_HEIGHT if direction in BACK_DIRECTIONS else FRONT_WALL_HEIGHT
	if _has_open_ahead(empty, Vector2i(1, 0), bounds) and _has_open_ahead(empty, Vector2i(0, 1), bounds):
		return PARTITION_HEIGHT
	return FRONT_WALL_HEIGHT


## Je v rade od `start` smerom `step` (bez samotného `start`) otvorené políčko levelu?
func _has_open_ahead(start: Vector2i, step: Vector2i, bounds: Rect2i) -> bool:
	var current: Vector2i = start + step
	while bounds.has_point(current):
		if GridManager.is_open(current):
			return true
		current += step
	return false


## Priečky: nakreslené steny, ktoré majú na oboch stranách políčko miestnosti.
## (Stena na obvode je už nakreslená v _build_perimeter.) Priečka stojí presne na hrane –
## hrúbka ide napoly do oboch políčok. Nízka priečka má výšku lemu.
func _build_partitions() -> void:
	var walls: Dictionary[Vector2i, Vector2i] = GridManager.get_walls()
	for key: Vector2i in walls:
		var a: Vector2i = walls[key]
		var b: Vector2i = key - a
		if not GridManager.is_open(a) or not GridManager.is_open(b):
			continue
		var height: float = LOW_PARTITION_HEIGHT if GridManager.is_low_wall(a, b) else PARTITION_HEIGHT
		_add_wall(a, b - a, height, -WALL_THICKNESS / 2.0, WALL_THICKNESS / 2.0,
			_get_wall_bottom(a, b - a))


## Odkiaľ (výška v px) sa kreslí stena na hrane políčka `cell` v smere `direction`.
## Bežne od podlahy (0). Ak na hrane stoja dvere, stena začína až nad ich otvorom
## (nadpražie) – dvere sa kreslia samy.
func _get_wall_bottom(cell: Vector2i, direction: Vector2i) -> float:
	var edge_object: EdgeObject = GridManager.get_edge_object(cell, cell + direction)
	if edge_object == null:
		return 0.0
	return edge_object.get_opening_height()


## Jeden úsek steny na hrane políčka `cell` v smere `direction`. Stena je hranol: jej
## pôdorys je pás pozdĺž hrany, posunutý v smere `direction` od `near` po `far` (v políčkach).
## Predná strana siaha od výšky `bottom` po `height`; ak je `bottom` aspoň `height`
## (otvor dverí je vyšší než stena), úsek sa nekreslí.
func _add_wall(cell: Vector2i, direction: Vector2i, height: float, near: float, far: float,
		bottom: float = 0.0) -> void:
	if bottom >= height:
		return
	var along: Vector2 = Vector2(direction.y, direction.x) * 0.5 # od stredu hrany k jej koncu
	var edge_center: Vector2 = Vector2(cell) + Vector2(direction) * 0.5
	var segment := Node2D.new()
	segment.name = "Wall"
	segment.position = _grid_to_local(edge_center) # bod pre Y Sort = stred hrany
	add_child(segment)

	# Pôdorys: dve čiary pozdĺž hrany – bližšia (near) a vzdialenejšia (far) od políčka.
	var near_line: Array[Vector2] = _shifted_edge(edge_center, along, direction, near)
	var far_line: Array[Vector2] = _shifted_edge(edge_center, along, direction, far)
	# Kamera pozerá „zdola“ (od +x, +y): vidno tú zvislú stranu, ktorá je bližšie ku kamere.
	var front_line: Array[Vector2] = far_line if direction.x + direction.y > 0 else near_line
	var axis: int = AXIS_SLASH if direction.x != 0 else AXIS_BACKSLASH
	var face_color: Color = FACE_SLASH_COLOR if axis == AXIS_SLASH else FACE_BACKSLASH_COLOR
	var up := Vector2(0.0, -height)
	var base := Vector2(0.0, -bottom)

	var doubled_center: Vector2i = cell * 2 + direction
	if not _add_wall_sprite(segment, doubled_center, direction, height, (near + far) / 2.0, bottom):
		_add_polygon(segment, [front_line[0] + base, front_line[1] + base, front_line[1] + up,
			front_line[0] + up], face_color)
		_add_polygon(segment, [near_line[0] + up, near_line[1] + up, far_line[1] + up, far_line[0] + up],
			TOP_COLOR)

	# Zapamätáme si oba konce hrany (rohy políčka) pre stĺpiky.
	var doubled_along: Vector2i = Vector2i(direction.y, direction.x)
	_register_vertex(doubled_center + doubled_along, axis, height)
	_register_vertex(doubled_center - doubled_along, axis, height)


## Konce hrany posunuté o `offset` políčka v smere `direction`, prevedené do súradníc uzla
## úseku steny (relatívne k stredu hrany).
func _shifted_edge(edge_center: Vector2, along: Vector2, direction: Vector2i, offset: float) -> Array[Vector2]:
	var shift: Vector2 = Vector2(direction) * offset
	var origin: Vector2 = _grid_to_local(edge_center)
	return [
		_grid_to_local(edge_center + along + shift) - origin,
		_grid_to_local(edge_center - along + shift) - origin,
	]


func _register_vertex(vertex: Vector2i, axis: int, height: float) -> void:
	_vertex_heights[vertex] = maxf(_vertex_heights.get(vertex, 0.0), height)
	_vertex_axes[vertex] = _vertex_axes.get(vertex, 0) | axis
	_vertex_wall_counts[vertex] = _vertex_wall_counts.get(vertex, 0) + 1


## Stĺpik na konci hrany s dverami alebo mrežou je ich zárubňa: stojí vedľa nich, ale nesmie
## prekryť ich rám. Preto si pre oba konce takej hrany zapamätáme Y Sort tesne pred objektom.
func _collect_edge_object_ends() -> void:
	for edge_object: EdgeObject in GridManager.get_edge_objects():
		var direction: Vector2i = edge_object.get_direction()
		var doubled_center: Vector2i = edge_object.cell * 2 + direction
		var doubled_along: Vector2i = Vector2i(direction.y, direction.x)
		var sort_y: float = to_local(edge_object.global_position).y - JAMB_SORT_GAP
		for vertex: Vector2i in [doubled_center + doubled_along, doubled_center - doubled_along]:
			_jamb_sort_y[vertex] = minf(_jamb_sort_y.get(vertex, INF), sort_y)


## Stĺpik stojí tam, kde stena končí (koniec priečky pri priechode) alebo mení smer (roh).
## Kde dve steny pokračujú rovno za sebou, stĺpik netreba.
func _build_posts() -> void:
	for vertex: Vector2i in _vertex_heights:
		var is_straight: bool = _vertex_wall_counts[vertex] == 2 \
			and _vertex_axes[vertex] != (AXIS_SLASH | AXIS_BACKSLASH)
		if not is_straight:
			_add_post(vertex, _vertex_heights[vertex])


## Stĺpik = malý hranol so štvorcovým pôdorysom (na obrazovke kosoštvorec) okolo rohu.
## Je široký ako dve hrúbky steny, takže prekryje konce všetkých stien v rohu.
## `wall_height` = najvyššia stena, ktorá v rohu končí; stĺpik je o POST_EXTRA_HEIGHT vyšší.
func _add_post(doubled_vertex: Vector2i, wall_height: float) -> void:
	var height: float = wall_height + POST_EXTRA_HEIGHT
	var center: Vector2 = Vector2(doubled_vertex) * 0.5
	var size: float = WALL_THICKNESS
	var post := Node2D.new()
	post.name = "Post"
	# Y Sort: steny v rohu majú stred o štvrť dlaždice nad alebo pod rohom. Stĺpik zaradíme
	# tesne za ne, aby prekryl ich spoj (objekty na políčku pod rohom sú ešte nižšie).
	var sort_offset := Vector2(0.0, GridManager.get_tile_size().y * 0.25 + 0.5)
	post.position = _grid_to_local(center) + sort_offset
	# Zárubňa dverí / mreže: kreslí sa pod nimi, aby bol ich rám celý viditeľný.
	if _jamb_sort_y.has(doubled_vertex):
		post.position.y = minf(post.position.y, _jamb_sort_y[doubled_vertex])
	add_child(post)

	var origin: Vector2 = post.position
	if _add_post_sprite(post, _grid_to_local(center) - origin, wall_height):
		return
	var corner := func(dx: float, dy: float) -> Vector2:
		return _grid_to_local(center + Vector2(dx, dy) * size) - origin
	var up := Vector2(0.0, -height)
	# Viditeľné sú dve strany ku kamere (+x a +y) a vrch.
	_add_polygon(post, [corner.call(1, -1), corner.call(1, 1), corner.call(1, 1) + up,
		corner.call(1, -1) + up], FACE_SLASH_COLOR)
	_add_polygon(post, [corner.call(-1, 1), corner.call(1, 1), corner.call(1, 1) + up,
		corner.call(-1, 1) + up], FACE_BACKSLASH_COLOR)
	_add_polygon(post, [corner.call(-1, -1) + up, corner.call(1, -1) + up, corner.call(1, 1) + up,
		corner.call(-1, 1) + up], TOP_COLOR)


## Úsek steny z obrázka sady. Vráti false, ak obrázok nie je (vtedy sa nakreslí polygón).
## `doubled_center` = stred hrany v dvojnásobných súradniciach, `thickness_center` = kde je
## stred hrúbky steny (v políčkach v smere `direction` od hrany), `bottom` > 0 = nadpražie.
func _add_wall_sprite(segment: Node2D, doubled_center: Vector2i, direction: Vector2i, height: float,
		thickness_center: float, bottom: float) -> bool:
	if not WALL_PIECES.has(height):
		return false
	var piece: Dictionary = WALL_PIECES[height]
	var is_slash: bool = direction.x != 0
	var flip: bool = is_slash and piece["slash"] == ""
	var texture: Texture2D = _get_art(piece["backslash"] if not is_slash or flip else piece["slash"])
	if bottom == 0.0 and _decorations.has(doubled_center):
		texture = _decorations[doubled_center]
	if texture == null or Vector2i(texture.get_size()) != piece["size"]:
		return false

	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.centered = false
	sprite.flip_h = flip
	var anchor: Vector2i = piece["anchor_slash"] if is_slash else piece["anchor_backslash"]
	sprite.offset = -Vector2(anchor)
	# Obrázok má hrúbku steny na mieste `center`; stena môže byť inde (lem vzadu pri prázdne
	# v strede levelu, nízka priečka na strede hrany) – obrázok posunieme o rozdiel.
	var normal := Vector2(absi(direction.x), absi(direction.y)) # +x pre „/“, +y pre „\“
	var actual: float = thickness_center * float(direction.x + direction.y) / WALL_THICKNESS
	var shift: Vector2 = normal * (actual - float(piece["center"])) * WALL_THICKNESS
	sprite.position = _grid_to_local(shift) - _grid_to_local(Vector2.ZERO)
	if bottom > 0.0:
		# Nadpražie: len časť obrázka nad otvorom dverí. Rez je vodorovný v najnižšom bode
		# hornej hrany otvoru; šikmý kúsok pod ním prekryje rám dverí (kreslí sa po stene).
		var edge_drop: float = GridManager.get_tile_size().y * 0.25 # koniec hrany pod jej stredom
		var cut: int = int(anchor.y - bottom + edge_drop)
		sprite.region_enabled = true
		sprite.region_rect = Rect2(0, 0, texture.get_width(), cut)
	segment.add_child(sprite)
	return true


## Stĺpik z obrázka sady (podľa najvyššej steny v rohu). `vertex_offset` = roh políčok
## v súradniciach uzla stĺpika. Vráti false, ak obrázok nie je.
func _add_post_sprite(post: Node2D, vertex_offset: Vector2, wall_height: float) -> bool:
	if not POST_PIECES.has(wall_height):
		return false
	var piece: Dictionary = POST_PIECES[wall_height]
	var texture: Texture2D = _get_art(piece["name"])
	if texture == null or Vector2i(texture.get_size()) != piece["size"]:
		return false
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.centered = false
	sprite.offset = -Vector2(piece["anchor"])
	sprite.position = vertex_offset
	post.add_child(sprite)
	return true


## Obrázok kusu steny zo sady `art_set` (null = sada je prázdna alebo obrázok chýba).
func _get_art(piece_name: String) -> Texture2D:
	if art_set.is_empty():
		return null
	if not _art_cache.has(piece_name):
		var path: String = ART_PATH % [art_set, piece_name, art_set]
		_art_cache[piece_name] = load(path) as Texture2D if ResourceLoader.exists(path) else null
	return _art_cache[piece_name]


## Predvolené ozdobné zadné steny (level počet nenastavil): varianty sady sa nájdu podľa
## mena (<kus>_<sada>_extraN.png).
## V miestnosti je ich najviac MAX_DECORATIONS_PER_ROOM, každý variant najviac raz, len na
## vysokej zadnej stene, nie vedľa seba, nie pri dverách / mreži ani na nadpraží.
## Výber je pevný (rovnaká miestnosť = rovnaké úseky): variant dostane úsek v strede
## voľných úsekov svojej orientácie.
func _choose_decorations() -> void:
	var variants: Array[Dictionary] = _find_decoration_variants()
	if variants.is_empty():
		return
	var blocked: Dictionary[Vector2i, bool] = _edge_object_corners() # tu ozdoba nesmie byť
	var candidates: Array[Vector2i] = _back_wall_edges()
	for variant: Dictionary in variants:
		if _decorations.size() >= MAX_DECORATIONS_PER_ROOM:
			return
		var free: Array[Vector2i] = []
		for edge: Vector2i in candidates:
			var ends: Array[Vector2i] = _edge_ends(edge)
			if _edge_axis(edge) == variant["axis"] and not blocked.has(ends[0]) and not blocked.has(ends[1]):
				free.append(edge)
		if free.is_empty():
			continue
		var chosen: Vector2i = free[free.size() / 2]
		_decorations[chosen] = variant["texture"]
		for vertex: Vector2i in _edge_ends(chosen):
			blocked[vertex] = true # susedný úsek už ozdobu nedostane


## Ozdoby v počte, ktorý si určil level: rozložia sa rovnomerne po oboch zadných stenách
## a varianty sa striedajú (môžu sa opakovať). Vynechá úseky zakryté
## objektom alebo priečkou a krajné úseky pri rohových stĺpikoch.
## Výber je pevný – závisí len od mapy, počtu a obrázkov v sade.
func _spread_decorations(limit: int) -> void:
	var textures: Dictionary[int, Array] = {AXIS_SLASH: [], AXIS_BACKSLASH: []}
	for variant: Dictionary in _find_decoration_variants():
		textures[variant["axis"]].append(variant["texture"])

	var corners: Dictionary[Vector2i, bool] = _edge_object_corners()
	var object_cells: Dictionary[Vector2i, bool] = _static_object_cells()
	var back_edges: Array[Vector2i] = _back_wall_edges()
	var free: Array[Vector2i] = []
	for edge: Vector2i in back_edges:
		var ends: Array[Vector2i] = _edge_ends(edge)
		# Krajný úsek steny (chýba mu sused) čiastočne zakrýva vysoký rohový stĺpik.
		var step: Vector2i = ends[0] - ends[1]
		if not back_edges.has(edge + step) or not back_edges.has(edge - step):
			continue
		if textures[_edge_axis(edge)].is_empty() or corners.has(ends[0]) or corners.has(ends[1]):
			continue
		if not _is_edge_covered(edge, object_cells):
			free.append(edge)
	free.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return _screen_x(a) < _screen_x(b))

	# Varianty idú na každej stene dokola, takže dve ozdoby po sebe sú rôzne, ak ich sada má.
	var used: Dictionary[int, int] = {AXIS_SLASH: 0, AXIS_BACKSLASH: 0}
	for edge: Vector2i in _pick_spaced_edges(free, limit):
		var axis: int = _edge_axis(edge)
		_decorations[edge] = textures[axis][used[axis] % textures[axis].size()]
		used[axis] += 1


## Vyberie z úsekov (zoradených zľava doprava) najviac `limit` tak, aby bol najmenší rozostup
## čo najväčší: skúša rozostupy od najväčšieho a berie prvý, pri ktorom sa zmestia všetky.
## Ak sa nezmestia ani pri najmenšom povolenom, vráti ich toľko, koľko sa zmestilo.
func _pick_spaced_edges(free: Array[Vector2i], limit: int) -> Array[Vector2i]:
	var picked: Array[Vector2i] = []
	if free.is_empty() or limit <= 0:
		return picked
	var widest: int = maxi(_screen_x(free.back()) - _screen_x(free.front()), MIN_DECORATION_GAP)
	for gap: int in range(widest, MIN_DECORATION_GAP - 1, -1):
		picked.clear()
		for edge: Vector2i in free:
			if picked.is_empty() or _screen_x(edge) - _screen_x(picked.back()) >= gap:
				picked.append(edge)
			if picked.size() == limit:
				return picked
	return picked


## Vodorovná poloha hrany na obrazovke (v poloviciach políčka). Zadné steny sú rovné, takže
## zľava doprava ide najprv celá stena „/“ a potom celá „\“.
func _screen_x(doubled_center: Vector2i) -> int:
	return doubled_center.x - doubled_center.y


## Rohy, v ktorých končia dvere a mreže – úsek steny pri nich ozdobu nedostane.
func _edge_object_corners() -> Dictionary[Vector2i, bool]:
	var corners: Dictionary[Vector2i, bool] = {}
	for edge_object: EdgeObject in GridManager.get_edge_objects():
		for vertex: Vector2i in _edge_ends(edge_object.cell * 2 + edge_object.get_direction()):
			corners[vertex] = true
	return corners


## Políčka, na ktorých na začiatku stojí nejaký objekt (okrem Kuba, ten hneď odíde).
## Berieme ich z pozícií, lebo steny sa stavajú skôr, než sa objekty zapíšu do mriežky.
func _static_object_cells() -> Dictionary[Vector2i, bool]:
	var cells: Dictionary[Vector2i, bool] = {}
	for node: Node in get_tree().get_nodes_in_group(GridObject.GROUP):
		if not node is Player:
			cells[GridManager.world_to_cell((node as GridObject).global_position)] = true
	return cells


## Zakrýva úsek zadnej steny niečo hneď pred ním? Buď objekt na políčku pri stene, alebo
## priečka na tej strane políčka, ktorá je bližšie ku kamere (nízka priečka nezakrýva).
func _is_edge_covered(edge: Vector2i, object_cells: Dictionary[Vector2i, bool]) -> bool:
	var is_slash: bool = _edge_axis(edge) == AXIS_SLASH
	var to_wall: Vector2i = Vector2i(-1, 0) if is_slash else Vector2i(0, -1)
	var cell: Vector2i = (edge - to_wall) / 2
	if object_cells.has(cell):
		return true
	var side_cell: Vector2i = cell + (Vector2i(0, 1) if is_slash else Vector2i(1, 0))
	return GridManager.has_wall_between(cell, side_cell) and not GridManager.is_low_wall(cell, side_cell)


## Ozdobné varianty zadnej steny v sade, striedavo „\“ a „/“ (extra1 oboch, potom extra2...),
## aby pri limite dostali ozdobu obe zadné steny.
func _find_decoration_variants() -> Array[Dictionary]:
	var variants: Array[Dictionary] = []
	if art_set.is_empty():
		return variants
	var pieces: Dictionary = WALL_PIECES[BACK_WALL_HEIGHT]
	for number: int in range(1, MAX_DECORATION_VARIANTS + 1):
		for axis: int in [AXIS_BACKSLASH, AXIS_SLASH]:
			var piece_name: String = pieces["slash"] if axis == AXIS_SLASH else pieces["backslash"]
			var path: String = DECORATION_PATH % [art_set, piece_name, art_set, number]
			if ResourceLoader.exists(path):
				variants.append({"axis": axis, "texture": load(path)})
	return variants


## Hrany vysokej zadnej steny bez dverí (stred v dvojnásobných súradniciach), zoradené.
func _back_wall_edges() -> Array[Vector2i]:
	var open_cells: Array[Vector2i] = GridManager.get_open_cells()
	var bounds: Rect2i = _open_bounds(open_cells)
	var edges: Array[Vector2i] = []
	for cell: Vector2i in open_cells:
		for direction: Vector2i in BACK_DIRECTIONS:
			if GridManager.is_open(cell + direction) or GridManager.get_edge_object(cell, cell + direction) != null:
				continue
			if _perimeter_height(cell, direction, bounds) == BACK_WALL_HEIGHT:
				edges.append(cell * 2 + direction)
	edges.sort_custom(_is_edge_before)
	return edges


## Poradie hrán pre výber ozdôb: zhora nadol, v rade zľava doprava (pevné, nezávisí od slovníkov).
static func _is_edge_before(a: Vector2i, b: Vector2i) -> bool:
	if a.x + a.y != b.x + b.y:
		return a.x + a.y < b.x + b.y
	return a.x < b.x


## Oba konce hrany (rohy políčok) v dvojnásobných súradniciach.
func _edge_ends(doubled_center: Vector2i) -> Array[Vector2i]:
	# Stred hrany má jednu súradnicu nepárnu – v tom smere hrana stojí, pozdĺž druhého leží.
	var along: Vector2i = Vector2i(0, 1) if absi(doubled_center.x) % 2 == 1 else Vector2i(1, 0)
	return [doubled_center + along, doubled_center - along]


## Orientácia hrany: hrana na ľavej / pravej strane políčka (nepárne x) je „/“.
func _edge_axis(doubled_center: Vector2i) -> int:
	return AXIS_SLASH if absi(doubled_center.x) % 2 == 1 else AXIS_BACKSLASH


func _add_polygon(parent: Node2D, points: Array[Vector2], color: Color) -> void:
	var polygon := Polygon2D.new()
	polygon.polygon = PackedVector2Array(points)
	polygon.color = color
	parent.add_child(polygon)


## Súradnice mriežky (aj s polovicami) -> pozícia v tomto uzle. Izometria „diamond down“:
## krok +x na mriežke = (+polovica šírky, +polovica výšky) dlaždice na obrazovke,
## krok +y = (−polovica šírky, +polovica výšky).
func _grid_to_local(grid: Vector2) -> Vector2:
	var half: Vector2 = Vector2(GridManager.get_tile_size()) * 0.5
	var origin: Vector2 = to_local(GridManager.cell_to_world(Vector2i.ZERO))
	return origin + Vector2((grid.x - grid.y) * half.x, (grid.x + grid.y) * half.y)
