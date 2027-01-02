# Card.gd — карта игры.
# v186: ПРОИЗВОДИТЕЛЬНОСТЬ БЕЗ ПОТЕРИ ФУНКЦИОНАЛА.
# • Отложенная расшифровка обложек (defer_cover_decode): кабинет не декодирует
#   PNG в кадре создания плитки — обложку подставит flush_pending_covers из
#   фонового прогрева CardDatabase. Приоритет цепочки обложек сохранён:
#   запоминается ПЕРВЙ путь прохода, запасные не перехватывают его.
# • mtime файла — через CardDatabase.cached_cover_mtime (TTL 3 с, как v180):
#   минус лишний stat на каждый запрос текстуры.
# • Шейдер звёзд компилируется ОДИН раз на процесс (общий ShaderMaterial).
# • Карты противника не подключаются к сигналам опыта/баланса.
# v185: полировка панелей (BadgeGloss), единые формы значков, тонкая полоса
# опыта 96x3, кэш StyleBox/схемы, сравнение-перед-присвоением, _input только
# на время ПКМ-превью.
# v43: TAB-отступы по всему проекту.
class_name Card
extends Control

const DIRTY_SURFACE_TEXTURE: Texture2D = preload("res://assets/CardIcons/dirty_surface.png")
const WATER_SHIELD_TEXTURE: Texture2D = preload("res://assets/CardIcons/water_shield_surface.png")
const STAR_TEXTURE: Texture2D = preload("res://assets/CardIcons/star.svg")
const UiStyleScript := preload("res://Scripts/UiStyle.gd")
const DragVisualScript := preload("res://Scripts/DragVisual.gd")   # v188: скрипт-обёртка перетаскивания — preload вместо load на каждый драг

static var _texture_cache: Dictionary = {}
static var _shared_empty_stylebox: StyleBoxEmpty = StyleBoxEmpty.new()
static var _metal_box_cache: Dictionary = {}
static var _effect_layout_version: int = 0
static var _card_flag_texture_cache: Dictionary = {}
static var _unavailable_texture_path_cache: Dictionary = {}
static var _texture_path_cache: Dictionary = {}
# v188: варианты звука карты (по базовому пути) и длина звука (по пути) — статические
# кэши: на каждый play_card_sfx/запрос длины заново шли ResourceLoader.exists ×10 и load.
static var _sfx_variants_cache: Dictionary = {}
static var _sfx_length_cache: Dictionary = {}
# v186: общий материал звёзд и очередь отложенных обложек.
static var _star_shader_material: ShaderMaterial = null
static var _pending_cover_cards: Dictionary = {}

const CARD_SIZE := Vector2(200, 280)
const STAT_NUMBER_OUTLINE_SIZE := 4
const XP_BAR_POS := Vector2(52, 270)
const XP_BAR_SIZE := Vector2(96, 3)

const CARD_FLAG_EMOJI_TO_CODE := {
	"🇺🇸": "us", "🇬🇧": "uk", "🇫🇷": "fr", "🇩🇪": "de",
	"🇯🇵": "jp", "🇷🇺": "ru", "🇺🇦": "ua", "🇨🇦": "ca",
	"🇧🇷": "br", "🇮🇹": "it", "🇪🇸": "es", "🇨🇳": "cn",
	"🇰🇷": "kr", "🇦🇺": "au", "🇷🇴": "ro", "🇭🇺": "hu", "🏳️": "white", "🏴": "black",
	"usa": "us", "ssha": "us", "united states": "us",
	"united kingdom": "uk", "great britain": "uk", "velikobritaniya": "uk",
	"france": "fr", "франция": "fr", "germany": "de", "германия": "de",
	"japan": "jp", "япония": "jp", "russia": "ru", "rossiya": "ru",
	"ukraine": "ua", "ukraina": "ua", "canada": "ca", "kanada": "ca",
	"brazil": "br", "braziliya": "br", "italy": "it", "italiya": "it",
	"spain": "es", "ispaniya": "es", "china": "cn", "kitay": "cn",
	"south korea": "kr", "yuzhnaya_koreya": "kr", "australia": "au", "avstraliya": "au",
	"romania": "ro", "rumyniya": "ro", "hungary": "hu", "венгрия": "hu"
}
const CARD_FLAG_TEXTURE_PATHS := {
	"us": "res://assets/Flags/us.svg",
	"uk": "res://assets/Flags/uk.svg",
	"fr": "res://assets/Flags/fr.svg",
	"de": "res://assets/Flags/de.svg",
	"jp": "res://assets/Flags/jp.svg",
	"ru": "res://assets/Flags/ru.svg",
	"ua": "res://assets/Flags/ua.svg",
	"ca": "res://assets/Flags/ca.svg",
	"br": "res://assets/Flags/br.svg",
	"it": "res://assets/Flags/it.svg",
	"es": "res://assets/Flags/es.svg",
	"cn": "res://assets/Flags/cn.svg",
	"kr": "res://assets/Flags/kr.svg",
	"au": "res://assets/Flags/au.svg",
	"ro": "res://assets/Flags/ro.svg",
	"hu": "res://assets/Flags/hu.svg",
	"white": "res://assets/Flags/white.svg",
	"black": "res://assets/Flags/black.svg"
}
const METALLIC_STAR_SHADER_CODE := """
shader_type canvas_item;
void fragment() {
	vec4 source = texture(TEXTURE, UV);
	float luminance = dot(source.rgb, vec3(0.299, 0.587, 0.114));
	float fill_mask = smoothstep(0.12, 0.42, luminance);
	float y = UV.y;
	vec3 metal_top = vec3(1.00, 0.96, 0.78);
	vec3 metal_mid = vec3(0.86, 0.62, 0.20);
	vec3 metal_bottom = vec3(0.35, 0.20, 0.06);
	vec3 metal = mix(metal_top, metal_mid, smoothstep(0.0, 0.58, y));
	metal = mix(metal, metal_bottom, smoothstep(0.52, 1.0, y));
	float shine = exp(-pow((y - 0.16) / 0.075, 2.0));
	metal = mix(metal, vec3(1.0, 0.99, 0.90), shine * 0.46);
	vec3 ink = vec3(0.025, 0.022, 0.016);
	COLOR = vec4(mix(ink, metal, fill_mask), source.a);
}
"""
const RUN_CLASS_AURA_COLORS := {
	"tank": Color(0.45, 0.78, 1.0),
	"damager": Color(1.0, 0.40, 0.34),
	"support": Color(0.42, 0.95, 0.50),
	"robber": Color(1.0, 0.45, 0.78),
	"summoner": Color(0.78, 0.52, 1.0)
}
const STATUS_MAX_VISIBLE := 4
const STATUS_BUFF_COLOR := Color(0.36, 0.9, 0.46)
const STATUS_DEBUFF_COLOR := Color(1.0, 0.42, 0.36)

# ---------------------------------------------------------------------------
# КЭШИРОВАННЫЕ СЕТТЕРЫ: присваиваем только при реальном изменении.
# ---------------------------------------------------------------------------
static func _set_font_size(c: Control, v: int) -> void:
	if c != null and c.get_theme_font_size("font_size") != v:
		c.add_theme_font_size_override("font_size", v)

static func _set_color(c: Control, n: String, v: Color) -> void:
	if c != null and c.get_theme_color(n) != v:
		c.add_theme_color_override(n, v)

static func _set_const(c: Control, n: String, v: int) -> void:
	if c != null and c.get_theme_constant(n) != v:
		c.add_theme_constant_override(n, v)

static func _set_box(c: Control, n: String, v: StyleBox) -> void:
	if c != null and c.get_theme_stylebox(n) != v:
		c.add_theme_stylebox_override(n, v)

static func _set_vis(c: CanvasItem, v: bool) -> void:
	if c != null and c.visible != v:
		c.visible = v

static func _set_text(l: Label, t: String) -> void:
	if l != null and l.text != t:
		l.text = t

static func _dict_sig(d: Dictionary) -> String:
	var parts: Array[String] = []
	for k in d:
		parts.append(str(k) + "=" + str(d[k]))
	return "|".join(PackedStringArray(parts))

# Один металлический бокс на комбинацию параметров. ОБЩИЙ — не мутировать.
static func _metal_box(fill: Color, border: Color, bw: int, radius: int, depth: int, enabled: bool, mode: int, boost: float = 1.0) -> StyleBox:
	var key := "%s|%s|%d|%d|%d|%d|%d|%.2f" % [fill.to_html(), border.to_html(), bw, radius, depth, 1 if enabled else 0, mode, boost]
	var cached: StyleBox = _metal_box_cache.get(key)
	if cached != null:
		return cached
	var sb: StyleBox = Global.make_metallic_stylebox(fill, border, bw, radius, depth, enabled, mode, boost)
	_metal_box_cache[key] = sb
	return sb

static func _cached_texture(path: String) -> Texture2D:
	var clean := path.strip_edges()
	if clean.is_empty():
		return null
	if _texture_cache.has(clean):
		return _texture_cache[clean]
	var loaded := load(clean) as Texture2D
	if loaded != null:
		_texture_cache[clean] = loaded
		_trim_texture_cache(_texture_cache)   # v188
	return loaded

# v188: обрезка статических кэшей текстур до 400 записей: Dictionary хранит порядок
# вставки, первыми уходят самые старые. Вызывается после каждого присваивания в кэш.
static func _trim_texture_cache(cache: Dictionary) -> void:
	while cache.size() > 400:
		cache.erase(cache.keys()[0])

# v186: шейдер звёзд компилируется ОДИН раз на весь процесс.
static func _shared_star_material() -> ShaderMaterial:
	if _star_shader_material == null:
		var star_shader := Shader.new()
		star_shader.code = METALLIC_STAR_SHADER_CODE
		_star_shader_material = ShaderMaterial.new()
		_star_shader_material.shader = star_shader
	return _star_shader_material

# ---------------------------------------------------------------------------
# ОВЕРЛЕИ
# ---------------------------------------------------------------------------
class DirtyDefenseBadgeOverlay extends Control:
	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		clip_contents = false
		var liquid := TextureRect.new()
		liquid.name = "DirtySurfaceTexture"
		liquid.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		liquid.stretch_mode = TextureRect.STRETCH_SCALE
		liquid.texture = DIRTY_SURFACE_TEXTURE
		liquid.mouse_filter = Control.MOUSE_FILTER_IGNORE
		liquid.modulate = Color.WHITE
		add_child(liquid)
		apply_layout()

	func apply_layout() -> void:
		var liquid := get_node_or_null("DirtySurfaceTexture") as TextureRect
		if not is_instance_valid(liquid):
			return
		var layout := Global.get_card_effect_layout("dirty")
		var target_size := Vector2(size.x * float(layout.get("width", 132.0)) / 100.0, size.y * float(layout.get("height", 120.0)) / 100.0)
		liquid.size = target_size
		liquid.position = (size - target_size) * 0.5 + Vector2(float(layout.get("offset_x", 0.0)), float(layout.get("offset_y", 0.0)))

class WaterShieldBadgeOverlay extends Control:
	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		clip_contents = false
		var liquid := TextureRect.new()
		liquid.name = "ClearWaterSurface"
		liquid.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		liquid.stretch_mode = TextureRect.STRETCH_SCALE
		liquid.texture = WATER_SHIELD_TEXTURE
		liquid.mouse_filter = Control.MOUSE_FILTER_IGNORE
		liquid.modulate = Color.WHITE
		add_child(liquid)
		apply_layout()

	func apply_layout() -> void:
		var liquid := get_node_or_null("ClearWaterSurface") as TextureRect
		if not is_instance_valid(liquid):
			return
		var layout := Global.get_card_effect_layout("water")
		var target_size := Vector2(size.x * float(layout.get("width", 190.0)) / 100.0, size.y * float(layout.get("height", 128.0)) / 100.0)
		liquid.size = target_size
		liquid.position = (size - target_size) * 0.5 + Vector2(float(layout.get("offset_x", 0.0)), float(layout.get("offset_y", 0.0)))

class ShieldAuraOverlay extends Control:
	var perk_icon: Texture2D = null
	var perk_icon_checked := false

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		clip_contents = false
		queue_redraw()

	func _draw() -> void:
		var border_color := Color(0.45, 0.78, 1.0, 0.92)
		var aura_rect := Rect2(2.0, 2.0, maxf(size.x - 4.0, 2.0), maxf(size.y - 4.0, 2.0))
		draw_rect(aura_rect, Color(0.36, 0.62, 1.0, 0.10))
		draw_rect(aura_rect, border_color, false, 3.0)
		var inset_rect := Rect2(6.0, 6.0, maxf(size.x - 12.0, 2.0), maxf(size.y - 12.0, 2.0))
		draw_rect(inset_rect, Color(1.0, 1.0, 1.0, 0.35), false, 1.0)
		draw_rect(Rect2(size.x * 0.14, 6.0, size.x * 0.10, maxf(size.y - 12.0, 2.0)), Color(1.0, 1.0, 1.0, 0.10))
		draw_rect(Rect2(size.x * 0.74, 6.0, size.x * 0.08, maxf(size.y - 12.0, 2.0)), Color(1.0, 1.0, 1.0, 0.07))
		var emblem_center := Vector2(size.x * 0.5, 16.0)
		if not perk_icon_checked:
			perk_icon_checked = true
			if FileAccess.file_exists("res://assets/CardIcons/shield_perk.png"):
				perk_icon = load("res://assets/CardIcons/shield_perk.png")
		if perk_icon != null:
			draw_texture_rect(perk_icon, Rect2(emblem_center.x - 14.0, emblem_center.y - 8.0, 28.0, 28.0), false)
		var emblem := PackedVector2Array([
			emblem_center + Vector2(-9.0, -6.0), emblem_center + Vector2(9.0, -6.0),
			emblem_center + Vector2(9.0, 5.0), emblem_center + Vector2(0.0, 14.0),
			emblem_center + Vector2(-9.0, 5.0)])
		if perk_icon == null:
			draw_colored_polygon(emblem, Color(0.45, 0.78, 1.0, 0.95))
		var emblem_outline := emblem.duplicate()
		emblem_outline.append(emblem[0])
		draw_polyline(emblem_outline, Color(1.0, 1.0, 1.0, 0.85), 1.5, true)
		draw_circle(emblem_center + Vector2(-3.0, -4.0), 2.2, Color(1.0, 1.0, 1.0, 0.9))

# v185: полировка панелей (ребёнок лейбла значка). STRENGTH = 0.0 — выключить.
class CardGlossOverlay extends Control:
	const STRENGTH := 1.0
	static var _circle_tex: Texture2D = null
	static var _square_tex: Texture2D = null
	static var _plate_tex: Texture2D = null

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		_ensure_textures()
		resized.connect(queue_redraw)
		queue_redraw()

	static func _ensure_textures() -> void:
		if _circle_tex == null:
			_circle_tex = _bake(0)
		if _square_tex == null:
			_square_tex = _bake(1)
		if _plate_tex == null:
			_plate_tex = _bake(2)

	func _draw() -> void:
		if STRENGTH <= 0.0:
			return
		var s := size
		if s.x < 8.0 or s.y < 8.0:
			return
		_ensure_textures()
		var mode := Global.get_card_stat_badges_mode()
		if mode == 1:
			var r := sqrt(maxf(s.x, 1.0) * maxf(s.y, 1.0) / PI) * 0.95
			draw_texture_rect(_circle_tex, Rect2(s * 0.5 - Vector2(r, r), Vector2(r * 2.0, r * 2.0)), false, Color(1, 1, 1, STRENGTH))
		elif mode == 2:
			draw_texture_rect(_square_tex, Rect2(Vector2(1.5, 1.5), s - Vector2(3.0, 3.0)), false, Color(1, 1, 1, STRENGTH))
		else:
			draw_texture_rect(_plate_tex, Rect2(Vector2(1.0, 1.0), s - Vector2(2.0, 2.0)), false, Color(1, 1, 1, STRENGTH))

	# kind: 0 — круг, 1 — квадрат, 2 — скруглённая плашка.
	static func _bake(kind: int) -> Texture2D:
		var S := 64
		var bytes := PackedByteArray()
		bytes.resize(S * S * 4)
		bytes.fill(0)
		var half := Vector2(S * 0.5, S * 0.5)
		var radius := float(S) * 0.5 - 1.0
		var corner := 2.0 if kind == 1 else 13.0
		for y in S:
			var v := float(y) / float(S - 1)
			for x in S:
				var u := float(x) / float(S - 1)
				var p := Vector2(float(x) + 0.5, float(y) + 0.5)
				var d := 0.0
				if kind == 0:
					d = (p - half).length() - radius
				else:
					var q := (p - half).abs() - (half - Vector2(corner, corner))
					d = Vector2(maxf(q.x, 0.0), maxf(q.y, 0.0)).length() + minf(maxf(q.x, q.y), 0.0) - corner
				if d > 0.5:
					continue
				var mask := clampf(0.5 - d, 0.0, 1.0)
				var diag := u * 0.80 + v * 0.52
				var light := exp(-pow((diag - 0.42) / 0.26, 2.0)) * 0.055
				light += exp(-pow((diag - 0.60) / 0.055, 2.0)) * 0.085
				var shade := exp(-pow((diag - 0.86) / 0.16, 2.0)) * 0.05
				var a := clampf((light - shade) * mask, -0.5, 0.5)
				var idx := (y * S + x) * 4
				var c := 255 if a >= 0.0 else 0
				bytes[idx] = c
				bytes[idx + 1] = c
				bytes[idx + 2] = c
				bytes[idx + 3] = clampi(int(absf(a) * 255.0), 0, 255)
		return ImageTexture.create_from_image(Image.create_from_data(S, S, false, Image.FORMAT_RGBA8, bytes))

class StatBadgeShapeOverlay extends Control:
	var shape := ""
	var badge_fill := Color.WHITE
	var badge_border := Color.BLACK
	var border_width := 2.0
	var metal_mode := 0

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		if shape.is_empty():
			return
		if shape == "circle":
			var circle_radius := sqrt(maxf(size.x, 1.0) * maxf(size.y, 1.0) / PI) * 0.95
			if circle_radius <= 2.0:
				return
			var circle_center := size * 0.5
			_draw_metallic_circle(circle_center, circle_radius)
			draw_arc(circle_center, circle_radius, 0.0, TAU, 48, badge_border, border_width, true)
			return
		var points := _shape_points(size)
		if points.size() < 3:
			return
		draw_polygon(points, _vertex_metallic_colors(points))
		var outline := points.duplicate()
		outline.append(points[0])
		draw_polyline(outline, badge_border, border_width, true)

	func _metallic_ramp_color(t: float, base: Color) -> Color:
		if t < 0.5:
			return base.lerp(Color(1.0, 1.0, 1.0, base.a), lerpf(0.16, 0.02, t * 2.0))
		return base.lerp(Color(0.0, 0.0, 0.0, base.a), lerpf(0.0, 0.13, (t - 0.5) * 2.0))

	func _draw_metallic_circle(center: Vector2, radius: float) -> void:
		var strips := 36
		var strip_height := (radius * 2.0) / float(strips)
		var top_y := center.y - radius
		for strip_index in range(strips):
			var strip_center_y := top_y + (float(strip_index) + 0.5) * strip_height
			var dy := strip_center_y - center.y
			var chord_half := sqrt(maxf(radius * radius - dy * dy, 0.0))
			if chord_half <= 0.4:
				continue
			var t := clampf((strip_center_y - top_y) / maxf(radius * 2.0, 1.0), 0.0, 1.0)
			draw_rect(Rect2(center.x - chord_half, strip_center_y - strip_height * 0.55, chord_half * 2.0, strip_height * 1.1), _metallic_ramp_color(t, badge_fill))

	func _vertex_metallic_colors(points: PackedVector2Array) -> PackedColorArray:
		var min_y := INF
		var max_y := -INF
		for point in points:
			min_y = minf(min_y, point.y)
			max_y = maxf(max_y, point.y)
		var colors := PackedColorArray()
		var span := maxf(max_y - min_y, 1.0)
		for point in points:
			var t := clampf((point.y - min_y) / span, 0.0, 1.0)
			colors.append(_metallic_ramp_color(t, badge_fill))
		return colors

	func _shape_points(area: Vector2) -> PackedVector2Array:
		var points := PackedVector2Array()
		var inset := 1.5
		var w := area.x - inset * 2.0
		var h := area.y - inset * 2.0
		if w <= 2.0 or h <= 2.0:
			return points
		var x0 := inset
		var y0 := inset
		points.append(Vector2(x0, y0))
		points.append(Vector2(x0 + w, y0))
		points.append(Vector2(x0 + w, y0 + h))
		points.append(Vector2(x0, y0 + h))
		return points

class TempCardRibbon extends Control:
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	func _draw() -> void:
		var area := get_size()
		if area.y < 16.0 or area.x < 40.0:
			return
		var text_value := LocX.t("casino_temp_badge")
		var font := get_theme_default_font()
		var font_size := 11
		var band_height := 18.0
		draw_rect(Rect2(0.0, 0.0, area.x, band_height), Color(1.0, 0.62, 0.25, 0.92))
		if font != null:
			var text_size := font.get_string_size(text_value, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
			draw_string(font, Vector2((area.x - text_size.x) * 0.5, band_height * 0.5 + font_size * 0.35), text_value, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color(0.13, 0.09, 0.05, 1.0))

class RunClassAuraOverlay extends Control:
	var aura_color := Color(1.0, 0.85, 0.4)
	var aura_tier := 1

	func _init(class_color: Color = Color(1.0, 0.85, 0.4), tier: int = 1) -> void:
		aura_color = class_color
		aura_tier = clampi(tier, 1, 3)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	func _draw() -> void:
		var area := get_size()
		if area.x < 24.0 or area.y < 24.0:
			return
		var border_width := 3.0 + 0.5 * float(aura_tier - 1)
		for pass_index in range(3):
			var glow_grow := 3.0 + 4.0 * float(pass_index)
			var glow_rect := Rect2(-glow_grow, -glow_grow, area.x + 2.0 * glow_grow, area.y + 2.0 * glow_grow)
			var glow_alpha := (0.24 + 0.05 * float(aura_tier - 1)) - 0.06 * float(pass_index)
			draw_rect(glow_rect, Color(aura_color.r, aura_color.g, aura_color.b, maxf(0.05, glow_alpha)), false, 3.0)
		draw_rect(Rect2(0.0, 0.0, area.x, area.y), Color(aura_color.r, aura_color.g, aura_color.b, 1.0), false, border_width)
		if aura_tier >= 2:
			var inset := border_width + 2.0
			draw_rect(Rect2(inset, inset, area.x - 2.0 * inset, area.y - 2.0 * inset), Color(aura_color.r, aura_color.g, aura_color.b, 0.55), false, 1.0)
		var corner_len := minf(20.0, area.x * 0.22)
		var corner_color := Color(1.0, 0.86, 0.35, 0.95) if aura_tier >= 3 else Color(aura_color.r, aura_color.g, aura_color.b, 0.9)
		for corner_value in [Vector2(0.0, 0.0), Vector2(area.x, 0.0), Vector2(0.0, area.y), Vector2(area.x, area.y)]:
			var corner: Vector2 = corner_value
			var dir_x := -1.0 if corner.x > 0.0 else 1.0
			var dir_y := -1.0 if corner.y > 0.0 else 1.0
			var h_point := Vector2(corner.x + corner_len * dir_x, corner.y)
			var v_point := Vector2(corner.x, corner.y + corner_len * dir_y)
			draw_polyline(PackedVector2Array([h_point, corner, v_point]), corner_color, 2.5)
		var pip_size := 6.5
		for pip_index in range(aura_tier):
			var pip_center := Vector2(11.0, 13.0 + 11.0 * float(pip_index))
			var pip_points := PackedVector2Array([
				Vector2(pip_center.x, pip_center.y - pip_size),
				Vector2(pip_center.x + pip_size, pip_center.y),
				Vector2(pip_center.x, pip_center.y + pip_size),
				Vector2(pip_center.x - pip_size, pip_center.y)
			])
			draw_colored_polygon(pip_points, Color(aura_color.r, aura_color.g, aura_color.b, 0.9))

class KillMarkIcon extends Control:
	var effect: String = ""
	var color := Color(0.36, 0.92, 0.45)

	func _init(effect_value: String = "", color_value: Color = Color(0.36, 0.92, 0.45)) -> void:
		effect = effect_value
		color = color_value
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		clip_contents = false

	func set_glyph(effect_value: String, color_value: Color) -> void:
		effect = effect_value
		color = color_value
		queue_redraw()

	func _notification(what: int) -> void:
		if what == NOTIFICATION_RESIZED:
			queue_redraw()

	func _draw() -> void:
		if effect.is_empty():
			return
		var side := minf(get_size().x, get_size().y)
		if side < 8.0:
			return
		draw_glyph(self, effect, color, side, get_size() * 0.5)

	static func draw_glyph(canvas: CanvasItem, effect_key: String, glyph_color: Color, side: float, center: Vector2) -> void:
		var h := side * 0.5
		var dark := Color(0.05, 0.06, 0.08, 0.95)
		match effect_key:
			"heal_killer":
				var cross_half := h * 0.3
				var cross_len := h * 0.92
				canvas.draw_colored_polygon(PackedVector2Array([center + Vector2(-cross_half, -cross_len), center + Vector2(cross_half, -cross_len), center + Vector2(cross_half, -cross_half), center + Vector2(cross_len, -cross_half), center + Vector2(cross_len, cross_half), center + Vector2(cross_half, cross_half), center + Vector2(cross_half, cross_len), center + Vector2(-cross_half, cross_len), center + Vector2(-cross_half, cross_half), center + Vector2(-cross_len, cross_half), center + Vector2(-cross_len, -cross_half), center + Vector2(-cross_half, -cross_len)]), glyph_color)
			"attack_up":
				var shaft_half := h * 0.26
				canvas.draw_colored_polygon(PackedVector2Array([center + Vector2(-shaft_half, h * 0.95), center + Vector2(shaft_half, h * 0.95), center + Vector2(shaft_half, -h * 0.05), center + Vector2(h * 0.8, -h * 0.05), center + Vector2(0.0, -h * 0.95), center + Vector2(-h * 0.8, -h * 0.05), center + Vector2(-shaft_half, -h * 0.05)]), glyph_color)
			"heal_all":
				var heart_points := PackedVector2Array()
				for i in range(28):
					var heart_angle := TAU * float(i) / 28.0
					var heart_x := 16.0 * pow(sin(heart_angle), 3.0)
					var heart_y := -(13.0 * cos(heart_angle) - 5.0 * cos(2.0 * heart_angle) - 2.0 * cos(3.0 * heart_angle) - cos(4.0 * heart_angle))
					heart_points.append(center + Vector2(heart_x, heart_y) * (h / 17.0))
				canvas.draw_colored_polygon(heart_points, glyph_color)
			"stun_enemies":
				var spiral_points := PackedVector2Array()
				for i in range(30):
					var spiral_t := float(i) / 29.0
					var spiral_angle := spiral_t * 2.4 * PI
					spiral_points.append(center + Vector2(cos(spiral_angle), sin(spiral_angle)) * (h * (0.12 + 0.82 * spiral_t)))
				canvas.draw_polyline(spiral_points, glyph_color, h * 0.26)
			"kill_random_enemy":
				canvas.draw_circle(center + Vector2(0.0, -h * 0.18), h * 0.72, glyph_color)
				canvas.draw_rect(Rect2(center + Vector2(-h * 0.44, h * 0.34), Vector2(h * 0.88, h * 0.5)), glyph_color)
				canvas.draw_circle(center + Vector2(-h * 0.3, -h * 0.24), h * 0.17, dark)
				canvas.draw_circle(center + Vector2(h * 0.3, -h * 0.24), h * 0.17, dark)
			"damage_all_enemies":
				var burst_points := PackedVector2Array()
				for i in range(16):
					var burst_angle := TAU * float(i) / 16.0 - PI * 0.5
					var burst_radius := h * (0.95 if i % 2 == 0 else 0.42)
					burst_points.append(center + Vector2(cos(burst_angle), sin(burst_angle)) * burst_radius)
				canvas.draw_colored_polygon(burst_points, glyph_color)
			"dirty_killer":
				var drop_points := PackedVector2Array([center + Vector2(0.0, -h * 0.98)])
				for i in range(11):
					var drop_angle := deg_to_rad(209.0 + 12.2 * float(i))
					drop_points.append(center + Vector2(cos(drop_angle), sin(drop_angle)) * (h * 0.62) + Vector2(0.0, h * 0.3))
				canvas.draw_colored_polygon(drop_points, glyph_color)
			"stun_killer":
				canvas.draw_polyline(PackedVector2Array([center + Vector2(-h * 0.92, -h * 0.9), center + Vector2(0.0, -h * 0.9), center + Vector2(-h * 0.92, 0.0), center + Vector2(0.0, 0.0)]), glyph_color, h * 0.24)
				canvas.draw_polyline(PackedVector2Array([center + Vector2(h * 0.1, h * 0.35), center + Vector2(h * 0.92, h * 0.35), center + Vector2(h * 0.1, h * 0.95), center + Vector2(h * 0.92, h * 0.95)]), glyph_color, h * 0.24)
			"damage_all_players":
				canvas.draw_colored_polygon(PackedVector2Array([center + Vector2(0.0, -h * 0.98), center + Vector2(h * 0.82, -h * 0.62), center + Vector2(h * 0.82, h * 0.1), center + Vector2(0.0, h * 0.98), center + Vector2(-h * 0.82, h * 0.1), center + Vector2(-h * 0.82, -h * 0.62)]), glyph_color)
				canvas.draw_polyline(PackedVector2Array([center + Vector2(0.0, -h * 0.98), center + Vector2(-h * 0.16, -h * 0.25), center + Vector2(h * 0.16, h * 0.12), center + Vector2(-h * 0.1, h * 0.5), center + Vector2(0.0, h * 0.98)]), dark, h * 0.16)
			_:
				canvas.draw_circle(center, h * 0.8, glyph_color)

class KillMarkOverlay extends Control:
	var mark_color := Color(0.36, 0.92, 0.45)
	var corner_color := Color(1.0, 0.86, 0.35)
	var turns_left := 0
	var active := false
	var effect: String = ""

	func _init(color_value: Color = Color(0.36, 0.92, 0.45), turns: int = 0, corner_value: Color = Color(1.0, 0.86, 0.35)) -> void:
		mark_color = color_value
		corner_color = corner_value
		turns_left = maxi(0, turns)
		active = turns_left > 0
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		clip_contents = false
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	func _ready() -> void:
		resized.connect(queue_redraw)
		queue_redraw()

	func _draw() -> void:
		if not active:
			return
		var area := get_size()
		if area.x < 24.0 or area.y < 24.0:
			return
		for pass_index in range(3):
			var grow := 3.0 + 4.0 * float(pass_index)
			var glow_rect := Rect2(-grow, -grow, area.x + 2.0 * grow, area.y + 2.0 * grow)
			draw_rect(glow_rect, Color(mark_color.r, mark_color.g, mark_color.b, 0.26 - 0.06 * float(pass_index)), false, 3.0)
		draw_rect(Rect2(1.0, 1.0, area.x - 2.0, area.y - 2.0), Color(mark_color.r, mark_color.g, mark_color.b, 1.0), false, 3.0)
		draw_rect(Rect2(5.0, 5.0, area.x - 10.0, area.y - 10.0), Color(1.0, 1.0, 1.0, 0.22), false, 1.0)
		var corner_len := minf(18.0, area.x * 0.2)
		for corner_item in [Vector2(2.0, 2.0), Vector2(area.x - 2.0, 2.0), Vector2(2.0, area.y - 2.0), Vector2(area.x - 2.0, area.y - 2.0)]:
			var corner: Vector2 = corner_item
			var dir_x := -1.0 if corner.x > area.x * 0.5 else 1.0
			var dir_y := -1.0 if corner.y > area.y * 0.5 else 1.0
			draw_polyline(PackedVector2Array([Vector2(corner.x + corner_len * dir_x, corner.y), corner, Vector2(corner.x, corner.y + corner_len * dir_y)]), corner_color, 2.5)
		if effect.is_empty():
			return
		var font := get_theme_default_font()
		if font == null or area.x < 90.0:
			return
		var name_text := LocX.t("kill_mark_short_" + effect)
		var turns_text := "· " + str(turns_left)
		var font_size := 12
		var name_width := font.get_string_size(name_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		var turns_width := font.get_string_size(turns_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		var pill_width := 7.0 + 14.0 + 6.0 + name_width + 8.0 + turns_width + 8.0
		var text_room := name_width
		if pill_width > area.x - 6.0:
			pill_width = area.x - 6.0
			text_room = maxf(20.0, pill_width - 27.0 - turns_width - 8.0)
		var pill_rect := Rect2(roundf((area.x - pill_width) * 0.5), 26.0, pill_width, 19.0)
		var pill_style := StyleBoxFlat.new()
		pill_style.bg_color = Color(0.04, 0.05, 0.07, 0.86)
		pill_style.set_corner_radius_all(9)
		pill_style.set_border_width_all(1)
		pill_style.border_color = mark_color
		draw_style_box(pill_style, pill_rect)
		KillMarkIcon.draw_glyph(self, effect, mark_color, 13.0, Vector2(pill_rect.position.x + 14.0, pill_rect.get_center().y))
		draw_string(font, Vector2(pill_rect.position.x + 27.0, pill_rect.get_center().y + 4.5), name_text, HORIZONTAL_ALIGNMENT_LEFT, text_room, font_size, Color(1.0, 0.98, 0.9))
		draw_string(font, Vector2(pill_rect.end.x - 8.0 - turns_width, pill_rect.get_center().y + 4.5), turns_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, mark_color)

class MetallicGleamOverlay extends Control:
	# v188: код шейдера блика — константа (текст скопирован посимвольно), сам Shader
	# компилируется ОДИН раз на процесс (_gleam_shader); раньше Shader.new() был в _ready КАЖДОГО оверлея.
	const GLEAM_SHADER_CODE := """
shader_type canvas_item;
render_mode unshaded;
uniform vec4 gleam_color : source_color = vec4(1.0, 0.92, 0.65, 1.0);
uniform float gleam_strength : hint_range(0.0, 1.0) = 0.24;
uniform float gleam_speed : hint_range(0.0, 0.5) = 0.045;
void fragment() {
	vec2 uv = UV;
	float diagonal = uv.x * 0.82 + uv.y * 0.55;
	float band = fract(diagonal - TIME * gleam_speed);
	float sweep = smoothstep(0.0, 0.012, band) * (1.0 - smoothstep(0.055, 0.10, band));
	float edge = smoothstep(0.0, 0.08, uv.x) * (1.0 - smoothstep(0.92, 1.0, uv.x))
		* smoothstep(0.0, 0.06, uv.y) * (1.0 - smoothstep(0.94, 1.0, uv.y));
	vec2 sparkle_cell = floor(uv * 90.0 + TIME * 2.0);
	float sparkle = step(0.9985, fract(sin(sparkle_cell.x * 12.9898 + sparkle_cell.y * 78.233) * 43758.5453));
	float alpha = gleam_strength * (sweep * edge + sparkle * 0.8);
	COLOR = vec4(gleam_color.rgb, clamp(alpha, 0.0, 0.85));
}
"""
	static var _gleam_shader: Shader = null

	static func _shared_gleam_shader() -> Shader:
		if _gleam_shader == null:
			_gleam_shader = Shader.new()
			_gleam_shader.code = GLEAM_SHADER_CODE
		return _gleam_shader

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		clip_contents = false
		var surface := ColorRect.new()
		surface.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		surface.mouse_filter = Control.MOUSE_FILTER_IGNORE
		surface.color = Color(1.0, 1.0, 1.0, 0.0)
		var gleam_material := ShaderMaterial.new()
		gleam_material.shader = _shared_gleam_shader()   # v188
		surface.material = gleam_material
		add_child(surface)
		add_child(surface)

	func set_metal_color(color_value: Color) -> void:
		for child in get_children():
			if child is ColorRect and (child as ColorRect).material is ShaderMaterial:
				((child as ColorRect).material as ShaderMaterial).set_shader_parameter("gleam_color", color_value)

# ---------------------------------------------------------------------------
# СИГНАЛЫ
# ---------------------------------------------------------------------------
signal pressed(card: Card)
signal double_clicked(card: Card)
signal preview_show(card: Card)
signal preview_hide()
signal drag_started(card: Card)
signal drag_ended(card: Card)
signal heal_dropped_on_me(source_card: Card, target_card: Card)

# ---------------------------------------------------------------------------
# СОСТОЯНИЕ
# ---------------------------------------------------------------------------
var design_variant_override: String = ""
var ignore_selected_cover: bool = false
var standard_level1_cover: bool = false
var _responsive_layout: Array[Dictionary] = []
var data: CardData
var source_data: CardData
var progress_level: int = 1
var owns_fixed_level := false
var _display_size_target: Vector2 = Vector2.ZERO
var _layout_applied_size: Vector2 = Vector2.ZERO
var _layout_dirty := true
var _forecast_signature: String = ""
var _mods_signature: String = ""
var _debuff_signature: String = ""
var _variant_cache := ""
var _variant_key := ""
var _design_cache: Dictionary = {}
var _design_key := ""
var _badge_refresh_queued := false
var _gloss: CardGlossOverlay = null
var _xp_fraction := 0.0
var received_play_experience := false
var xp_bar: Control
var xp_bar_fill: ColorRect
var art_texture_rect: TextureRect
var _metallic_gleam: Control = null
var _temp_ribbon: Control = null
var _run_class_aura: RunClassAuraOverlay = null
var run_class_visual_key := ""
var run_class_visual_level := 0
var _temporary_art_texture: Texture2D = null
var _temporary_art_base: Texture2D = null
var card_background: Panel
var is_dead_visual := false
var is_forecast_dead_visual := false
var battle_forecast_active := false
var collection_battle_mods: Dictionary = {}
var collection_mods_neutral := false
var battle_forecast_values: Dictionary = {}
var battle_forecast_dirty_zones: Array[String] = []
var drag_preview_connected_zone: String = ""
var is_drag_preview_visual := false
var current_attack: int
var current_defense: int
var current_front: int
var current_top: int
var current_back: int
var connections: Dictionary = {}
var played_turn: int = -1
var is_overhealed := false
var is_healing_top_locked := false
var _target_hover_zone: String = ""
var _right_preview_active: bool = false
var _drag_highlight_zones: Array[String] = []
var is_dirty_top := false
var is_dirty_front := false
var is_dirty_back := false
var is_water_shield_front := false
var is_water_shield_back := false
var shield_ready_visual := false
var _shield_aura: ShieldAuraOverlay = null
var _shield_gleam: MetallicGleamOverlay = null
var mult_badge_lbl: Label = null
var casino_run_flat_mods: Dictionary = {}
var price_panel_background_enabled := true
var active_team_id := ""
var active_team_bonus_values: Dictionary = {}
var team_override_images: Dictionary = {}
var is_enraged := false
var stun_turns: int = 0
var stun_cooldown: int = 0
var stunned_enemies: Array[int] = []
var grudge_stunner: Card = null
var auto_locked: Dictionary = {}
var kill_mark_effect := ""
var kill_mark_turns := 0
var kill_mark_positive := false
var _kill_mark_overlay: KillMarkOverlay = null
var stun_shade: ColorRect = null
var is_on_board := false
var home_position := Vector2.ZERO
var home_rotation := 0.0
var base_z := 0
var _tween: Tween
var hand_tween: Tween
var aura_tween: Tween
var can_drag := false
var is_dragging := false
var was_dragged := false
var _active_drag_preview: Card = null
var enable_tooltips := true
var hide_price_and_energy := false
var level_stars_enabled := true
var is_enemy_card := false
var display_price := false
var price_element_enabled := true
var cost_element_enabled := true
var click_count := 0
var click_timer: Timer
var aura: Panel
var rarity_frame: Panel
var title_label: Label
var desc_label: Label
var desc_secondary_label: Label
var flag_label: TextureRect
var cost_label: Label
var atk_label: Label
var def_front_lbl: Label
var def_top_lbl: Label
var def_back_lbl: Label
var def_hp_lbl: Label
var price_label: Label
var effects_background: Panel
var effects_row: HBoxContainer
var active_defense_label: Label
var traits_box: VBoxContainer
var target_icon: TextureRect
var stun_icon: TextureRect
var rage_icon: TextureRect
var chain_icon: TextureRect
var level_star_icons: Array[TextureRect] = []
var tooltip_panel: Panel
var tooltip_label: Label
var battle_buff_texts: Array[String] = []
var battle_debuff_texts: Array[String] = []
var status_box: VBoxContainer = null
var debuffed_stat_marks: Dictionary = {}
var summon_countdown_badge: Label = null
var _last_card_sfx_paths: Dictionary = {}
# v186: отложенная расшифровка обложки (кабинет игрока).
var defer_cover_decode := false
# v196: ОБЛЕГЧЁННЫЙ призрак переноса (PlayerRoom._make_bench_ghost_card): без глянца панелей
# (BadgeGloss), без шейдера звёзд и MetallicGleam, без clip-маски арта — призрак строится
# быстрее и не тянет шейдеры за собой при переносе. Обложка, рамки и цифры остаются.
# Вид призрака — карта без блеска и с прямыми углами обложки (допустимое отличие).
var ghost_mode := false
var _cover_pending_registered := false

# ---------------------------------------------------------------------------
# СБОРКА
# ---------------------------------------------------------------------------
func setup(card_data: CardData, show_price: bool = false, show_tooltips: bool = true, enemy: bool = false, preview_level: int = 0) -> void:
	source_data = card_data
	_display_size_target = Vector2.ZERO
	_layout_applied_size = Vector2.ZERO
	_layout_dirty = true
	_forecast_signature = ""
	_mods_signature = ""
	_debuff_signature = ""
	_variant_key = ""
	_design_key = ""
	_xp_fraction = 0.0
	_gloss = null
	# v186: карта пересобрана — прежняя отложенная обложка неактуальна.
	_pending_cover_cards.erase(get_instance_id())
	_cover_pending_registered = false
	data = card_data.duplicate(true) as CardData
	enable_tooltips = show_tooltips
	is_enemy_card = enemy
	display_price = show_price
	price_panel_background_enabled = true
	active_team_id = ""
	active_team_bonus_values.clear()
	team_override_images.clear()
	is_water_shield_front = false
	is_water_shield_back = false
	shield_ready_visual = false
	_shield_aura = null
	casino_run_flat_mods = {}
	if has_meta("battle_heal_shield_zones"):
		remove_meta("battle_heal_shield_zones")
	price_element_enabled = true
	cost_element_enabled = true
	is_forecast_dead_visual = false
	battle_forecast_active = false
	battle_forecast_values.clear()
	battle_forecast_dirty_zones.clear()
	debuffed_stat_marks = {}
	drag_preview_connected_zone = ""
	for child in get_children():
		if child != click_timer:
			remove_child(child)
			child.free()
	level_star_icons.clear()
	tooltip_panel = null
	tooltip_label = null
	received_play_experience = false
	is_dead_visual = false
	progress_level = 1
	owns_fixed_level = false
	if source_data != null:
		if preview_level > 0:
			progress_level = clampi(preview_level, 1, 3)
			owns_fixed_level = true
			_apply_level_data(progress_level, false)
		elif not is_enemy_card:
			var saved_progress: Dictionary = Global.get_card_progress(source_data)
			progress_level = int(saved_progress.get("level", 1))
			_apply_level_data(progress_level, false)
	current_attack = data.attack
	current_defense = data.defense
	current_front = data.def_front
	current_top = data.def_top
	current_back = data.def_back
	connections.clear()
	is_enraged = false
	stun_turns = 0
	stun_cooldown = 0
	stunned_enemies.clear()
	grudge_stunner = null
	auto_locked.clear()
	is_healing_top_locked = false
	_build()
	_refresh_effects_panel()
	_capture_responsive_layout()
	if is_enemy_card:
		scale = Vector2.ONE

func set_display_size(target_size: Vector2, force: bool = false) -> void:
	if target_size.x <= 0.0 or target_size.y <= 0.0:
		return
	_display_size_target = Vector2(target_size)
	if _responsive_layout.is_empty():
		_capture_responsive_layout()
	if not force and not _layout_dirty and _layout_applied_size == target_size:
		return
	var sx: float = target_size.x / CARD_SIZE.x
	var sy: float = target_size.y / CARD_SIZE.y
	var font_scale: float = minf(sx, sy)
	custom_minimum_size = target_size
	size = target_size
	pivot_offset = target_size * 0.5
	for item in _responsive_layout:
		var control_ref: Variant = item.get("control")
		if not is_instance_valid(control_ref):
			continue
		var control: Control = control_ref as Control
		if control == null or control.is_queued_for_deletion():
			continue
		var parent_node: Node = control.get_parent()
		var parent_is_container: bool = parent_node is Container
		var base_minimum: Vector2 = item.get("minimum", Vector2.ZERO)
		var want_minimum := base_minimum * Vector2(sx, sy)
		if control.custom_minimum_size != want_minimum:
			control.custom_minimum_size = want_minimum
		if not parent_is_container:
			var ol := float(item.get("offset_left", control.offset_left)) * sx
			var orr := float(item.get("offset_right", control.offset_right)) * sx
			var ot := float(item.get("offset_top", control.offset_top)) * sy
			var ob := float(item.get("offset_bottom", control.offset_bottom)) * sy
			if not is_equal_approx(control.offset_left, ol):
				control.offset_left = ol
			if not is_equal_approx(control.offset_right, orr):
				control.offset_right = orr
			if not is_equal_approx(control.offset_top, ot):
				control.offset_top = ot
			if not is_equal_approx(control.offset_bottom, ob):
				control.offset_bottom = ob
		if control is Label or control is Button or control is CheckBox or control is CheckButton:
			var base_font: int = int(item.get("font_size", 14))
			control.set_meta("font_base", base_font)
			_set_font_size(control, maxi(1, roundi(float(base_font) * font_scale)))
			if control is Label:
				var base_outline: int = int(item.get("outline_size", 0))
				if base_outline > 0:
					_set_const(control, "outline_size", maxi(1, roundi(float(base_outline) * font_scale)))
	if is_inside_tree():
		var battle := get_tree().current_scene
		if is_instance_valid(battle) and battle.has_method("_update_global_stan_button"):
			battle.call_deferred("_update_global_stan_button")
	_layout_applied_size = target_size
	_layout_dirty = false
	_refresh_badge_overlays_layout()

func _capture_responsive_layout() -> void:
	_responsive_layout.clear()
	var pending: Array[Node] = []
	for child in get_children():
		pending.append(child)
	while not pending.is_empty():
		var node: Node = pending.pop_back()
		for child in node.get_children():
			pending.append(child)
		if not node is Control:
			continue
		var control: Control = node as Control
		var record: Dictionary = {
			"control": control,
			"position": control.position,
			"size": control.size,
			"minimum": control.custom_minimum_size,
			"offset_left": control.offset_left,
			"offset_right": control.offset_right,
			"offset_top": control.offset_top,
			"offset_bottom": control.offset_bottom
		}
		if control is Label or control is Button or control is CheckBox or control is CheckButton:
			record["font_size"] = control.get_theme_font_size("font_size")
		if control is Label:
			record["outline_size"] = control.get_theme_constant("outline_size")
		_responsive_layout.append(record)

func _font_scale() -> float:
	if _display_size_target == Vector2.ZERO:
		return 1.0
	return minf(_display_size_target.x / CARD_SIZE.x, _display_size_target.y / CARD_SIZE.y)

# Схема резолвится один раз за кадр.
func _current_design_variant() -> String:
	var key := "%d|%d|%s" % [Engine.get_process_frames(), progress_level, design_variant_override]
	if key == _variant_key and not _variant_cache.is_empty():
		return _variant_cache
	_variant_key = key
	_variant_cache = _resolve_current_design_variant()
	return _variant_cache

func _resolve_current_design_variant() -> String:
	if not design_variant_override.is_empty():
		return _resolved_design_variant(design_variant_override)
	if source_data != null and has_meta("copy_uid"):
		var copy_design := str(Global.get_card_copy_design_override(source_data, int(get_meta("copy_uid")))).strip_edges()
		if not copy_design.is_empty():
			return _resolved_design_variant(copy_design)
	if source_data != null:
		var cabinet_override := str(Global.get_card_design_override(source_data, progress_level)).strip_edges()
		if not cabinet_override.is_empty():
			return _resolved_design_variant(cabinet_override)
	if source_data != null and progress_level >= 2:
		var level_variant := ""
		if progress_level >= 3:
			level_variant = str(source_data.level_3_design_variant).strip_edges()
		if level_variant.is_empty():
			level_variant = str(source_data.level_2_design_variant).strip_edges()
		if not level_variant.is_empty():
			return _resolved_design_variant(level_variant)
	if source_data != null and not str(source_data.design_variant).strip_edges().is_empty():
		return _resolved_design_variant(str(source_data.design_variant).strip_edges())
	return _resolved_design_variant(Global.get_card_design_variant())

func _resolved_design_variant(variant_id: String) -> String:
	var safe_id := str(variant_id).strip_edges()
	if safe_id.is_empty():
		safe_id = Global.get_card_design_variant()
	if safe_id != "auto":
		return safe_id
	if source_data == null:
		return "classic"
	var art_path := CardDatabase.get_card_auto_cover_path(source_data, 1, false)
	if art_path.is_empty():
		art_path = str(source_data.image_path)
	var card_identity := str(source_data.database_id)
	if card_identity.strip_edges().is_empty():
		card_identity = str(source_data.resource_path)
	if card_identity.strip_edges().is_empty():
		card_identity = str(source_data.title)
	return UiStyleScript.auto_variant_for_card(card_identity, art_path)

func _design_dict() -> Dictionary:
	var variant := _current_design_variant()
	var key := "%d|%s" % [Engine.get_process_frames(), variant]
	if key != _design_key:
		_design_key = key
		_design_cache = UiStyleScript.get_card_design_variant(variant)
	return _design_cache

func _design_overrides_editor() -> bool:
	return _current_design_variant() != "classic"

func _metallic_shine_boost() -> float:
	return 1.0

func _update_metallic_gleam() -> void:
	if is_instance_valid(_metallic_gleam):
		_metallic_gleam.visible = false

func _badge_shape_for(_is_attack: bool) -> String:
	var badges_mode := Global.get_card_stat_badges_mode()
	if badges_mode == 1:
		return "circle"
	if badges_mode == 2:
		return "square"
	return ""

func _badge_overlay_enabled() -> bool:
	return _design_overrides_editor() or Global.get_card_stat_badges_mode() != 0

func _get_badge_shape_overlay(label: Control) -> StatBadgeShapeOverlay:
	if not is_instance_valid(label):
		return null
	var overlay := get_node_or_null("BadgeShape" + str(label.name)) as StatBadgeShapeOverlay
	if not _badge_overlay_enabled():
		if is_instance_valid(overlay):
			overlay.queue_free()
		return null
	return overlay

func _sync_badge_shape(label: Control, is_attack: bool, fill: Color, border: Color) -> void:
	if not is_instance_valid(label):
		return
	var overlay_name := "BadgeShape" + str(label.name)
	var overlay := get_node_or_null(overlay_name) as StatBadgeShapeOverlay
	var shape := _badge_shape_for(is_attack)
	if shape.is_empty() or not _badge_overlay_enabled():
		if is_instance_valid(overlay):
			overlay.queue_free()
		return
	if not is_instance_valid(overlay):
		overlay = StatBadgeShapeOverlay.new()
		overlay.name = overlay_name
		overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(overlay)
		move_child(overlay, label.get_index())
	overlay.shape = shape
	overlay.badge_fill = fill
	overlay.badge_border = border
	overlay.metal_mode = _metallic_mode_arg()
	overlay.position = label.position
	overlay.size = label.size
	overlay.visible = label.visible
	overlay.queue_redraw()

func _refresh_badge_overlays_layout() -> void:
	for badge_label in [atk_label, def_top_lbl, def_front_lbl, def_back_lbl, def_hp_lbl]:
		if not is_instance_valid(badge_label):
			continue
		var overlay := get_node_or_null("BadgeShape" + str(badge_label.name)) as StatBadgeShapeOverlay
		if is_instance_valid(overlay):
			if overlay.position != badge_label.position:
				overlay.position = badge_label.position
			if overlay.size != badge_label.size:
				overlay.size = badge_label.size
			if overlay.visible != badge_label.visible:
				overlay.visible = badge_label.visible

func _metallic_mode_arg() -> int:
	if data != null:
		return int(data.metallic_mode)
	if source_data != null:
		return int(source_data.metallic_mode)
	return 0

func get_visual_theme_color(key: String, fallback: Color) -> Color:
	return UiStyleScript.card_design_color(_current_design_variant(), key, fallback)

# v185: полировка НА ПАНЕЛЯХ; старый глянец карты снимается.
func _ensure_gloss() -> void:
	if ghost_mode:
		return   # v196: у призрака глянец панелей не строится
	var old := get_node_or_null("CardGloss")
	if old != null:
		old.queue_free()
	_gloss = null
	for badge in [atk_label, def_top_lbl, def_front_lbl, def_back_lbl, def_hp_lbl, cost_label]:
		if not is_instance_valid(badge):
			continue
		var existing := badge.get_node_or_null("BadgeGloss") as CardGlossOverlay
		if is_instance_valid(existing):
			existing.queue_redraw()
			continue
		var g := CardGlossOverlay.new()
		g.name = "BadgeGloss"
		badge.add_child(g)

func set_xp_fraction(f: float) -> void:
	_xp_fraction = clampf(f, 0.0, 1.0)
	if not is_instance_valid(xp_bar_fill) or not is_instance_valid(xp_bar):
		return
	var target := Vector2(maxf(0.0, xp_bar.size.x - 2.0) * _xp_fraction, maxf(1.0, xp_bar.size.y - 2.0))
	if xp_bar_fill.size != target:
		xp_bar_fill.size = target

func _apply_level_data(level: int, adjust_current_values: bool) -> void:
	if source_data == null or data == null:
		return
	var old_attack := data.attack
	var old_defense := data.defense
	var old_front := data.def_front
	var old_top := data.def_top
	var old_back := data.def_back
	var tier: Dictionary = source_data.get_level_data(clampi(level, 1, 3))
	data.attack = int(tier.get("attack", source_data.attack))
	data.defense = int(tier.get("defense", source_data.defense))
	data.def_front = int(tier.get("def_front", source_data.def_front))
	data.def_top = int(tier.get("def_top", source_data.def_top))
	data.def_back = int(tier.get("def_back", source_data.def_back))
	data.card_traits = tier.get("card_traits", source_data.card_traits).duplicate(true)
	data.image_path = str(tier.get("image_path", source_data.image_path))
	data.death_image_path = str(tier.get("death_image_path", source_data.death_image_path))
	data.identity_reverse_order = bool(tier.get("identity_reverse_order", source_data.identity_reverse_order or source_data.identity_position_bottom))
	data.identity_position_bottom = false
	data.identity_offset_x = float(tier.get("identity_offset_x", source_data.identity_offset_x))
	data.identity_offset_y = float(tier.get("identity_offset_y", source_data.identity_offset_y))
	data.birthday_offset_x = float(tier.get("birthday_offset_x", source_data.birthday_offset_x))
	data.flag_offset_x = float(tier.get("flag_offset_x", source_data.flag_offset_x))
	for identity_pair in [["level_2_", 2], ["level_3_", 3]]:
		var identity_prefix: String = str(identity_pair[0])
		if level < int(identity_pair[1]):
			continue
		for offset_prop in ["identity_offset_x", "identity_offset_y", "birthday_offset_x", "flag_offset_x"]:
			var tier_offset := float(source_data.get(identity_prefix + offset_prop))
			if absf(tier_offset - float(data.get(offset_prop))) > 0.001:
				data.set(offset_prop, tier_offset)
	if bool(source_data.custom_colors_enabled):
		if bool(tier.get("visual_theme_override", false)) and not (tier.get("visual_theme", {}) as Dictionary).is_empty():
			data.visual_theme = (tier.get("visual_theme", {}) as Dictionary).duplicate(true)
		else:
			data.visual_theme = source_data.visual_theme.duplicate(true)
	else:
		data.visual_theme = {}
	data.color = tier.get("color", source_data.color)
	Global.apply_card_balance(data, source_data, is_enemy_card, level)
	for stat_key in ["attack", "defense", "def_front", "def_top", "def_back"]:
		var tier_bonus := int(active_team_bonus_values.get(stat_key, 0))
		if stat_key == "def_back" and (data.def_back <= 0 and not data.card_traits.has(CardData.CardTrait.HAS_BACK_DEFENSE)):
			tier_bonus = 0
		data.set(stat_key, maxi(0, int(data.get(stat_key)) + tier_bonus))
	for flat_key_value in ["attack", "defense", "def_front", "def_top", "def_back"]:
		var flat_key := str(flat_key_value)
		var flat_mod_value := int(casino_run_flat_mods.get(flat_key, 0))
		if flat_mod_value != 0 and int(data.get(flat_key)) > 0:
			data.set(flat_key, maxi(0, int(data.get(flat_key)) + flat_mod_value))
	if adjust_current_values:
		current_attack = maxi(0, current_attack + data.attack - old_attack)
		current_defense = maxi(0, current_defense + data.defense - old_defense)
		current_front = maxi(0, current_front + data.def_front - old_front)
		current_top = maxi(0, current_top + data.def_top - old_top)
		current_back = maxi(0, current_back + data.def_back - old_back)
	progress_level = clampi(level, 1, 3)
	_variant_key = ""
	if data.def_back <= 0 and not data.card_traits.has(CardData.CardTrait.HAS_BACK_DEFENSE) and is_instance_valid(def_back_lbl):
		def_back_lbl.queue_free()
		def_back_lbl = null
	if is_inside_tree() and is_instance_valid(title_label):
		_ensure_back_defense_label()
	_update_card_art()
	_rebuild_trait_labels()
	update_stats()
	_refresh_progress_ui()
	_apply_card_visual_style()

func gain_action_experience(action: String) -> void:
	if has_meta("casino_summon"):
		var owner_value: Variant = get_meta("casino_summon_owner") if has_meta("casino_summon_owner") else null
		var owner_card := owner_value as Card
		if owner_card != null and is_instance_valid(owner_card) and owner_card != self and not owner_card.is_enemy_card and not owner_card.has_meta("casino_summon"):
			owner_card.gain_action_experience(action)
		return
	if is_enemy_card or source_data == null or is_dead_visual:
		return
	var _result: Dictionary = Global.add_card_experience(source_data, action, int(progress_level) if owns_fixed_level else 0, _battle_copy_uid())
	_refresh_progress_ui()

func _on_card_progress_changed(card_id: String, _level: int) -> void:
	if is_enemy_card or source_data == null:
		return
	if not card_id.is_empty() and card_id != source_data.get_progress_key():
		return
	if owns_fixed_level:
		_refresh_progress_ui()
		return
	var progress: Dictionary = Global.get_card_progress(source_data)
	var new_level := int(progress.get("level", 1))
	if new_level != progress_level and is_inside_tree():
		_apply_level_data(new_level, true)
	else:
		_refresh_progress_ui()

func _on_game_balance_changed() -> void:
	if is_enemy_card or source_data == null:
		return
	if owns_fixed_level:
		_refresh_progress_ui()
		return
	var progress: Dictionary = Global.get_card_progress(source_data)
	var new_level := int(progress.get("level", 1))
	if new_level != progress_level and is_inside_tree():
		_apply_level_data(new_level, true)
	else:
		_refresh_progress_ui()

func _get_card_flag_texture(flag_value: String) -> Texture2D:
	var normalized_value := flag_value.strip_edges()
	if normalized_value.is_empty():
		return null
	var normalized_key := normalized_value.to_lower()
	var flag_key := str(CARD_FLAG_EMOJI_TO_CODE.get(normalized_value, CARD_FLAG_EMOJI_TO_CODE.get(normalized_key, normalized_key)))
	if not CARD_FLAG_TEXTURE_PATHS.has(flag_key):
		for legacy_value in CARD_FLAG_EMOJI_TO_CODE.keys():
			var legacy_text := str(legacy_value).to_lower()
			if not legacy_text.is_empty() and normalized_key.contains(legacy_text):
				flag_key = str(CARD_FLAG_EMOJI_TO_CODE[legacy_value])
				break
	if not CARD_FLAG_TEXTURE_PATHS.has(flag_key):
		return null
	if not _card_flag_texture_cache.has(flag_key):
		var flag_path := str(CARD_FLAG_TEXTURE_PATHS[flag_key])
		var loaded_flag: Texture2D = null
		if ResourceLoader.exists(flag_path):
			loaded_flag = _cached_texture(flag_path)
		if not is_instance_valid(loaded_flag):
			var png_path := "res://assets/Flags/%s.png" % flag_key
			if ResourceLoader.exists(png_path):
				loaded_flag = _cached_texture(png_path)
		_card_flag_texture_cache[flag_key] = loaded_flag
		_trim_texture_cache(_card_flag_texture_cache)   # v188
	return _card_flag_texture_cache.get(flag_key) as Texture2D

func _refresh_card_flag() -> void:
	if not is_instance_valid(flag_label) or data == null:
		return
	flag_label.texture = _get_card_flag_texture(str(data.flag))
	flag_label.visible = flag_label.texture != null
	flag_label.size = Vector2(24.0, 16.0)
	flag_label.custom_minimum_size = Vector2(24.0, 16.0)
	flag_label.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	flag_label.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	flag_label.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	flag_label.modulate = Color.WHITE
	flag_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flag_label.z_as_relative = true
	flag_label.z_index = 0
	flag_label.move_to_front()

func _apply_identity_block_layout() -> void:
	if data == null:
		return
	var title_valid := is_instance_valid(title_label)
	var date_valid := is_instance_valid(desc_secondary_label) and desc_secondary_label.visible and not desc_secondary_label.text.strip_edges().is_empty()
	var flag_valid := is_instance_valid(flag_label) and flag_label.visible and flag_label.texture != null
	var items: Array[Dictionary] = []
	var reverse_order: bool = bool(data.identity_reverse_order) or bool(data.identity_position_bottom)
	if reverse_order:
		if flag_valid:
			items.append({"kind": "flag", "height": 16.0})
		if date_valid:
			items.append({"kind": "date", "height": maxf(14.0, desc_secondary_label.size.y)})
		if title_valid:
			items.append({"kind": "title", "height": maxf(1.0, title_label.size.y)})
	else:
		if title_valid:
			items.append({"kind": "title", "height": maxf(1.0, title_label.size.y)})
		if date_valid:
			items.append({"kind": "date", "height": maxf(14.0, desc_secondary_label.size.y)})
		if flag_valid:
			items.append({"kind": "flag", "height": 16.0})
	if items.is_empty():
		return
	var identity_layout: Dictionary = Global.get_card_identity_layout()
	var name_date_gap := float(identity_layout.get("name_date_gap", 1.0))
	var date_flag_gap := float(identity_layout.get("date_flag_gap", 1.0))
	var total_height := 0.0
	for item_index in range(items.size()):
		total_height += float(items[item_index].get("height", 0.0))
		if item_index < items.size() - 1:
			var current_kind := str(items[item_index].get("kind", ""))
			var next_kind := str(items[item_index + 1].get("kind", ""))
			var gap := date_flag_gap if (current_kind == "date" or next_kind == "date") and (current_kind == "flag" or next_kind == "flag") else name_date_gap
			total_height += gap
	var block_top := 56.0 if not is_enemy_card else CARD_SIZE.y - 54.0 - total_height
	block_top += data.identity_offset_y
	var cursor_y := block_top
	for item_index in range(items.size()):
		var item: Dictionary = items[item_index]
		var kind := str(item.get("kind", ""))
		var item_height := float(item.get("height", 0.0))
		match kind:
			"title":
				title_label.position = Vector2(-2.0 + data.identity_offset_x, cursor_y)
			"date":
				desc_secondary_label.position = Vector2(52.0 + data.birthday_offset_x, cursor_y)
			"flag":
				flag_label.position = Vector2(168.0 + data.flag_offset_x, cursor_y)
		cursor_y += item_height
		if item_index < items.size() - 1:
			var next_kind := str(items[item_index + 1].get("kind", ""))
			var gap := date_flag_gap if (kind == "date" or next_kind == "date") and (kind == "flag" or next_kind == "flag") else name_date_gap
			cursor_y += gap

func _battle_copy_uid() -> int:
	if has_meta("battle_copy_uid"):
		return maxi(0, int(get_meta("battle_copy_uid")))
	return 0

func _art_copy_uid() -> int:
	if has_meta("copy_uid"):
		return maxi(0, int(get_meta("copy_uid")))
	return 0

func _update_card_art() -> bool:
	if not is_instance_valid(art_texture_rect) or data == null:
		return false
	# v186: новый проход — запоминаем ПЕРВЫЙ отложенный путь (приоритет цепочки).
	_cover_pending_registered = false
	if Global.card_art_hidden:
		art_texture_rect.texture = CardDatabase.get_card_placeholder_texture(is_enemy_card)
		return is_instance_valid(art_texture_rect.texture)
	var show_death_art := is_dead_visual or is_forecast_dead_visual
	var team_variant := "death" if show_death_art else "level_%d" % clampi(progress_level, 1, 3)
	var team_path := str(team_override_images.get(team_variant, ""))
	var loaded_texture: Texture2D = null
	if not active_team_id.strip_edges().is_empty():
		var art_team_id := active_team_id
		var team_title := ""
		if has_meta("active_team_title"):
			team_title = str(get_meta("active_team_title"))
		var team_cover_path := CardDatabase.get_team_member_cover_path(source_data, team_variant, art_team_id, team_title)
		if not team_cover_path.is_empty():
			loaded_texture = _load_texture_from_path(team_cover_path)
		if not is_instance_valid(loaded_texture) and not team_path.strip_edges().is_empty():
			loaded_texture = _load_texture_from_path(team_path)
		if not is_instance_valid(loaded_texture):
			var fallback_variants: Array[String] = ["level_1", "level_2", "level_3", "death"]
			if show_death_art:
				fallback_variants = ["death", "level_3", "level_2", "level_1"]
			else:
				fallback_variants = [team_variant, "level_1", "level_2", "level_3", "death"]
			for fallback_variant in fallback_variants:
				var fallback_path := str(team_override_images.get(fallback_variant, "")).strip_edges()
				if fallback_path.is_empty() or fallback_path == team_path:
					continue
				loaded_texture = _load_texture_from_path(fallback_path)
				if is_instance_valid(loaded_texture):
					break
	if not is_instance_valid(loaded_texture) and show_death_art:
		var folder_death_cover := CardDatabase.get_card_death_cover_path(source_data)
		if not folder_death_cover.is_empty():
			loaded_texture = _load_texture_from_path(folder_death_cover)
		if not is_instance_valid(loaded_texture) and not data.death_image_path.is_empty():
			loaded_texture = _load_texture_from_path(data.death_image_path)
	if not is_instance_valid(loaded_texture):
		var standard_cover := CardDatabase.get_card_auto_cover_path(source_data, progress_level, not ignore_selected_cover, _art_copy_uid())
		if not standard_cover.is_empty():
			loaded_texture = _load_texture_from_path(standard_cover)
	if not is_instance_valid(loaded_texture) and not show_death_art:
		var folder_cover := CardDatabase.get_card_auto_cover_path(source_data, 1 if standard_level1_cover else progress_level, false if standard_level1_cover else not ignore_selected_cover, 0 if standard_level1_cover else _art_copy_uid())
		if not folder_cover.is_empty():
			loaded_texture = _load_texture_from_path(folder_cover)
	if not is_instance_valid(loaded_texture) and not data.image_path.is_empty():
		loaded_texture = _load_texture_from_path(data.image_path)
	if not _design_overrides_editor():
		var visual_style := Global.get_card_visual_style("enemy" if is_enemy_card else "player")
		var artwork_config: Dictionary = visual_style.get("elements", {}).get("artwork", {})
		var custom_path := str(artwork_config.get("image_path", ""))
		if not is_instance_valid(loaded_texture) and not custom_path.is_empty():
			loaded_texture = _load_texture_from_path(custom_path)
	art_texture_rect.texture = loaded_texture
	if _temporary_art_texture != null:
		art_texture_rect.texture = _temporary_art_texture
	return is_instance_valid(loaded_texture)

func push_temporary_art(texture: Texture2D) -> bool:
	if not is_instance_valid(art_texture_rect) or texture == null:
		return false
	if _temporary_art_texture == null:
		_temporary_art_base = art_texture_rect.texture
	_temporary_art_texture = texture
	art_texture_rect.texture = texture
	return true

func pop_temporary_art() -> void:
	if _temporary_art_texture == null:
		return
	_temporary_art_texture = null
	if is_instance_valid(art_texture_rect):
		art_texture_rect.texture = _temporary_art_base
	_temporary_art_base = null

# v186: отложенная регистрация обложки (первый путь прохода — приоритет).
func _register_pending_cover(cache_key: String, normalized_path: String, resolved_path: String, resolved_mtime: int) -> void:
	_pending_cover_cards[get_instance_id()] = {
		"card": self,
		"key": cache_key,
		"normalized": normalized_path,
		"resolved": resolved_path,
		"mtime": resolved_mtime,
		"ticks": Time.get_ticks_msec(),
	}

# Вызывается комнатой игрока из _process. Подставляет обложки, готовые в
# фоновом прогреве; если прогрев путь не покрыл — через 3 сек обычная
# синхронная загрузка, но не больше max_fallback_decodes за вызов.
static func flush_pending_covers(max_fallback_decodes: int = 2) -> int:
	if _pending_cover_cards.is_empty():
		return 0
	var fallback_left := max_fallback_decodes
	for id_value in _pending_cover_cards.keys():
		var entry: Dictionary = _pending_cover_cards[id_value]
		var card_value: Variant = entry.get("card")
		if not (card_value is Card) or not is_instance_valid(card_value):
			_pending_cover_cards.erase(id_value)
			continue
		var card := card_value as Card
		var warm: Texture2D = CardDatabase.get_warmup_cover_texture(str(entry["normalized"]), str(entry["resolved"]), int(entry["mtime"]))
		if warm != null:
			_texture_path_cache[str(entry["key"])] = warm
			_trim_texture_cache(_texture_path_cache)   # v188
			_pending_cover_cards.erase(id_value)
			card._update_card_art()
			continue
		if Time.get_ticks_msec() - int(entry["ticks"]) > 3000 and fallback_left > 0:
			fallback_left -= 1
			_pending_cover_cards.erase(id_value)
			card.defer_cover_decode = false
			card._update_card_art()
			card.defer_cover_decode = true
	return _pending_cover_cards.size()

func _load_texture_from_path(path: String) -> Texture2D:
	var normalized_path := path.strip_edges()
	if normalized_path.is_empty():
		return null
	if _unavailable_texture_path_cache.has(normalized_path):
		return null
	var resolved_path := normalized_path
	if normalized_path.begins_with("gamedata://"):
		resolved_path = Global.get_game_data_path(normalized_path.trim_prefix("gamedata://"))
	elif normalized_path.begins_with("user://"):
		var relative_user_path := normalized_path.trim_prefix("user://")
		var migrated_path := Global.get_game_data_path(relative_user_path)
		if FileAccess.file_exists(migrated_path):
			resolved_path = migrated_path
		else:
			resolved_path = ProjectSettings.globalize_path(normalized_path)
	elif normalized_path.begins_with("res://"):
		if FileAccess.file_exists(normalized_path):
			resolved_path = normalized_path
		else:
			var relocated_asset_path := Global.get_game_data_path(normalized_path.trim_prefix("res://"))
			if FileAccess.file_exists(relocated_asset_path):
				resolved_path = relocated_asset_path
			else:
				_unavailable_texture_path_cache[normalized_path] = true
				return null
	elif normalized_path.begins_with("uid://"):
		if ResourceLoader.exists(normalized_path):
			var loaded_uid_resource: Resource = ResourceLoader.load(normalized_path)
			var uid_texture := loaded_uid_resource as Texture2D
			if is_instance_valid(uid_texture):
				return uid_texture
		_unavailable_texture_path_cache[normalized_path] = true
		return null
	elif not normalized_path.is_absolute_path():
		var relative_res_path := "res://" + normalized_path.trim_prefix("/")
		if FileAccess.file_exists(relative_res_path):
			resolved_path = relative_res_path
		else:
			var relative_data_path := Global.get_game_data_path(normalized_path.trim_prefix("/"))
			if FileAccess.file_exists(relative_data_path):
				resolved_path = relative_data_path
			else:
				_unavailable_texture_path_cache[normalized_path] = true
				return null
	# v186: mtime через кэш CardDatabase (TTL 3 с) — минус stat на каждый запрос.
	var resolved_mtime := CardDatabase.cached_cover_mtime(resolved_path)
	var cache_key := resolved_path + "|" + str(resolved_mtime)
	if _texture_path_cache.has(cache_key):
		var cached_texture: Texture2D = _texture_path_cache[cache_key]
		if is_instance_valid(cached_texture):
			return cached_texture
	var shared_texture := CardDatabase.get_warmup_cover_texture(normalized_path, resolved_path, resolved_mtime)
	if shared_texture != null:
		_texture_path_cache[cache_key] = shared_texture
		_trim_texture_cache(_texture_path_cache)   # v188
		return shared_texture
	if resolved_mtime <= 0 and not FileAccess.file_exists(resolved_path):
		_unavailable_texture_path_cache[normalized_path] = true
		return null
	# Отложенная загрузка: не расшифровываем PNG в кадре создания плитки.
	if defer_cover_decode:
		if not _cover_pending_registered:
			_cover_pending_registered = true
			_register_pending_cover(cache_key, normalized_path, resolved_path, resolved_mtime)
		return null
	var file := FileAccess.open(resolved_path, FileAccess.READ)
	if file == null:
		_unavailable_texture_path_cache[normalized_path] = true
		return null
	var file_length := file.get_length()
	if file_length <= 0:
		file.close()
		_unavailable_texture_path_cache[normalized_path] = true
		return null
	var image_bytes: PackedByteArray = file.get_buffer(file_length)
	file.close()
	if image_bytes.is_empty():
		_unavailable_texture_path_cache[normalized_path] = true
		return null
	var image := Image.new()
	var image_error: Error = ERR_UNAVAILABLE
	match resolved_path.get_extension().to_lower():
		"png":
			image_error = image.load_png_from_buffer(image_bytes)
		"jpg", "jpeg":
			image_error = image.load_jpg_from_buffer(image_bytes)
		"webp":
			image_error = image.load_webp_from_buffer(image_bytes)
		"svg":
			image_error = image.load_svg_from_buffer(image_bytes)
		_:
			image_error = ERR_UNAVAILABLE
	if image_error == OK:
		if image.get_width() > 512 or image.get_height() > 768:
			image.generate_mipmaps()
		var created_texture := ImageTexture.create_from_image(image)
		_texture_path_cache[cache_key] = created_texture
		_trim_texture_cache(_texture_path_cache)   # v188
		CardDatabase.store_cover_texture_shared(normalized_path, resolved_path, resolved_mtime, created_texture)
		return created_texture
	_unavailable_texture_path_cache[normalized_path] = true
	return null

func set_team_effect(team_id: String, bonuses: Dictionary, cover_paths: Variant, update_art: bool = true) -> void:
	if data == null:
		return
	var next_team_id := team_id if not team_id.strip_edges().is_empty() else ""
	var next_bonuses: Dictionary = {}
	for stat_key in ["attack", "defense", "def_front", "def_top", "def_back"]:
		var bonus_value := maxi(0, int(bonuses.get(stat_key, 0))) if not next_team_id.is_empty() else 0
		if stat_key == "defense" and (not is_enemy_card or data.defense <= 0):
			bonus_value = 0
		elif stat_key in ["def_front", "def_top", "def_back"] and is_enemy_card:
			bonus_value = 0
		elif stat_key == "def_back" and data.def_back <= 0 and not data.card_traits.has(CardData.CardTrait.HAS_BACK_DEFENSE):
			bonus_value = 0
		next_bonuses[stat_key] = bonus_value
	for stat_key in next_bonuses:
		var previous_bonus := int(active_team_bonus_values.get(stat_key, 0))
		var next_bonus := int(next_bonuses[stat_key])
		var difference := next_bonus - previous_bonus
		if difference == 0:
			continue
		var old_stat := int(data.get(stat_key))
		var new_stat := maxi(0, old_stat + difference)
		var applied_difference := new_stat - old_stat
		data.set(stat_key, new_stat)
		match stat_key:
			"attack":
				current_attack = maxi(0, current_attack + applied_difference)
			"defense":
				current_defense = maxi(0, current_defense + applied_difference)
			"def_front":
				current_front = maxi(0, current_front + applied_difference)
			"def_top":
				current_top = maxi(0, current_top + applied_difference)
			"def_back":
				current_back = maxi(0, current_back + applied_difference)
	active_team_id = next_team_id
	active_team_bonus_values = next_bonuses
	var next_images: Dictionary = {}
	if not next_team_id.is_empty():
		if cover_paths is Dictionary:
			for variant_key in ["level_1", "level_2", "level_3", "death"]:
				var image_path := str(cover_paths.get(variant_key, "")).strip_edges()
				if not image_path.is_empty():
					next_images[variant_key] = image_path
		elif cover_paths is String and not str(cover_paths).strip_edges().is_empty():
			next_images["level_1"] = str(cover_paths)
	team_override_images = next_images
	if update_art:
		_update_card_art()
	update_stats()

# ---------------------------------------------------------------------------
# ПРОГНОЗ БОЯ
# ---------------------------------------------------------------------------
func set_battle_forecast(values: Dictionary, dirty_zones: Array, forecast_dead: bool = false) -> void:
	var sig := _dict_sig(values) + "#" + str(dirty_zones) + "#" + str(forecast_dead)
	var want_dead := forecast_dead and not is_dead_visual
	if battle_forecast_active and sig == _forecast_signature and is_forecast_dead_visual == want_dead:
		return
	_forecast_signature = sig
	battle_forecast_active = true
	battle_forecast_values = values.duplicate(true)
	battle_forecast_dirty_zones.clear()
	for zone_variant in dirty_zones:
		battle_forecast_dirty_zones.append(str(zone_variant))
	var death_state_changed := is_forecast_dead_visual != want_dead
	is_forecast_dead_visual = want_dead
	if death_state_changed:
		_update_card_art()
	_apply_battle_forecast_visuals()

func clear_battle_forecast() -> void:
	if not battle_forecast_active and not is_forecast_dead_visual and drag_preview_connected_zone == "":
		return
	battle_forecast_active = false
	battle_forecast_values.clear()
	battle_forecast_dirty_zones.clear()
	drag_preview_connected_zone = ""
	_forecast_signature = ""
	var death_state_changed := is_forecast_dead_visual
	is_forecast_dead_visual = false
	_apply_battle_forecast_visuals()
	if death_state_changed:
		_update_card_art()
	if not collection_battle_mods.is_empty():
		set_battle_forecast(_collection_mods_forecast_values(), [])

func set_collection_battle_mods(mods: Dictionary) -> void:
	var next_mods: Dictionary = mods.duplicate(true) if mods is Dictionary else {}
	var sig := _dict_sig(next_mods)
	if sig == _mods_signature and collection_mods_neutral == (not next_mods.is_empty()):
		return
	_mods_signature = sig
	collection_battle_mods = next_mods
	collection_mods_neutral = not collection_battle_mods.is_empty()
	if collection_battle_mods.is_empty():
		if battle_forecast_active:
			clear_battle_forecast()
		return
	_forecast_signature = ""
	set_battle_forecast(_collection_mods_forecast_values(), [])

func _collection_mods_forecast_values() -> Dictionary:
	var values := {}
	if data == null or is_enemy_card:
		return values
	var legacy_defense := maxi(0, int(collection_battle_mods.get("defense", 0)))
	var front_bonus := maxi(0, int(collection_battle_mods.get("defense_front", 0))) + legacy_defense
	var top_bonus := legacy_defense
	var back_bonus := maxi(0, int(collection_battle_mods.get("defense_back", 0))) + legacy_defense
	var attack_bonus := maxi(0, int(collection_battle_mods.get("attack", 0)))
	if int(data.def_front) > 0 and front_bonus > 0:
		values["front"] = int(data.def_front) + front_bonus
	if int(data.def_top) > 0 and top_bonus > 0:
		values["top"] = int(data.def_top) + top_bonus
	if int(data.def_back) > 0 and back_bonus > 0:
		values["back"] = int(data.def_back) + back_bonus
	if int(data.attack) > 0 and attack_bonus > 0:
		values["attack"] = int(data.attack) + attack_bonus
	return values

func _multi_attack_display() -> String:
	if data == null:
		return ""
	if data.card_traits.has(CardData.CardTrait.PENTA_ATTACK):
		return "5×"
	if data.card_traits.has(CardData.CardTrait.TRIPLE_ATTACK):
		return "3×"
	if data.card_traits.has(CardData.CardTrait.DOUBLE_ATTACK):
		return "2×"
	return ""

func _update_mult_badge() -> void:
	if not is_instance_valid(atk_label):
		return
	if mult_badge_lbl == null or not is_instance_valid(mult_badge_lbl):
		mult_badge_lbl = _lbl("", 15, Color(1.0, 0.62, 0.3))
		mult_badge_lbl.name = "CardAttackMult"
		mult_badge_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		mult_badge_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mult_badge_lbl.z_index = 6
		add_child(mult_badge_lbl)
	var badge_text := _multi_attack_display()
	_set_text(mult_badge_lbl, badge_text)
	_set_vis(mult_badge_lbl, not badge_text.is_empty())
	mult_badge_lbl.size = Vector2(atk_label.size.x, roundi(atk_label.size.y * 0.45))
	if is_enemy_card:
		mult_badge_lbl.position = atk_label.position + Vector2(0, -mult_badge_lbl.size.y - 2)
	else:
		mult_badge_lbl.position = atk_label.position + Vector2(0, atk_label.size.y + 2)

func set_drag_interaction_preview(zone: String) -> void:
	drag_preview_connected_zone = zone if zone in ["top", "front", "back"] else ""
	_apply_battle_forecast_visuals()

func _apply_battle_forecast_visuals() -> void:
	if is_instance_valid(atk_label):
		var attack_text := str(maxi(0, current_attack))
		if is_enraged or bool(get_meta("battle_monster_attack_boost", false)):
			attack_text += "x2"
		_set_text(atk_label, attack_text)
		_update_mult_badge()
		var a_fill := get_visual_theme_color("attack_background", Color(0.055, 0.060, 0.070))
		var a_frame := get_visual_theme_color("attack_frame", Color(0.88, 0.72, 0.38))
		var a_shape := _get_badge_shape_overlay(atk_label)
		if not is_instance_valid(a_shape) and _badge_overlay_enabled() and not _badge_shape_for(true).is_empty():
			_sync_badge_shape(atk_label, true, a_fill, a_frame)
		a_shape = _get_badge_shape_overlay(atk_label)
		if is_instance_valid(a_shape):
			_set_box(atk_label, "normal", _shared_empty_stylebox)
			a_shape.shape = _badge_shape_for(true)
			a_shape.badge_fill = a_fill
			a_shape.badge_border = a_frame
			a_shape.metal_mode = _metallic_mode_arg()
			a_shape.position = atk_label.position
			a_shape.size = atk_label.size
			a_shape.visible = atk_label.visible
			a_shape.queue_redraw()
		else:
			_set_box(atk_label, "normal", _metal_box(a_fill, a_frame, 2, 8, 3, true, _metallic_mode_arg()))
		_set_color(atk_label, "font_color", get_visual_theme_color("attack_text", Color(1.0, 0.93, 0.76)))
	if is_instance_valid(def_front_lbl):
		_update_defense_stat_label(def_front_lbl, current_front, "front", is_dirty_front)
	if is_instance_valid(def_top_lbl):
		_update_defense_stat_label(def_top_lbl, current_top, "top", is_dirty_top)
	if is_instance_valid(def_back_lbl):
		_update_defense_stat_label(def_back_lbl, current_back, "back", is_dirty_back)
	if is_instance_valid(def_hp_lbl):
		var hp_text := str(maxi(0, current_defense))
		_set_text(def_hp_lbl, hp_text)
		_apply_stat_number_appearance(def_hp_lbl, hp_text, "hp")
		var hp_fill := get_visual_theme_color("defense_background", Color(0.88, 0.72, 0.38))
		var hp_frame := get_visual_theme_color("defense_frame", Color(0.025, 0.025, 0.02))
		var forecast_hp_shape := _get_badge_shape_overlay(def_hp_lbl)
		if not is_instance_valid(forecast_hp_shape) and _badge_overlay_enabled() and not _badge_shape_for(false).is_empty():
			_sync_badge_shape(def_hp_lbl, false, hp_fill, hp_frame)
		forecast_hp_shape = _get_badge_shape_overlay(def_hp_lbl)
		if is_instance_valid(forecast_hp_shape):
			_set_box(def_hp_lbl, "normal", _shared_empty_stylebox)
			forecast_hp_shape.shape = _badge_shape_for(false)
			forecast_hp_shape.badge_fill = hp_fill
			forecast_hp_shape.badge_border = hp_frame
			forecast_hp_shape.metal_mode = _metallic_mode_arg()
			forecast_hp_shape.position = def_hp_lbl.position
			forecast_hp_shape.size = def_hp_lbl.size
			forecast_hp_shape.visible = def_hp_lbl.visible
			forecast_hp_shape.queue_redraw()
		else:
			_set_box(def_hp_lbl, "normal", _metal_box(hp_fill, hp_frame, 2, 8, 3, true, _metallic_mode_arg()))
		_set_color(def_hp_lbl, "font_color", get_visual_theme_color("defense_text", Color(0.96, 0.95, 0.91)))
		_set_color(def_hp_lbl, "font_outline_color", get_visual_theme_color("defense_text_outline", Color(0.025, 0.020, 0.014)))
		_set_const(def_hp_lbl, "outline_size", maxi(1, roundi(float(STAT_NUMBER_OUTLINE_SIZE) * _font_scale())))
	if drag_preview_connected_zone in ["top", "front", "back"]:
		_apply_defense_zone_visual(drag_preview_connected_zone, true, false)
	if not battle_forecast_active:
		_apply_monster_warning_visuals()
		return
	for zone in ["front", "top", "back"]:
		var label: Label = null
		var current_value := 0
		var actual_dirty := false
		match zone:
			"front":
				label = def_front_lbl
				current_value = current_front
				actual_dirty = is_dirty_front
			"top":
				label = def_top_lbl
				current_value = current_top
				actual_dirty = is_dirty_top
			"back":
				label = def_back_lbl
				current_value = current_back
				actual_dirty = is_dirty_back
		if is_instance_valid(label):
			var displayed_dirty := actual_dirty
			if battle_forecast_values.has(zone):
				displayed_dirty = battle_forecast_dirty_zones.has(zone)
			_set_dirty_defense_overlay(label, displayed_dirty)
			if battle_forecast_values.has(zone):
				var forecast_value: Variant = battle_forecast_values[zone]
				_set_text(label, str(forecast_value))
				if forecast_value is int or forecast_value is float:
					var projected := int(forecast_value)
					if _is_water_shield_visible_on_zone(zone):
						_set_color(label, "font_color", Color(0.53, 0.60, 0.65))
					elif projected > current_value:
						if not collection_mods_neutral:
							_set_color(label, "font_color", Color(0.22, 0.92, 0.34))
					elif projected < current_value:
						if not collection_mods_neutral:
							_set_color(label, "font_color", Color(0.95, 0.22, 0.22))
	if is_instance_valid(def_hp_lbl) and battle_forecast_values.has("hp"):
		var hp_forecast: Variant = battle_forecast_values["hp"]
		_set_text(def_hp_lbl, str(hp_forecast))
		if hp_forecast is int or hp_forecast is float:
			var projected_hp := int(hp_forecast)
			if projected_hp > current_defense:
				if not collection_mods_neutral:
					_set_color(def_hp_lbl, "font_color", Color(0.22, 0.92, 0.34))
			elif projected_hp < current_defense:
				if not collection_mods_neutral:
					_set_color(def_hp_lbl, "font_color", Color(0.95, 0.22, 0.22))
	if is_instance_valid(atk_label) and battle_forecast_values.has("attack"):
		var atk_forecast: Variant = battle_forecast_values["attack"]
		if atk_forecast is int or atk_forecast is float:
			var projected_atk := int(atk_forecast)
			var boosted := is_enraged or bool(get_meta("battle_monster_attack_boost", false))
			_set_text(atk_label, str(projected_atk) + ("x2" if boosted else ""))
			_update_mult_badge()
			if projected_atk > current_attack:
				if not collection_mods_neutral:
					_set_color(atk_label, "font_color", Color(0.22, 0.92, 0.34))
			elif projected_atk < current_attack:
				if not collection_mods_neutral:
					_set_color(atk_label, "font_color", Color(0.95, 0.22, 0.22))
	_apply_monster_warning_visuals()

func set_dead_visual() -> void:
	is_dead_visual = true
	is_forecast_dead_visual = false
	if not _update_card_art():
		modulate = Color(0.55, 0.55, 0.55, modulate.a)

func _rebuild_trait_labels() -> void:
	if not is_instance_valid(traits_box):
		return
	for child in traits_box.get_children():
		child.queue_free()
	var trait_values: Array = data.card_traits.duplicate()
	for hidden_trait in CardData.HIDDEN_PARAM_TRAITS:
		trait_values.erase(hidden_trait)
	for trait_value in trait_values:
		var trait_id := int(trait_value)
		var trait_label := _lbl(LocX.trait_short(trait_id), 10, Color(1, 0.9, 0.6))
		trait_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		var trait_style: Dictionary = {}
		if not _design_overrides_editor():
			var side_name := "enemy" if is_enemy_card else "player"
			var visual_style: Dictionary = Global.get_card_visual_style(side_name)
			trait_style = visual_style.get("elements", {}).get("traits", {})
		var trait_typography: Dictionary = Global.get_card_typography("traits", data)
		var trait_size := clampi(int(trait_typography.get("font_size", trait_style.get("font_size", 10))), 6, 36)
		_set_font_size(trait_label, trait_size)
		trait_label.set_meta("font_base", trait_size)
		_apply_card_text_contrast(trait_label, 3)
		var trait_font_path := str(trait_typography.get("font_path", ""))
		if trait_font_path.is_empty():
			trait_font_path = str(trait_style.get("font_path", ""))
		var trait_font: Font = Global.make_typography_font(trait_font_path, bool(trait_typography.get("bold", false)))
		if trait_font != null:
			trait_label.add_theme_font_override("font", trait_font)
		if enable_tooltips:
			trait_label.mouse_filter = Control.MOUSE_FILTER_STOP
			trait_label.mouse_entered.connect(func(): _on_trait_mouse_entered(trait_id))
			trait_label.mouse_exited.connect(_hide_trait_tooltip)
		else:
			trait_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		traits_box.add_child(trait_label)
	_layout_dirty = true
	if _display_size_target != Vector2.ZERO:
		set_display_size(_display_size_target, true)

func _apply_card_text_contrast(label: Label, outline_size: int = 3) -> void:
	if not is_instance_valid(label):
		return
	var text_color: Color = Color(0.025, 0.025, 0.028) if is_enemy_card else Color(1.0, 0.97, 0.87)
	var outline_color: Color = Color(0.98, 0.97, 0.91) if is_enemy_card else Color(0.018, 0.016, 0.014)
	_set_color(label, "font_color", text_color)
	_set_color(label, "font_outline_color", outline_color)
	_set_const(label, "outline_size", outline_size)
	_set_color(label, "font_shadow_color", Color(0.0, 0.0, 0.0, 0.48))
	_set_const(label, "shadow_offset_x", 1)
	_set_const(label, "shadow_offset_y", 1)

func _refresh_progress_ui() -> void:
	var level := clampi(progress_level, 1, 3)
	if not is_enemy_card and source_data != null:
		var progress: Dictionary
		if owns_fixed_level:
			if has_meta("copy_uid"):
				progress = Global.get_card_copy_progress(source_data, int(get_meta("copy_uid")))
			else:
				progress = {}
			level = clampi(progress_level, 1, 3)
		elif has_meta("copy_uid"):
			progress = Global.get_card_copy_progress(source_data, int(get_meta("copy_uid")))
			level = clampi(int(progress.get("level", 1)), 1, 3)
		elif has_meta("xp_copy_uid"):
			progress = Global.get_card_copy_progress(source_data, int(get_meta("xp_copy_uid")))
			level = clampi(int(progress.get("level", 1)), 1, 3)
		else:
			progress = Global.get_card_progress(source_data)
			level = clampi(int(progress.get("level", 1)), 1, 3)
		set_xp_fraction(float(progress.get("progress", 0.0)))
		if is_instance_valid(xp_bar):
			if level >= 3:
				xp_bar.tooltip_text = LocX.t("max_level_xp_d") % int(progress.get("xp", 0))
			else:
				xp_bar.tooltip_text = LocX.t("xp_d_d_d_to_the_next_level") % [int(progress.get("xp", 0)), int(progress.get("current_level_xp", 0)), int(progress.get("next_level_xp", 1))]
	var star_positions := [Vector2(82, 256), Vector2(94, 256), Vector2(106, 256)]
	if level == 2:
		star_positions[0] = Vector2(88, 256)
		star_positions[2] = Vector2(100, 256)
	var visible_indices: Array = []
	match level:
		1:
			visible_indices = [1]
		2:
			visible_indices = [0, 2]
		_:
			visible_indices = [0, 1, 2]
	for i in range(level_star_icons.size()):
		var star: TextureRect = level_star_icons[i]
		if star.position != star_positions[i]:
			star.position = star_positions[i]
		_set_vis(star, visible_indices.has(i) and not is_enemy_card and level_stars_enabled)
		star.tooltip_text = LocX.t("card_level_d_of_3") % level if enable_tooltips and not is_enemy_card else ""
	if is_instance_valid(xp_bar):
		_set_vis(xp_bar, not is_enemy_card)
		var track := get_visual_theme_color("xp_track", Color(0.06, 0.06, 0.07))
		if xp_bar is ColorRect and (xp_bar as ColorRect).color != track:
			(xp_bar as ColorRect).color = track
	if is_instance_valid(xp_bar_fill):
		var fillc := get_visual_theme_color("xp_fill", Color(0.88, 0.72, 0.38))
		if xp_bar_fill.color != fillc:
			xp_bar_fill.color = fillc
	_refresh_effects_panel()

func _ready() -> void:
	# v186: карты противника не получают опыт/баланс — сигналы им не нужны.
	if not is_enemy_card:
		if not Global.card_progress_changed.is_connected(_on_card_progress_changed):
			Global.card_progress_changed.connect(_on_card_progress_changed)
		if not Global.game_balance_changed.is_connected(_on_game_balance_changed):
			Global.game_balance_changed.connect(_on_game_balance_changed)
	if not Global.card_visual_styles_changed.is_connected(_on_card_visual_styles_changed):
		Global.card_visual_styles_changed.connect(_on_card_visual_styles_changed)
	if not Global.card_effect_layout_changed.is_connected(_on_card_effect_layout_changed):
		Global.card_effect_layout_changed.connect(_on_card_effect_layout_changed)
	if not Global.card_art_hidden_changed.is_connected(_on_card_art_hidden_changed):
		Global.card_art_hidden_changed.connect(_on_card_art_hidden_changed)
	set_process_input(false)
	if not is_enemy_card and source_data != null and not owns_fixed_level:
		var saved_progress: Dictionary = Global.get_card_progress(source_data)
		var saved_level := int(saved_progress.get("level", 1))
		if saved_level != progress_level:
			_apply_level_data(saved_level, true)
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	gui_input.connect(_on_gui_input)
	click_timer = Timer.new()
	click_timer.wait_time = 0.4
	click_timer.one_shot = true
	click_timer.timeout.connect(func(): click_count = 0)
	add_child(click_timer)

func _get_card_owning_hovered_control() -> Card:
	if not is_inside_tree():
		return null
	var hovered_control := get_viewport().gui_get_hovered_control()
	var current_node: Node = hovered_control
	while is_instance_valid(current_node):
		if current_node is Card:
			return current_node as Card
		current_node = current_node.get_parent()
	return null

func _process(_delta: float) -> void:
	if not has_meta("battle_water_shield_target_zones") and not has_meta("battle_heal_target_zones") and _target_hover_zone == "" and not has_meta("battle_water_shield_drag_hover_zone") and _drag_highlight_zones.is_empty():
		return
	var hovered_card := _get_card_owning_hovered_control()
	var pointer_owned_by_other_card := is_instance_valid(hovered_card) and hovered_card != self
	var targeting_zones: Array = []
	var water_targeting := has_meta("battle_water_shield_target_zones")
	if water_targeting:
		targeting_zones = get_meta("battle_water_shield_target_zones", [])
	elif has_meta("battle_heal_target_zones"):
		targeting_zones = get_meta("battle_heal_target_zones", [])
	if water_targeting or has_meta("battle_heal_target_zones"):
		var hovered := ""
		if not pointer_owned_by_other_card and get_global_rect().has_point(get_global_mouse_position()):
			hovered = _get_def_zone_at(get_local_mouse_position(), not water_targeting)
		if not targeting_zones.has(hovered):
			hovered = ""
		if water_targeting:
			if hovered.is_empty():
				if has_meta("battle_water_shield_target_hover_zone"):
					remove_meta("battle_water_shield_target_hover_zone")
			else:
				set_meta("battle_water_shield_target_hover_zone", hovered)
		if hovered != _target_hover_zone:
			var previous_hover := _target_hover_zone
			_target_hover_zone = hovered
			if previous_hover != "":
				set_def_hover_highlight(previous_hover, false)
			if _target_hover_zone != "":
				set_def_hover_highlight(_target_hover_zone, true)
	elif _target_hover_zone != "":
		if has_meta("battle_water_shield_target_hover_zone"):
			remove_meta("battle_water_shield_target_hover_zone")
		set_def_hover_highlight(_target_hover_zone, false)
		_target_hover_zone = ""
	var pointer_inside_this_card := get_global_rect().has_point(get_global_mouse_position())
	if (has_meta("battle_water_shield_drag_hover_zone") or not _drag_highlight_zones.is_empty()) and (pointer_owned_by_other_card or not pointer_inside_this_card):
		_clear_drag_highlights()

func _get_def_zone_at(pos: Vector2, include_margin: bool = true) -> String:
	var hit_margin := 12.0 if include_margin else 0.0
	if is_instance_valid(def_top_lbl) and Rect2(def_top_lbl.position, def_top_lbl.size).grow(hit_margin).has_point(pos):
		return "top"
	if is_instance_valid(def_front_lbl) and Rect2(def_front_lbl.position, def_front_lbl.size).grow(hit_margin).has_point(pos):
		return "front"
	if is_instance_valid(def_back_lbl) and Rect2(def_back_lbl.position, def_back_lbl.size).grow(hit_margin).has_point(pos):
		return "back"
	return ""

func _is_global_mouse_over_enemy_hp() -> bool:
	if is_instance_valid(def_hp_lbl):
		return def_hp_lbl.get_global_rect().grow(14.0).has_point(get_global_mouse_position())
	var fallback_rect := Rect2(global_position + Vector2(CARD_SIZE.x - 50.0, CARD_SIZE.y - 50.0), Vector2(40.0, 40.0))
	return fallback_rect.grow(14.0).has_point(get_global_mouse_position())

func _get_standard_card_frame_colors() -> Dictionary:
	if is_enemy_card:
		return {"fill": Color(0.075, 0.078, 0.085), "border": Color(0.62, 0.63, 0.66)}
	var design := _design_dict()
	return {"fill": design.get("frame_fill", Color(0.94, 0.94, 0.95)), "border": design.get("frame_border", Color(0.48, 0.49, 0.52))}

func _zone_can_be_healed(zone: String, allow_connected: bool = false) -> bool:
	if zone == "":
		return false
	if is_overhealed:
		return false
	if is_zone_being_healed(zone):
		return false
	if zone in ["top", "front", "back"] and data != null and is_inside_tree():
		var battle_node: Node = get_tree().current_scene
		if battle_node != null and "heal_source_card" in battle_node and is_instance_valid(battle_node.heal_source_card):
			var perk_healer: Card = battle_node.heal_source_card as Card
			if perk_healer != null and not perk_healer.is_enemy_card and int(data.get("def_" + zone)) > 0 and battle_node.has_method("_healer_heals_all_zones") and bool(battle_node.call("_healer_heals_all_zones", perk_healer)):
				return true
	match zone:
		"top":
			return (current_top > 0 or (data != null and int(data.def_top) > 0)) and (allow_connected or not connections.has("top"))
		"front":
			return (current_front > 0 or (data != null and int(data.def_front) > 0)) and (allow_connected or not connections.has("front"))
		"back":
			return (current_back > 0 or (data != null and int(data.def_back) > 0)) and (allow_connected or not connections.has("back"))
	return false

func is_zone_being_healed(zone: String) -> bool:
	if not is_inside_tree():
		return false
	var tree := get_tree()
	if tree == null or tree.current_scene == null:
		return false
	var battle = tree.current_scene
	if not ("heal_connections" in battle):
		return false
	for conn in battle.heal_connections:
		if conn["target"] == self and conn["type"] == zone:
			return true
	return false

func _is_zone_marked_by_heal(zone: String) -> bool:
	return is_zone_being_healed(zone)

func _is_water_shield_visible_on_zone(zone: String) -> bool:
	if (zone == "front" and is_water_shield_front) or (zone == "back" and is_water_shield_back):
		return true
	var heal_shield_zones: Array = get_meta("battle_heal_shield_zones", []) if has_meta("battle_heal_shield_zones") else []
	return heal_shield_zones.has(zone)

func _apply_defense_zone_visual(zone: String, force_connected: bool, green_number: bool) -> void:
	var lbl: Label = null
	match zone:
		"top":
			lbl = def_top_lbl
		"front":
			lbl = def_front_lbl
		"back":
			lbl = def_back_lbl
	if not is_instance_valid(lbl):
		return
	var connected := connections.has(zone) or force_connected
	var state_prefix := "connected_defense_" if connected else "defense_"
	var default_fill := Color(0.88, 0.72, 0.38) if connected else Color(0.96, 0.95, 0.91)
	var default_text := Color(0.96, 0.95, 0.91) if connected and not is_enemy_card else (Color(0.025, 0.025, 0.02) if is_enemy_card else Color(0.88, 0.65, 0.22))
	var default_border := Color(0.96, 0.95, 0.91) if connected else Color(0.88, 0.72, 0.38)
	var badge_fill := get_visual_theme_color(state_prefix + "background", default_fill)
	var badge_border := get_visual_theme_color(state_prefix + "frame", default_border)
	var final_text := get_visual_theme_color(state_prefix + "text", default_text)
	var wet_zone := _is_water_shield_visible_on_zone(zone)
	if has_meta("battle_water_shield_drag_hover_zone") and str(get_meta("battle_water_shield_drag_hover_zone")) == zone:
		wet_zone = true
	if has_meta("battle_water_shield_target_hover_zone") and str(get_meta("battle_water_shield_target_hover_zone")) == zone:
		wet_zone = true
	if wet_zone:
		var heal_shield_zones: Array = get_meta("battle_heal_shield_zones", []) if has_meta("battle_heal_shield_zones") else []
		final_text = Color(0.44, 0.72, 0.50) if heal_shield_zones.has(zone) else Color(0.53, 0.60, 0.65)
	var monster_warning_zones: Array = get_meta("battle_monster_warning_zones", []) if has_meta("battle_monster_warning_zones") else []
	if monster_warning_zones.has(zone):
		badge_fill = Color(0.30, 0.035, 0.025, 0.98)
		badge_border = Color(1.0, 0.18, 0.12, 1.0)
		final_text = Color(1.0, 0.20, 0.16, 1.0)
	var shape_overlay := _get_badge_shape_overlay(lbl)
	if is_instance_valid(shape_overlay):
		_set_box(lbl, "normal", _shared_empty_stylebox)
		shape_overlay.shape = _badge_shape_for(false)
		shape_overlay.badge_fill = badge_fill
		shape_overlay.badge_border = badge_border
		shape_overlay.metal_mode = _metallic_mode_arg()
		shape_overlay.position = lbl.position
		shape_overlay.size = lbl.size
		shape_overlay.visible = lbl.visible
		shape_overlay.queue_redraw()
	else:
		_set_box(lbl, "normal", _metal_box(badge_fill, badge_border, 2, 8, 3, true, _metallic_mode_arg()))
	_set_water_shield_overlay(lbl, wet_zone)
	_set_color(lbl, "font_color", Color(0.4, 1.0, 0.4) if green_number and not wet_zone and not monster_warning_zones.has(zone) else final_text)
	_set_color(lbl, "font_outline_color", get_visual_theme_color(state_prefix + "text_outline", Color(0.025, 0.020, 0.014)))
	_set_const(lbl, "outline_size", maxi(1, roundi(float(STAT_NUMBER_OUTLINE_SIZE) * _font_scale())))

func set_def_highlight(zone: String, on: bool) -> void:
	var marked_zones: Array = get_meta("battle_heal_target_zones", []) if has_meta("battle_heal_target_zones") else []
	var green_number := on or _is_zone_marked_by_heal(zone) or marked_zones.has(zone)
	_apply_defense_zone_visual(zone, _target_hover_zone == zone, green_number)

func set_def_hover_highlight(zone: String, on: bool) -> void:
	var marked_zones: Array = get_meta("battle_heal_target_zones", []) if has_meta("battle_heal_target_zones") else []
	var water_targets: Array = get_meta("battle_water_shield_target_zones", []) if has_meta("battle_water_shield_target_zones") else []
	var green_number := (marked_zones.has(zone) and not on) or _is_zone_marked_by_heal(zone) or (water_targets.has(zone) and on)
	_apply_defense_zone_visual(zone, on, green_number)

func _clear_drag_highlights() -> void:
	if has_meta("battle_water_shield_target_hover_zone"):
		remove_meta("battle_water_shield_target_hover_zone")
	if has_meta("battle_water_shield_drag_hover_zone"):
		var shield_zone := str(get_meta("battle_water_shield_drag_hover_zone"))
		remove_meta("battle_water_shield_drag_hover_zone")
		if shield_zone in ["front", "back"]:
			_apply_defense_zone_visual(shield_zone, false, false)
	for zone in _drag_highlight_zones:
		set_def_highlight(zone, false)
	_drag_highlight_zones.clear()

func _set_drag_zone_highlight(zone: String, on: bool) -> void:
	if on:
		if _drag_highlight_zones.has(zone):
			return
		_clear_drag_highlights()
		_drag_highlight_zones.append(zone)
	else:
		if not _drag_highlight_zones.has(zone):
			return
		_drag_highlight_zones.erase(zone)
		set_def_highlight(zone, on)

func _set_water_shield_drag_preview(zone: String, on: bool) -> void:
	if on:
		set_meta("battle_water_shield_drag_hover_zone", zone)
	else:
		if has_meta("battle_water_shield_drag_hover_zone"):
			remove_meta("battle_water_shield_drag_hover_zone")
	if zone in ["front", "back"]:
		_apply_defense_zone_visual(zone, false, false)

func has_clean_defense() -> bool:
	if not is_enemy_card and stun_turns > 0:
		return false
	if current_top > 0 and not is_dirty_top and not connections.has("top"):
		return true
	if current_front > 0 and not is_dirty_front and not connections.has("front"):
		return true
	if current_back > 0 and not is_dirty_back and not connections.has("back"):
		return true
	return false

func can_add_connection() -> bool:
	if not is_enemy_card and stun_turns > 0:
		return false
	var battle = get_tree().current_scene
	if battle and battle.has_method("_has_active_heal"):
		if battle._has_active_heal(self):
			return false
	var max_conns := 1
	if data.card_traits.has(CardData.CardTrait.BLOCK_3):
		max_conns = maxi(1, roundi(Global.get_combat_balance("block_3_connections", 3.0)))
	elif data.card_traits.has(CardData.CardTrait.BLOCK_2):
		max_conns = maxi(1, roundi(Global.get_combat_balance("block_2_connections", 2.0)))
	if data.card_traits.has(CardData.CardTrait.STAN_ALL):
		max_conns = maxi(max_conns, maxi(1, roundi(Global.get_combat_balance("stan_all_connections", 3.0))))
	return connections.size() < max_conns

func set_status(_text: String, _color: Color) -> void:
	update_stats()

func _refresh_effects_panel() -> void:
	if not is_instance_valid(effects_background) or not is_instance_valid(effects_row):
		return
	var show_gold_price := display_price and not is_on_board and price_element_enabled and not hide_price_and_energy
	var has_effect := (
		(is_instance_valid(target_icon) and target_icon.visible)
		or (is_instance_valid(stun_icon) and stun_icon.visible)
		or (is_instance_valid(rage_icon) and rage_icon.visible)
		or (is_instance_valid(chain_icon) and chain_icon.visible)
		or bool(get_meta("battle_tongue_effect", false))
	)
	var show_effects := has_effect and not display_price
	_set_vis(effects_background, show_gold_price and price_panel_background_enabled)
	_set_vis(effects_row, show_effects)
	if is_instance_valid(price_label):
		_set_text(price_label, "⚡%d  %dG" % [data.cost, data.price] if data != null else "")
		_set_vis(price_label, show_gold_price)
	if is_instance_valid(cost_label):
		_set_vis(cost_label, cost_element_enabled and not is_enemy_card and not display_price and not is_on_board and not hide_price_and_energy)
		if data != null:
			_set_text(cost_label, str(data.cost))

func update_defense_label() -> void:
	if is_instance_valid(active_defense_label):
		active_defense_label.hide()
	update_stats()

func clear_normal_connections() -> void:
	var locked = {}
	for k in auto_locked:
		if connections.has(k) and auto_locked[k]:
			locked[k] = connections[k]
	connections.clear()
	for k in locked:
		connections[k] = locked[k]
	update_defense_label()

func kill_all_tweens() -> void:
	if _tween and _tween.is_valid():
		_tween.kill()
	if hand_tween and hand_tween.is_valid():
		hand_tween.kill()

func play_card_sfx(event: String, fallback_key: String = "", volume_db: float = 0.0) -> void:
	var base_path = ""
	match event:
		"attack":
			base_path = data.custom_attack_sound
		"hit":
			base_path = data.custom_hit_sound
		"death":
			base_path = data.custom_death_sound
		"play":
			base_path = data.custom_play_sound
		"select":
			base_path = data.custom_select_sound
	if base_path != "":
		var variants = get_card_sfx_variants(base_path)
		if not variants.is_empty():
			var chosen: String = variants.pick_random()
			if variants.size() > 1 and str(_last_card_sfx_paths.get(event, "")) == chosen:
				var alternatives: Array = variants.duplicate()
				alternatives.erase(chosen)
				chosen = alternatives.pick_random()
			_last_card_sfx_paths[event] = chosen
			AudioManager.play_sfx_path_at(chosen, global_position, volume_db)
			return
	if fallback_key != "":
		AudioManager.play_sfx_at(fallback_key, global_position, volume_db)

func get_card_sfx_variants(base_path: String) -> Array:
	# v188: статический кэш по базовому пути — на каждый play_card_sfx заново шли ResourceLoader.exists ×10.
	# Пустой результат (пути нет) не кэшируется. Новые файлы вариантов «_1»–«_9» подхватятся после перезапуска.
	if _sfx_variants_cache.has(base_path):
		var cached_variants: Array = _sfx_variants_cache[base_path]
		return cached_variants
	var paths: Array = []
	if base_path == "" or not ResourceLoader.exists(base_path):
		return paths
	paths.append(base_path)
	var base = base_path.get_basename()
	var ext = base_path.get_extension()
	for i in range(1, 10):
		var v = base + "_" + str(i) + "." + ext
		if ResourceLoader.exists(v):
			paths.append(v)
	_sfx_variants_cache[base_path] = paths
	return paths

func get_card_sfx_length(event: String, fallback_key: String = "") -> float:
	var base_path = ""
	match event:
		"attack":
			base_path = data.custom_attack_sound
		"hit":
			base_path = data.custom_hit_sound
		"death":
			base_path = data.custom_death_sound
		"play":
			base_path = data.custom_play_sound
		"select":
			base_path = data.custom_select_sound
	if base_path != "" and ResourceLoader.exists(base_path):
		# v188: длина звука кэшируется по пути (load + get_length шли на каждый запрос анимации атаки).
		if _sfx_length_cache.has(base_path):
			return float(_sfx_length_cache[base_path])
		var stream = load(base_path)
		if stream:
			var stream_length: float = stream.get_length()
			_sfx_length_cache[base_path] = stream_length
			return stream_length
	elif fallback_key != "":
		return AudioManager.get_sfx_length(fallback_key)
	return 0.2

# ---------------------------------------------------------------------------
# ПОСТРОЕНИЕ ДЕРЕВА КАРТЫ
# ---------------------------------------------------------------------------
func _build() -> void:
	custom_minimum_size = CARD_SIZE
	size = CARD_SIZE
	pivot_offset = CARD_SIZE * 0.5
	mouse_filter = Control.MOUSE_FILTER_STOP
	var stat_font = Loc.get_custom_font("ITC-Eras.otf")
	var bg := Panel.new()
	card_background = bg
	bg.name = "CardBackground"
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var standard_frame: Dictionary = _get_standard_card_frame_colors()
	bg.add_theme_stylebox_override("panel", _metal_box(standard_frame.fill, standard_frame.border, 3, 14, 5, _metallic_mode_arg() != 0, _metallic_mode_arg(), _metallic_shine_boost()))
	add_child(bg)
	var image_mask := Panel.new()
	image_mask.name = "CardArtworkMask"
	var mask_style := StyleBoxFlat.new()
	mask_style.set_corner_radius_all(12)
	image_mask.add_theme_stylebox_override("panel", mask_style)
	image_mask.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	image_mask.clip_children = CanvasItem.CLIP_CHILDREN_DISABLED if ghost_mode else CanvasItem.CLIP_CHILDREN_AND_DRAW   # v196: у призрака clip-маска арта выключена
	image_mask.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art_texture_rect = TextureRect.new()
	art_texture_rect.name = "CardArtwork"
	art_texture_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	art_texture_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art_texture_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art_texture_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	art_texture_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	image_mask.add_child(art_texture_rect)
	add_child(image_mask)
	_update_card_art()
	_update_metallic_gleam()
	aura = Panel.new()
	aura.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	aura.offset_left = -3
	aura.offset_top = -3
	aura.offset_right = 3
	aura.offset_bottom = 3
	var aura_style := StyleBoxFlat.new()
	aura_style.bg_color = Color(0, 0, 0, 0)
	aura_style.set_corner_radius_all(16)
	aura_style.set_border_width_all(3)
	aura.add_theme_stylebox_override("panel", aura_style)
	aura.mouse_filter = Control.MOUSE_FILTER_IGNORE
	aura.hide()
	aura.modulate.a = 0.0
	add_child(aura)
	rarity_frame = Panel.new()
	rarity_frame.name = "RarityFrame"
	rarity_frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rarity_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rarity_frame.hide()
	add_child(rarity_frame)
	var rarity_border_color := Color(0.0, 0.0, 0.0, 0.0)
	match clampi(data.rarity, 0, 2):
		1:
			rarity_border_color = Color(0.80, 0.84, 0.92)
		2:
			rarity_border_color = Color(0.92, 0.76, 0.36)
	if rarity_border_color.a > 0.0:
		var rarity_style := StyleBoxFlat.new()
		rarity_style.bg_color = Color(0.0, 0.0, 0.0, 0.0)
		rarity_style.border_color = rarity_border_color
		rarity_style.set_border_width_all(2)
		rarity_style.set_corner_radius_all(11)
		rarity_frame.add_theme_stylebox_override("panel", rarity_style)
		rarity_frame.show()
	title_label = _lbl(Loc.get_text(data.title), 18, Color.WHITE)
	title_label.name = "CardTitle"
	title_label.position = Vector2(10, 56)
	title_label.size = Vector2(180, 56)
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	title_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_label.max_lines_visible = 8
	title_label.clip_text = false
	title_label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	title_label.add_theme_font_size_override("font_size", 15)
	title_label.set_meta("font_base", 15)
	title_label.add_theme_color_override("font_color", get_visual_theme_color("card_text", Color(1.0, 0.91, 0.66) if not is_enemy_card else Color(0.025, 0.025, 0.028)))
	title_label.add_theme_color_override("font_outline_color", get_visual_theme_color("card_text_outline", Color(0.018, 0.016, 0.014) if not is_enemy_card else Color(0.98, 0.97, 0.91)))
	title_label.add_theme_constant_override("outline_size", 4)
	add_child(title_label)
	effects_background = Panel.new()
	effects_background.name = "CardEffectsPriceSlot"
	effects_background.position = Vector2(54, 7)
	effects_background.size = Vector2(92, 26)
	effects_background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var top_slot_style := StyleBoxFlat.new()
	top_slot_style.bg_color = Color(0.025, 0.025, 0.025, 0.84) if not is_enemy_card else Color(0.96, 0.95, 0.91, 0.94)
	top_slot_style.border_color = Color(0.88, 0.72, 0.38)
	top_slot_style.set_border_width_all(1)
	top_slot_style.set_corner_radius_all(4)
	effects_background.add_theme_stylebox_override("panel", top_slot_style)
	add_child(effects_background)
	effects_row = HBoxContainer.new()
	effects_row.name = "CardStatusEffects"
	effects_row.set_anchors_preset(Control.PRESET_TOP_LEFT)
	effects_row.position = effects_background.position
	effects_row.size = effects_background.size
	effects_row.add_theme_constant_override("separation", 1)
	effects_row.alignment = BoxContainer.ALIGNMENT_CENTER
	effects_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	effects_row.hide()
	stun_shade = ColorRect.new()
	stun_shade.name = "CardStunShade"
	stun_shade.color = Color(0.03, 0.04, 0.09, 0.52)
	stun_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stun_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stun_shade.z_index = 0
	stun_shade.hide()
	add_child(stun_shade)
	add_child(effects_row)
	target_icon = _make_card_icon("target.svg", LocX.t("the_card_is_marked_as_a_stun_target"))
	target_icon.name = "CardTargetIcon"
	target_icon.custom_minimum_size = Vector2(17, 17)
	target_icon.size = Vector2(17, 17)
	target_icon.hide()
	effects_row.add_child(target_icon)
	stun_icon = _make_card_icon("stun.svg", LocX.t("stun_the_card_cannot_act"))
	stun_icon.name = "CardStunIcon"
	stun_icon.custom_minimum_size = Vector2(17, 17)
	stun_icon.size = Vector2(17, 17)
	stun_icon.hide()
	effects_row.add_child(stun_icon)
	rage_icon = _make_card_icon("rage_bull.png", LocX.t("rage_the_card_s_attack_is_boosted"))
	rage_icon.name = "CardRageIcon"
	rage_icon.custom_minimum_size = Vector2(17, 17)
	rage_icon.size = Vector2(17, 17)
	rage_icon.hide()
	effects_row.add_child(rage_icon)
	chain_icon = _make_card_icon("chain.svg", LocX.t("auto_target_the_card_is_linked_by_the_auto_target_perk"))
	chain_icon.name = "CardChainIcon"
	chain_icon.modulate = Color(0.025, 0.025, 0.03)
	chain_icon.custom_minimum_size = Vector2(17, 17)
	chain_icon.size = Vector2(17, 17)
	chain_icon.hide()
	effects_row.add_child(chain_icon)
	price_label = _lbl("", 11, Color(0.88, 0.72, 0.38) if not is_enemy_card else Color(0.025, 0.025, 0.025))
	price_label.name = "CardPrice"
	price_label.position = Vector2(54, 7)
	price_label.size = Vector2(92, 26)
	price_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	price_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	price_label.hide()
	add_child(price_label)
	var legacy_lines := Loc.get_text(data.description).split("\n", false)
	var short_text := Loc.get_text(data.short_description) if not data.short_description.strip_edges().is_empty() else (legacy_lines[0] if not legacy_lines.is_empty() else "")
	var birthday_text := Loc.get_text(data.birthday) if not data.birthday.strip_edges().is_empty() else (legacy_lines[1] if legacy_lines.size() > 1 else "")
	desc_label = _lbl(short_text, 14, Color(1.0, 0.9, 0.6))
	desc_label.name = "CardDescription"
	desc_label.position = Vector2(18, 193)
	desc_label.size = Vector2(164, 20)
	desc_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	desc_label.max_lines_visible = 1
	desc_label.clip_text = false
	desc_label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	desc_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	desc_label.add_theme_font_size_override("font_size", 14)
	desc_label.set_meta("font_base", 14)
	desc_label.add_theme_color_override("font_color", Color(1.0, 0.9, 0.6))
	desc_label.tooltip_text = Loc.get_text(data.description) if enable_tooltips else ""
	desc_label.text = ""
	desc_label.visible = false
	add_child(desc_label)
	desc_secondary_label = _lbl(birthday_text, 8, Color.WHITE)
	desc_secondary_label.name = "CardDescriptionSecondary"
	desc_secondary_label.position = Vector2(52, 76)
	desc_secondary_label.size = Vector2(138, 14)
	desc_secondary_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	desc_secondary_label.clip_text = false
	desc_secondary_label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	desc_secondary_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	desc_secondary_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	desc_secondary_label.add_theme_font_size_override("font_size", 10)
	desc_secondary_label.set_meta("font_base", 10)
	desc_secondary_label.add_theme_color_override("font_color", Color(1.0, 0.91, 0.66) if not is_enemy_card else Color(0.025, 0.025, 0.028))
	desc_secondary_label.add_theme_color_override("font_outline_color", Color(0.018, 0.016, 0.014) if not is_enemy_card else Color(0.98, 0.97, 0.91))
	desc_secondary_label.add_theme_constant_override("outline_size", 3)
	desc_secondary_label.visible = not birthday_text.is_empty()
	add_child(desc_secondary_label)
	flag_label = TextureRect.new()
	flag_label.name = "CardFlag"
	flag_label.position = Vector2(168, 110)
	flag_label.size = Vector2(22, 15)
	flag_label.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	flag_label.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	flag_label.texture = _get_card_flag_texture(str(data.flag))
	flag_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flag_label.z_index = 0
	flag_label.custom_minimum_size = Vector2(24, 16)
	flag_label.visible = flag_label.texture != null
	add_child(flag_label)
	active_defense_label = _lbl("", 22, Color.GOLD)
	active_defense_label.name = "CardActiveDefense"
	active_defense_label.hide()
	add_child(active_defense_label)
	traits_box = VBoxContainer.new()
	traits_box.name = "CardTraits"
	traits_box.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	traits_box.offset_left = 6
	traits_box.offset_right = 56
	traits_box.offset_top = 38
	traits_box.offset_bottom = 126
	traits_box.add_theme_constant_override("separation", 3)
	traits_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(traits_box)
	_rebuild_trait_labels()
	status_box = VBoxContainer.new()
	status_box.name = "CardStatuses"
	status_box.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	status_box.offset_left = 20
	status_box.offset_right = 180
	status_box.offset_top = 186
	status_box.offset_bottom = 266
	status_box.alignment = BoxContainer.ALIGNMENT_END
	status_box.add_theme_constant_override("separation", 1)
	status_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	status_box.visible = false
	add_child(status_box)
	if data.defense == 0:
		atk_label = _lbl(str(current_attack), 22, Color(1, 0.9, 0.4))
		atk_label.name = "CardAttack"
		atk_label.position = Vector2(CARD_SIZE.x - 50, 10)
		atk_label.size = Vector2(40, 40)
		if stat_font:
			atk_label.add_theme_font_override("font", stat_font)
		var atk_style := StyleBoxFlat.new()
		atk_style.bg_color = Color(0.5, 0.2, 0.1, 0.9)
		atk_style.set_corner_radius_all(25)
		atk_label.add_theme_stylebox_override("normal", atk_style)
		add_child(atk_label)
		cost_label = _lbl(str(data.cost), 18, Color(0.90, 0.95, 1.0))
		cost_label.name = "CardCost"
		cost_label.position = Vector2(78, 7)
		cost_label.size = Vector2(44, 24)
		cost_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cost_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		if stat_font:
			cost_label.add_theme_font_override("font", stat_font)
		cost_label.add_theme_stylebox_override("normal", _shared_empty_stylebox)
		add_child(cost_label)
		def_top_lbl = _lbl(str(current_top), 18, Color.WHITE)
		def_top_lbl.name = "CardDefenseTop"
		def_top_lbl.position = Vector2(10, 10)
		def_top_lbl.size = Vector2(35, 35)
		if stat_font:
			def_top_lbl.add_theme_font_override("font", stat_font)
		var t_style := StyleBoxFlat.new()
		t_style.set_corner_radius_all(17)
		def_top_lbl.add_theme_stylebox_override("normal", t_style)
		add_child(def_top_lbl)
		def_front_lbl = _lbl(str(current_front), 18, Color.WHITE)
		def_front_lbl.name = "CardDefenseFront"
		def_front_lbl.position = Vector2(10, CARD_SIZE.y - 50)
		def_front_lbl.size = Vector2(35, 35)
		if stat_font:
			def_front_lbl.add_theme_font_override("font", stat_font)
		var f_style := StyleBoxFlat.new()
		f_style.set_corner_radius_all(17)
		def_front_lbl.add_theme_stylebox_override("normal", f_style)
		add_child(def_front_lbl)
		if data.def_back > 0 or data.card_traits.has(CardData.CardTrait.HAS_BACK_DEFENSE):
			def_back_lbl = _lbl(str(current_back), 18, Color.WHITE)
			def_back_lbl.name = "CardDefenseBack"
			def_back_lbl.position = Vector2(CARD_SIZE.x - 45, CARD_SIZE.y - 50)
			def_back_lbl.size = Vector2(35, 35)
			if stat_font:
				def_back_lbl.add_theme_font_override("font", stat_font)
			var b_style := StyleBoxFlat.new()
			b_style.set_corner_radius_all(17)
			def_back_lbl.add_theme_stylebox_override("normal", b_style)
			add_child(def_back_lbl)
	else:
		atk_label = _lbl(str(current_attack), 22, Color(1, 0.9, 0.4))
		atk_label.name = "CardAttack"
		atk_label.position = Vector2(10, CARD_SIZE.y - 60)
		atk_label.size = Vector2(50, 50)
		if stat_font:
			atk_label.add_theme_font_override("font", stat_font)
		var atk_style := StyleBoxFlat.new()
		atk_style.bg_color = Color(0.5, 0.2, 0.1, 0.9)
		atk_style.set_corner_radius_all(20)
		atk_label.add_theme_stylebox_override("normal", atk_style)
		add_child(atk_label)
		def_hp_lbl = _lbl(str(current_defense), 20, Color(0.6, 1, 0.6))
		def_hp_lbl.name = "CardHP"
		def_hp_lbl.position = Vector2(CARD_SIZE.x - 50, CARD_SIZE.y - 50)
		def_hp_lbl.size = Vector2(40, 40)
		if stat_font:
			def_hp_lbl.add_theme_font_override("font", stat_font)
		var hp_style := StyleBoxFlat.new()
		hp_style.bg_color = Color(0.1, 0.4, 0.2, 0.9)
		hp_style.set_corner_radius_all(20)
		def_hp_lbl.add_theme_stylebox_override("normal", hp_style)
		add_child(def_hp_lbl)
	update_stats()
	_build_progress_ui()
	_apply_card_visual_style()

func _make_card_icon(file_name: String, hint: String) -> TextureRect:
	var icon := TextureRect.new()
	icon.texture = _cached_texture("res://assets/CardIcons/" + file_name)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(17, 17)
	icon.size = Vector2(17, 17)
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	icon.mouse_filter = Control.MOUSE_FILTER_STOP if enable_tooltips else Control.MOUSE_FILTER_IGNORE
	icon.tooltip_text = hint if enable_tooltips else ""
	return icon

func _ensure_back_defense_label() -> void:
	if data == null or data.defense > 0 or is_instance_valid(def_back_lbl):
		return
	if data.def_back <= 0 and not data.card_traits.has(CardData.CardTrait.HAS_BACK_DEFENSE):
		return
	def_back_lbl = _lbl(str(current_back), 18, Color.WHITE)
	def_back_lbl.name = "CardDefenseBack"
	def_back_lbl.position = Vector2(CARD_SIZE.x - 45, CARD_SIZE.y - 50)
	def_back_lbl.size = Vector2(35, 35)
	var stat_font: Font = Loc.get_custom_font("ITC-Eras.otf")
	if stat_font != null:
		def_back_lbl.add_theme_font_override("font", stat_font)
	var back_style := StyleBoxFlat.new()
	back_style.set_corner_radius_all(17)
	def_back_lbl.add_theme_stylebox_override("normal", back_style)
	add_child(def_back_lbl)
	_layout_dirty = true
	_ensure_gloss()

func _build_progress_ui() -> void:
	var old_xp_bar := get_node_or_null("CardXPBar")
	if is_instance_valid(old_xp_bar):
		old_xp_bar.free()
	level_star_icons.clear()
	# v186: общий материал звёзд (шейдер компилируется один раз).
	var star_material := _shared_star_material()
	for i in range(3):
		var star := TextureRect.new()
		star.name = "CardLevelStar%d" % (i + 1)
		star.texture = STAR_TEXTURE
		star.material = null if ghost_mode else star_material   # v196: у призрака звёзды без шейдера
		star.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		star.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		star.position = Vector2(84 + i * 10, 256)
		star.size = Vector2(12, 12)
		star.tooltip_text = LocX.t("card_level_d_of_3") % (i + 1) if enable_tooltips else ""
		star.mouse_filter = Control.MOUSE_FILTER_STOP if enable_tooltips else Control.MOUSE_FILTER_IGNORE
		add_child(star)
		level_star_icons.append(star)
	xp_bar = ColorRect.new()
	xp_bar.name = "CardXPBar"
	xp_bar.position = XP_BAR_POS
	xp_bar.size = XP_BAR_SIZE
	xp_bar.custom_minimum_size = Vector2.ZERO
	xp_bar.clip_contents = true
	xp_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	xp_bar.visible = not is_enemy_card
	xp_bar.color = get_visual_theme_color("xp_track", Color(0.06, 0.06, 0.07))
	add_child(xp_bar)
	xp_bar_fill = ColorRect.new()
	xp_bar_fill.name = "CardXPFill"
	xp_bar_fill.position = Vector2(1, 1)
	xp_bar_fill.size = Vector2(0, 1)
	xp_bar_fill.color = get_visual_theme_color("xp_fill", Color(0.88, 0.72, 0.38))
	xp_bar_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	xp_bar.add_child(xp_bar_fill)
	_refresh_progress_ui()

func _on_card_visual_styles_changed() -> void:
	if is_inside_tree():
		_variant_key = ""
		_design_key = ""
		_apply_card_visual_style()
		_rebuild_trait_labels()

func _on_card_effect_layout_changed() -> void:
	_effect_layout_version += 1
	if is_inside_tree():
		update_stats()

func _on_card_art_hidden_changed() -> void:
	if is_inside_tree():
		_update_card_art()

func get_flank_anchor_global_position() -> Vector2:
	return global_position + Vector2(size.x * 0.5, size.y)

func _is_global_mouse_over_flank_anchor() -> bool:
	var anchor := get_flank_anchor_global_position()
	return Rect2(anchor - Vector2(26.0, 16.0), Vector2(52.0, 32.0)).has_point(get_global_mouse_position())

# ---------------------------------------------------------------------------
# ВИЗУАЛЬНЫЙ СТИЛЬ
# ---------------------------------------------------------------------------
func _apply_card_visual_style() -> void:
	if data == null:
		return
	_update_metallic_gleam()
	var side := "enemy" if is_enemy_card else "player"
	var style_data: Dictionary = Global.get_card_visual_style(side)
	var elements: Dictionary = style_data.get("elements", {})
	if is_instance_valid(card_background):
		var frame_colors: Dictionary = _get_standard_card_frame_colors()
		var design := _design_dict()
		_set_box(card_background, "panel", _metal_box(
			frame_colors.fill,
			frame_colors.border,
			int(design.get("frame_width", 3)),
			int(design.get("frame_radius", 10)),
			5,
			_metallic_mode_arg() != 0,
			_metallic_mode_arg(),
			_metallic_shine_boost()))
	var controls: Dictionary = {
		"artwork": art_texture_rect,
		"title": title_label,
		"description": desc_label,
		"description_right": desc_secondary_label,
		"attack": atk_label,
		"cost": cost_label,
		"def_top": def_top_lbl,
		"def_front": def_front_lbl,
		"def_back": def_back_lbl,
		"hp": def_hp_lbl,
		"price": price_label,
		"traits": traits_box,
		"xp_bar": xp_bar
	}
	var preset_variant := _design_overrides_editor()
	for element_id in controls:
		var raw_target: Variant = controls[element_id]
		if not is_instance_valid(raw_target):
			continue
		var target: Control = raw_target as Control
		if not is_instance_valid(target) or not elements.has(element_id):
			continue
		var item: Dictionary = elements[element_id]
		target.set_anchors_preset(Control.PRESET_TOP_LEFT)
		if element_id == "xp_bar":
			target.position = XP_BAR_POS
			target.size = XP_BAR_SIZE
			target.custom_minimum_size = Vector2.ZERO
			set_xp_fraction(_xp_fraction)
		elif element_id == "artwork":
			target.position = Vector2.ZERO
			target.size = CARD_SIZE
			target.custom_minimum_size = CARD_SIZE
		else:
			target.position = item.get("position", target.position)
			target.size = item.get("size", target.size)
		if element_id == "traits":
			target.position.y += 5.0
		if element_id == "price" and is_instance_valid(effects_background):
			effects_background.position = target.position
			effects_background.size = target.size
			if is_instance_valid(effects_row):
				effects_row.position = target.position
				effects_row.size = target.size
		var should_show := bool(item.get("visible", true))
		if element_id == "price":
			price_element_enabled = should_show
			should_show = should_show and display_price
		if element_id == "cost":
			cost_element_enabled = should_show
			should_show = should_show and not display_price and not is_on_board and not is_enemy_card
		if element_id == "xp_bar":
			should_show = should_show and not is_enemy_card
		_set_vis(target, should_show)
		if target is Label:
			var label := target as Label
			var want_size := int(item.get("font_size", label.get_theme_font_size("font_size")))
			_set_font_size(label, want_size)
			label.set_meta("font_base", want_size)
			if not preset_variant and element_id not in ["def_top", "def_front", "def_back", "hp"]:
				_set_color(label, "font_color", item.get("font_color", Color.WHITE))
			var font_path := str(item.get("font_path", ""))
			if not preset_variant and not font_path.is_empty():
				var selected_font := Global.make_typography_font(font_path, false)
				if selected_font != null:
					label.add_theme_font_override("font", selected_font)
		elif target is ProgressBar:
			var progress_background := StyleBoxFlat.new()
			progress_background.bg_color = item.get("background_color", Color(0.08, 0.1, 0.9))
			(target as ProgressBar).add_theme_stylebox_override("background", progress_background)
			var progress_fill := StyleBoxFlat.new()
			progress_fill.bg_color = item.get("fill_color", Color(0.95, 0.72, 0.2))
			(target as ProgressBar).add_theme_stylebox_override("fill", progress_fill)
		elif target is TextureRect:
			(target as TextureRect).expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			(target as TextureRect).stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			var custom_image := str(item.get("image_path", ""))
			if element_id == "artwork" and not custom_image.is_empty() and ResourceLoader.exists(custom_image):
				(target as TextureRect).texture = _cached_texture(custom_image)
	if _design_overrides_editor():
		if is_instance_valid(price_label):
			_set_vis(price_label, display_price and not hide_price_and_energy)
		if is_instance_valid(cost_label):
			_set_vis(cost_label, not display_price and not is_on_board and not is_enemy_card and not hide_price_and_energy)
		if is_instance_valid(cost_label) and not is_enemy_card:
			cost_label.size = Vector2(44, 24)
			cost_label.position = Vector2((CARD_SIZE.x - cost_label.size.x) * 0.5, 7.0)
			cost_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			cost_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			_set_box(cost_label, "normal", _shared_empty_stylebox)
		if is_instance_valid(effects_background):
			effects_background.position = Vector2(54, 7)
			effects_background.size = Vector2(92, 26)
			_set_vis(effects_background, false)
		if is_instance_valid(price_label):
			price_label.position = Vector2(54, 7)
			price_label.size = Vector2(92, 26)
			price_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			price_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			_set_font_size(price_label, 11)
			price_label.set_meta("font_base", 11)
		if is_instance_valid(effects_row):
			effects_row.position = Vector2(54, 7)
			effects_row.size = Vector2(92, 26)
		for stat_control in [atk_label, cost_label, def_hp_lbl]:
			if not is_instance_valid(stat_control):
				continue
			var is_attack_or_energy: bool = stat_control == atk_label or stat_control == cost_label
			var fill_key := "attack_background" if is_attack_or_energy else "defense_background"
			var frame_key := "attack_frame" if is_attack_or_energy else "defense_frame"
			var text_key := "attack_text" if is_attack_or_energy else "defense_text"
			var outline_key := "attack_text_outline" if is_attack_or_energy else "defense_text_outline"
			var default_fill := Color(0.055, 0.060, 0.070) if is_attack_or_energy else Color(0.96, 0.95, 0.91)
			var default_text := Color(1.0, 0.93, 0.76) if is_attack_or_energy else Color(0.88, 0.65, 0.22)
			var badge_fill := get_visual_theme_color(fill_key, default_fill)
			var badge_border := get_visual_theme_color(frame_key, Color(0.88, 0.72, 0.38))
			if stat_control == cost_label:
				_set_box(stat_control, "normal", _shared_empty_stylebox)
			elif is_instance_valid(_get_badge_shape_overlay(stat_control)) or (not _badge_shape_for(is_attack_or_energy).is_empty() and _badge_overlay_enabled()):
				_set_box(stat_control, "normal", _shared_empty_stylebox)
				_sync_badge_shape(stat_control, is_attack_or_energy, badge_fill, badge_border)
			else:
				var design_badge := _design_dict()
				_set_box(stat_control, "normal", _metal_box(badge_fill, badge_border, 2, int(design_badge.get("badge_radius", 8)), 3, true, _metallic_mode_arg()))
			_set_color(stat_control, "font_color", get_visual_theme_color(text_key, default_text))
			_set_color(stat_control, "font_outline_color", get_visual_theme_color(outline_key, Color(0.025, 0.020, 0.014)))
			_set_const(stat_control, "outline_size", STAT_NUMBER_OUTLINE_SIZE)
		var title_line_count := 1
		var title_typography: Dictionary = Global.get_card_typography("title", data)
		var configured_title_size := clampi(int(title_typography.get("font_size", 15)), 6, 48)
		if is_instance_valid(title_label):
			var title_text := Loc.get_text(data.title).strip_edges()
			var title_words := title_text.split(" ", false)
			if title_words.is_empty():
				title_words = [""]
			var title_width := 196.0
			var title_line_height := 16.0
			var title_height := 0.0
			if is_enemy_card:
				title_line_count = title_words.size()
				title_line_height = minf(maxf(16.0, float(configured_title_size + 2)), 50.0 / float(maxi(1, title_line_count)))
				title_height = maxf(34.0, float(title_line_count) * title_line_height + 2.0)
				title_label.position = Vector2(0.0 + data.identity_offset_x, CARD_SIZE.y - 54.0 - title_height + data.identity_offset_y)
				title_label.size = Vector2(title_width, title_height)
				title_label.max_lines_visible = title_line_count
			else:
				title_line_count = title_words.size()
				title_line_height = minf(maxf(16.0, float(configured_title_size + 2)), 108.0 / float(maxi(1, title_line_count)))
				title_height = float(title_line_count) * title_line_height + 2.0
				var identity_layout: Dictionary = Global.get_card_identity_layout()
				var name_date_gap := float(identity_layout.get("name_date_gap", 1.0))
				var date_flag_gap := float(identity_layout.get("date_flag_gap", 1.0))
				var date_offset := title_height + name_date_gap
				var flag_offset := date_offset + 14.0 + date_flag_gap
				var identity_content_height := title_height
				if not str(data.birthday).is_empty():
					identity_content_height = maxf(identity_content_height, date_offset + 14.0)
				if not str(data.flag).is_empty():
					identity_content_height = maxf(identity_content_height, flag_offset + 16.0)
				var identity_bottom_limit := 184.0
				if data.identity_position_bottom:
					identity_bottom_limit = def_back_lbl.position.y - 4.0 if is_instance_valid(def_back_lbl) else CARD_SIZE.y - 54.0
				var identity_top := 56.0
				if data.identity_position_bottom:
					identity_top = maxf(56.0, identity_bottom_limit - identity_content_height)
				title_label.position = Vector2(0.0 + data.identity_offset_x, identity_top + data.identity_offset_y)
				title_label.size = Vector2(title_width, title_height)
				title_label.max_lines_visible = 12
				title_label.custom_minimum_size = Vector2.ZERO
				title_label.clip_text = false
				title_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
				title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
				title_label.text = "\n".join(title_words)
				title_label.autowrap_mode = TextServer.AUTOWRAP_OFF
				title_label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
			_apply_card_text_contrast(title_label, 4)
			var title_font_path := str(title_typography.get("font_path", "res://assets/Gotham-Medium1.ttf"))
			var title_font_resource: Font = Global.make_typography_font(title_font_path, bool(title_typography.get("bold", true)))
			if title_font_resource != null:
				title_label.add_theme_font_override("font", title_font_resource)
			var default_title_size := 15 if title_line_count <= 3 else (13 if title_line_count <= 5 else 11)
			var title_font_size := clampi(int(title_typography.get("font_size", default_title_size)), 6, 48)
			var title_font: Font = title_label.get_theme_font("font")
			if title_font != null:
				for word in title_words:
					while title_font_size > 6 and title_font.get_string_size(str(word), HORIZONTAL_ALIGNMENT_LEFT, -1, title_font_size).x > title_width - 6.0:
						title_font_size -= 1
			title_font_size = mini(title_font_size, maxi(6, floori(title_line_height - 2.0)))
			_set_font_size(title_label, title_font_size)
			title_label.set_meta("font_base", title_font_size)
			_set_color(title_label, "font_color", get_visual_theme_color("card_text", Color(1.0, 0.91, 0.66) if not is_enemy_card else Color(0.025, 0.025, 0.028)))
			_set_color(title_label, "font_outline_color", get_visual_theme_color("card_text_outline", Color(0.018, 0.016, 0.014) if not is_enemy_card else Color(0.98, 0.97, 0.91)))
		if is_instance_valid(desc_label):
			_set_vis(desc_label, false)
		var title_line_height_for_identity := minf(16.0, 108.0 / float(maxi(1, title_line_count)))
		var identity_layout_for_date: Dictionary = Global.get_card_identity_layout()
		var name_date_gap_for_date := float(identity_layout_for_date.get("name_date_gap", 1.0))
		var date_y := 76.0 + data.identity_offset_y if is_enemy_card else 56.0 + float(title_line_count) * title_line_height_for_identity + 1.0 + data.identity_offset_y
		if is_instance_valid(title_label) and not is_enemy_card:
			date_y = title_label.position.y + title_label.size.y + name_date_gap_for_date
		if is_instance_valid(desc_secondary_label):
			desc_secondary_label.position = Vector2(52.0 + data.birthday_offset_x, date_y)
			var date_typography: Dictionary = Global.get_card_typography("date", data)
			var date_font_size := clampi(int(date_typography.get("font_size", 10)), 6, 36)
			desc_secondary_label.size = Vector2(138, maxf(14.0, float(date_font_size + 4)))
			var date_font: Font = Global.make_typography_font(str(date_typography.get("font_path", "")), bool(date_typography.get("bold", false)))
			if date_font != null:
				desc_secondary_label.add_theme_font_override("font", date_font)
			_set_font_size(desc_secondary_label, date_font_size)
			desc_secondary_label.set_meta("font_base", date_font_size)
			desc_secondary_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			desc_secondary_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			desc_secondary_label.clip_text = true
			desc_secondary_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			_set_vis(desc_secondary_label, not desc_secondary_label.text.strip_edges().is_empty())
			_apply_card_text_contrast(desc_secondary_label, 2)
		if is_instance_valid(flag_label):
			_refresh_card_flag()
		_apply_identity_block_layout()
		if is_instance_valid(desc_label):
			_apply_card_text_contrast(desc_label, 3)
			_set_font_size(desc_label, 14)
			desc_label.set_meta("font_base", 14)
			desc_label.max_lines_visible = 1
			desc_label.clip_text = false
		if is_instance_valid(traits_box):
			traits_box.size = Vector2(50, 84)
			traits_box.position = Vector2(6.0 + data.traits_offset_x, 56.0 + data.traits_offset_y)
			for trait_node in traits_box.get_children():
				if trait_node is Label:
					_apply_card_text_contrast(trait_node as Label, 3)
					_set_color(trait_node as Label, "font_color", get_visual_theme_color("card_text", Color(1.0, 0.91, 0.66) if not is_enemy_card else Color(0.025, 0.025, 0.028)))
					_set_color(trait_node as Label, "font_outline_color", get_visual_theme_color("card_text_outline", Color(0.018, 0.016, 0.014) if not is_enemy_card else Color(0.98, 0.97, 0.91)))
		_refresh_stun_visuals()
		if is_instance_valid(rage_icon):
			_set_vis(rage_icon, is_enraged)
		if is_instance_valid(chain_icon):
			_set_vis(chain_icon, not is_enemy_card and not auto_locked.is_empty())
		if is_instance_valid(effects_background):
			_set_vis(effects_background, false)
		if is_instance_valid(price_label):
			_set_color(price_label, "font_color", Color(0.88, 0.72, 0.38) if not is_enemy_card else Color(0.025, 0.025, 0.025))
			_set_color(price_label, "font_outline_color", Color.BLACK if not is_enemy_card else Color(0.96, 0.95, 0.91))
		_refresh_effects_panel()
	if is_enemy_card and data.defense > 0 and is_instance_valid(atk_label):
		atk_label.position = Vector2(10, CARD_SIZE.y - 60)
		atk_label.size = Vector2(50, 50)
		_set_vis(atk_label, true)
	if is_instance_valid(price_label):
		price_label.position = Vector2(54, 7)
		price_label.size = Vector2(92, 26)
		price_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		price_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if is_instance_valid(effects_background):
		effects_background.position = Vector2(54, 7)
		effects_background.size = Vector2(92, 26)
	if is_instance_valid(effects_row):
		effects_row.position = Vector2(54, 7)
		effects_row.size = Vector2(92, 26)
	if is_instance_valid(atk_label):
		if is_enemy_card:
			atk_label.position = Vector2(10, CARD_SIZE.y - 60)
			atk_label.size = Vector2(50, 50)
		else:
			atk_label.position = Vector2(CARD_SIZE.x - 48, 8)
			atk_label.size = Vector2(40, 40)
	if not is_enemy_card and is_instance_valid(def_top_lbl):
		def_top_lbl.position = Vector2(8, 8)
		def_top_lbl.size = Vector2(44, 40)
	for defense_label in [def_top_lbl, def_front_lbl, def_back_lbl]:
		if is_instance_valid(defense_label):
			var old_right_edge: float = defense_label.position.x + defense_label.size.x
			defense_label.size.x = maxf(defense_label.size.x, 44.0)
			if defense_label == def_back_lbl:
				defense_label.position.x = old_right_edge - defense_label.size.x
	for text_label in [desc_label, desc_secondary_label]:
		if is_instance_valid(text_label):
			_set_color(text_label, "font_color", get_visual_theme_color("card_text", Color(1.0, 0.91, 0.66) if not is_enemy_card else Color(0.025, 0.025, 0.028)))
			_set_color(text_label, "font_outline_color", get_visual_theme_color("card_text_outline", Color(0.018, 0.016, 0.014) if not is_enemy_card else Color(0.98, 0.97, 0.91)))
	if is_instance_valid(cost_label):
		_set_box(cost_label, "normal", _metal_box(get_visual_theme_color("attack_background", Color(0.055, 0.060, 0.070)), get_visual_theme_color("attack_frame", Color(0.88, 0.72, 0.38)), 2, 8, 3, true, _metallic_mode_arg()))
		_set_color(cost_label, "font_color", get_visual_theme_color("attack_text", Color(1.0, 0.93, 0.76)))
		_set_color(cost_label, "font_outline_color", get_visual_theme_color("attack_text_outline", Color(0.025, 0.020, 0.014)))
	if is_instance_valid(art_texture_rect):
		_set_vis(art_texture_rect, true if _design_overrides_editor() else bool(elements.get("artwork", {}).get("visible", true)))
	_ensure_gloss()
	_layout_dirty = true
	_refresh_badge_overlays_layout()
	update_stats()

func _on_trait_mouse_entered(t_id: int) -> void:
	_show_trait_tooltip(LocX.trait_info(t_id))

func _show_trait_tooltip(text: String) -> void:
	if is_instance_valid(tooltip_panel):
		tooltip_panel.queue_free()
	tooltip_panel = Panel.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.1, 0.1, 0.15, 0.95)
	style.set_corner_radius_all(5)
	style.set_border_width_all(1)
	style.border_color = Color.GOLD
	tooltip_panel.add_theme_stylebox_override("panel", style)
	tooltip_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tooltip_label = Label.new()
	tooltip_label.text = text
	tooltip_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tooltip_label.custom_minimum_size = Vector2(200, 0)
	tooltip_label.add_theme_font_size_override("font_size", 14)
	tooltip_label.add_theme_color_override("font_color", Color.WHITE)
	tooltip_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_bottom", 10)
	margin.add_child(tooltip_label)
	tooltip_panel.add_child(margin)
	add_child(tooltip_panel)
	tooltip_panel.reset_size()
	tooltip_panel.global_position = get_global_mouse_position() + Vector2(15, 15)
	tooltip_panel.z_index = 4095

func _hide_trait_tooltip() -> void:
	if is_instance_valid(tooltip_panel):
		tooltip_panel.queue_free()

func set_temp_run_card(active: bool) -> void:
	if not active:
		if is_instance_valid(_temp_ribbon):
			_temp_ribbon.visible = false
		return
	if not is_instance_valid(_temp_ribbon):
		_temp_ribbon = TempCardRibbon.new()
		_temp_ribbon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_temp_ribbon)
	_temp_ribbon.visible = true

func set_class_visual(class_key: String, class_level: int) -> void:
	run_class_visual_key = class_key
	run_class_visual_level = class_level
	if class_key.is_empty() or not RUN_CLASS_AURA_COLORS.has(class_key):
		if is_instance_valid(_run_class_aura):
			_run_class_aura.visible = false
		return
	var tier := 1
	if class_level >= 10:
		tier = 3
	elif class_level >= 5:
		tier = 2
	var aura_color: Color = RUN_CLASS_AURA_COLORS[class_key]
	if not is_instance_valid(_run_class_aura):
		var existing_overlay := get_node_or_null("RunClassAura")
		if existing_overlay != null:
			_run_class_aura = existing_overlay as RunClassAuraOverlay
		if not is_instance_valid(_run_class_aura):
			_run_class_aura = RunClassAuraOverlay.new(aura_color, tier)
			_run_class_aura.name = "RunClassAura"
			add_child(_run_class_aura)
	else:
		_run_class_aura.aura_color = aura_color
		_run_class_aura.aura_tier = tier
	_run_class_aura.queue_redraw()
	_run_class_aura.visible = true

func _refresh_stun_visuals() -> void:
	if is_instance_valid(stun_icon):
		_set_vis(stun_icon, stun_turns > 0)
		stun_icon.custom_minimum_size = Vector2(17, 17)
		stun_icon.size = Vector2(17, 17)
	if is_instance_valid(stun_shade):
		_set_vis(stun_shade, stun_turns > 0)

func set_kill_mark(effect_key: String, turns_left: int, positive: bool) -> void:
	kill_mark_effect = str(effect_key)
	kill_mark_turns = maxi(0, turns_left)
	kill_mark_positive = positive
	_sync_kill_mark_overlay()

func clear_kill_mark() -> void:
	if kill_mark_effect.is_empty() and not is_instance_valid(_kill_mark_overlay):
		return
	kill_mark_effect = ""
	kill_mark_turns = 0
	kill_mark_positive = false
	_sync_kill_mark_overlay()

func kill_mark_active() -> bool:
	return not kill_mark_effect.is_empty() and kill_mark_turns > 0

func _sync_kill_mark_overlay() -> void:
	if kill_mark_effect.is_empty() or kill_mark_turns <= 0:
		if is_instance_valid(_kill_mark_overlay):
			_kill_mark_overlay.queue_free()
		_kill_mark_overlay = null
		return
	var frame_color := Color(0.36, 0.92, 0.45) if kill_mark_positive else Color(0.95, 0.30, 0.40)
	var corner := Color(1.0, 0.86, 0.35) if kill_mark_positive else Color(0.72, 0.45, 0.98)
	if not is_instance_valid(_kill_mark_overlay):
		var existing_overlay := get_node_or_null("KillMarkOverlay")
		if existing_overlay != null:
			_kill_mark_overlay = existing_overlay as KillMarkOverlay
		if not is_instance_valid(_kill_mark_overlay):
			var mark_node := KillMarkOverlay.new(frame_color, kill_mark_turns, corner)
			mark_node.name = "KillMarkOverlay"
			mark_node.z_index = 0
			add_child(mark_node)
			_kill_mark_overlay = mark_node
	_kill_mark_overlay.mark_color = frame_color
	_kill_mark_overlay.corner_color = corner
	_kill_mark_overlay.turns_left = kill_mark_turns
	_kill_mark_overlay.active = true
	_kill_mark_overlay.effect = kill_mark_effect
	_kill_mark_overlay.queue_redraw()

func set_summon_countdown_digits(digit_text: String) -> void:
	if digit_text.is_empty():
		if is_instance_valid(summon_countdown_badge):
			summon_countdown_badge.visible = false
		return
	if not is_instance_valid(summon_countdown_badge):
		summon_countdown_badge = _lbl(digit_text, 14, Color(1.0, 0.9, 0.4))
		summon_countdown_badge.name = "SummonCdBadge"
		summon_countdown_badge.size = Vector2(22, 22)
		summon_countdown_badge.position = Vector2(CARD_SIZE.x - 50 - 26, 10)
		summon_countdown_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		summon_countdown_badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		var cd_style := StyleBoxFlat.new()
		cd_style.bg_color = Color(0.055, 0.060, 0.070, 0.92)
		cd_style.set_corner_radius_all(11)
		cd_style.set_border_width_all(1)
		cd_style.border_color = Color(0.88, 0.72, 0.38)
		summon_countdown_badge.add_theme_stylebox_override("normal", cd_style)
		summon_countdown_badge.z_index = 30
		summon_countdown_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(summon_countdown_badge)
	_set_text(summon_countdown_badge, digit_text)
	_set_vis(summon_countdown_badge, true)

func set_battle_statuses(buffs: Array, debuffs: Array) -> void:
	var buff_texts: Array[String] = []
	for value in buffs:
		buff_texts.append(str(value))
	var debuff_texts: Array[String] = []
	for value in debuffs:
		debuff_texts.append(str(value))
	if buff_texts == battle_buff_texts and debuff_texts == battle_debuff_texts:
		return
	battle_buff_texts = buff_texts
	battle_debuff_texts = debuff_texts
	_rebuild_status_labels()

func mark_debuffed_stats(marks: Dictionary) -> void:
	var sig := _dict_sig(marks)
	if sig == _debuff_signature:
		return
	_debuff_signature = sig
	debuffed_stat_marks = marks
	update_stats()

func _rebuild_status_labels() -> void:
	if not is_instance_valid(status_box):
		return
	for child in status_box.get_children():
		child.queue_free()
	if battle_buff_texts.is_empty() and battle_debuff_texts.is_empty():
		status_box.visible = false
		return
	status_box.visible = true
	var buff_overflow := maxi(0, battle_buff_texts.size() - STATUS_MAX_VISIBLE)
	var debuff_overflow := maxi(0, battle_debuff_texts.size() - STATUS_MAX_VISIBLE)
	for i in range(mini(battle_buff_texts.size(), STATUS_MAX_VISIBLE)):
		status_box.add_child(_make_status_label(battle_buff_texts[i], STATUS_BUFF_COLOR))
	if buff_overflow > 0:
		status_box.add_child(_make_status_overflow_label("+%d" % buff_overflow, STATUS_BUFF_COLOR, battle_buff_texts))
	for i in range(mini(battle_debuff_texts.size(), STATUS_MAX_VISIBLE)):
		status_box.add_child(_make_status_label(battle_debuff_texts[i], STATUS_DEBUFF_COLOR))
	if debuff_overflow > 0:
		status_box.add_child(_make_status_overflow_label("+%d" % debuff_overflow, STATUS_DEBUFF_COLOR, battle_debuff_texts))

func _make_status_label(text_value: String, tint: Color) -> Label:
	var label := _lbl(text_value, 9, tint)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label

func _make_status_overflow_label(text_value: String, tint: Color, list_texts: Array) -> Label:
	var label := _lbl(text_value, 10, tint)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if enable_tooltips and not is_on_board:
		label.mouse_filter = Control.MOUSE_FILTER_STOP
		label.mouse_entered.connect(func(): _show_status_list_tooltip(list_texts, tint))
		label.mouse_exited.connect(_hide_trait_tooltip)
	else:
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label

func _show_status_list_tooltip(list_texts: Array, tint: Color) -> void:
	if is_instance_valid(tooltip_panel):
		tooltip_panel.queue_free()
	tooltip_panel = Panel.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.09, 0.12, 0.96)
	style.set_corner_radius_all(6)
	style.set_border_width_all(1)
	style.border_color = tint
	tooltip_panel.add_theme_stylebox_override("panel", style)
	tooltip_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	for value in list_texts:
		var row := Label.new()
		row.text = "• " + str(value)
		row.add_theme_font_size_override("font_size", 12)
		row.add_theme_color_override("font_color", tint)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(row)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_bottom", 10)
	margin.add_child(box)
	tooltip_panel.add_child(margin)
	add_child(tooltip_panel)
	tooltip_panel.reset_size()
	tooltip_panel.global_position = get_global_mouse_position() + Vector2(12, 12)
	tooltip_panel.z_index = 4095

func _lbl(text: String, fs: int, col: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 3)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.set_meta("font_base", fs)
	return l

func set_aura(color: Color) -> void:
	var current_style := aura.get_theme_stylebox("panel") as StyleBoxFlat
	if aura.visible and current_style != null and current_style.border_color == color and aura.modulate.a >= 1.0:
		return
	if aura_tween and aura_tween.is_valid():
		aura_tween.kill()
	var aura_style := aura.get_theme_stylebox("panel") as StyleBoxFlat
	aura_style.border_color = color
	aura.show()
	aura_tween = create_tween()
	aura_tween.tween_property(aura, "modulate:a", 1.0, 0.2)

func remove_aura() -> void:
	if aura_tween and aura_tween.is_valid():
		aura_tween.kill()
	if not aura.visible:
		return
	aura_tween = create_tween()
	aura_tween.tween_property(aura, "modulate:a", 0.0, 0.2)
	aura_tween.finished.connect(func(): aura.hide())

func set_board_mode() -> void:
	is_on_board = true
	display_price = false
	kill_all_tweens()
	position = Vector2.ZERO
	rotation = 0.0
	scale = Vector2.ONE
	pivot_offset = CARD_SIZE * 0.5
	if is_instance_valid(price_label):
		price_label.hide()
	if is_instance_valid(cost_label):
		cost_label.hide()
	_refresh_effects_panel()

func _apply_stat_number_appearance(label: Label, value_text: String, style_key: String) -> void:
	if not is_instance_valid(label):
		return
	var label_style: Dictionary = {}
	if not _design_overrides_editor():
		var side_name: String = "enemy" if is_enemy_card else "player"
		var card_style: Dictionary = Global.get_card_visual_style(side_name)
		var style_elements: Dictionary = card_style.get("elements", {})
		label_style = style_elements.get(style_key, {})
	var base_font_size: int = int(label.get_meta("font_base", label.get_theme_font_size("font_size")))
	if not label_style.is_empty():
		base_font_size = int(label_style.get("font_size", base_font_size))
	var scale := _font_scale()
	var digit_count: int = value_text.length()
	var size_reduction: int = 2
	if digit_count >= 3:
		size_reduction = 4
	if digit_count >= 4:
		size_reduction = 6
	var want := roundi(float(base_font_size) * scale) - roundi(float(size_reduction) * scale)
	_set_font_size(label, maxi(maxi(5, roundi(12.0 * scale)), want))
	_set_color(label, "font_outline_color", Color(0.025, 0.020, 0.014))
	_set_const(label, "outline_size", maxi(1, roundi(float(STAT_NUMBER_OUTLINE_SIZE) * scale)))

func _set_dirty_defense_overlay(label: Label, dirty: bool) -> void:
	if not is_instance_valid(label):
		return
	var overlay_name := "DirtyOverlay" + label.name
	var overlay := get_node_or_null(overlay_name) as DirtyDefenseBadgeOverlay
	if dirty:
		if not is_instance_valid(overlay):
			overlay = DirtyDefenseBadgeOverlay.new()
			overlay.name = overlay_name
			overlay.position = label.position
			overlay.size = label.size
			overlay.z_index = label.z_index
			add_child(overlay)
			overlay.set_meta("layout_version", _effect_layout_version)
			overlay.apply_layout()
		else:
			var moved := overlay.position != label.position or overlay.size != label.size
			if moved:
				overlay.position = label.position
				overlay.size = label.size
			if overlay.z_index != label.z_index:
				overlay.z_index = label.z_index
			_set_vis(overlay, true)
			if moved or int(overlay.get_meta("layout_version", -1)) != _effect_layout_version:
				overlay.set_meta("layout_version", _effect_layout_version)
				overlay.apply_layout()
	elif is_instance_valid(overlay):
		_set_vis(overlay, false)

func _set_water_shield_overlay(label: Label, enabled: bool) -> void:
	if not is_instance_valid(label):
		return
	var overlay_name := "WaterShieldOverlay" + label.name
	var overlay := get_node_or_null(overlay_name) as WaterShieldBadgeOverlay
	if enabled:
		if not is_instance_valid(overlay):
			overlay = WaterShieldBadgeOverlay.new()
			overlay.name = overlay_name
			overlay.position = label.position
			overlay.size = label.size
			overlay.z_index = label.z_index
			add_child(overlay)
			overlay.set_meta("layout_version", _effect_layout_version)
			overlay.apply_layout()
		else:
			var moved := overlay.position != label.position or overlay.size != label.size
			if moved:
				overlay.position = label.position
				overlay.size = label.size
			if overlay.z_index != label.z_index:
				overlay.z_index = label.z_index
			_set_vis(overlay, true)
			if moved or int(overlay.get_meta("layout_version", -1)) != _effect_layout_version:
				overlay.set_meta("layout_version", _effect_layout_version)
				overlay.apply_layout()
	elif is_instance_valid(overlay):
		_set_vis(overlay, false)

func _update_defense_stat_label(label: Label, value: int, zone: String, dirty: bool) -> void:
	if not is_instance_valid(label):
		return
	_set_text(label, str(maxi(0, value)))
	_set_dirty_defense_overlay(label, dirty)
	var preview_zones: Array = get_meta("battle_heal_target_zones", []) if has_meta("battle_heal_target_zones") else []
	var preview_hovered := preview_zones.has(zone) and _target_hover_zone == zone
	var connected := connections.has(zone) or preview_hovered
	var state_prefix := "connected_defense_" if connected else "defense_"
	var fill_default := Color(0.88, 0.72, 0.38) if connected else Color(0.96, 0.95, 0.91)
	var text_default := Color(0.96, 0.95, 0.91) if connected and not is_enemy_card else (Color(0.025, 0.025, 0.02) if is_enemy_card else Color(0.88, 0.65, 0.22))
	var frame_default := Color(0.96, 0.95, 0.91) if connected else Color(0.88, 0.72, 0.38)
	var badge_fill := get_visual_theme_color(state_prefix + "background", fill_default)
	var badge_frame := get_visual_theme_color(state_prefix + "frame", frame_default)
	var final_text_color := get_visual_theme_color(state_prefix + "text", text_default)
	if preview_zones.has(zone) and not preview_hovered:
		final_text_color = Color(0.4, 1.0, 0.4)
	var water_visible := _is_water_shield_visible_on_zone(zone)
	if water_visible:
		final_text_color = Color(0.53, 0.60, 0.65)
	if not battle_forecast_active and bool(debuffed_stat_marks.get(zone, false)):
		final_text_color = Color(1.0, 0.30, 0.24)
	var monster_warning_zones: Array = get_meta("battle_monster_warning_zones", []) if has_meta("battle_monster_warning_zones") else []
	var shape_overlay := _get_badge_shape_overlay(label)
	if not is_instance_valid(shape_overlay) and _badge_overlay_enabled() and not _badge_shape_for(false).is_empty():
		_sync_badge_shape(label, false, badge_fill, badge_frame)
		shape_overlay = _get_badge_shape_overlay(label)
	if is_instance_valid(shape_overlay):
		shape_overlay.shape = _badge_shape_for(false)
		_set_box(label, "normal", _shared_empty_stylebox)
		shape_overlay.badge_fill = badge_fill
		shape_overlay.badge_border = badge_frame
		shape_overlay.metal_mode = _metallic_mode_arg()
		if monster_warning_zones.has(zone):
			shape_overlay.badge_fill = Color(0.30, 0.035, 0.025, 0.98)
			shape_overlay.badge_border = Color(1.0, 0.18, 0.12, 1.0)
			final_text_color = Color(1.0, 0.20, 0.16, 1.0)
		shape_overlay.position = label.position
		shape_overlay.size = label.size
		shape_overlay.visible = label.visible
		shape_overlay.queue_redraw()
	else:
		var plate_fill := badge_fill
		var plate_frame := badge_frame
		if monster_warning_zones.has(zone):
			plate_fill = Color(0.30, 0.035, 0.025, 0.98)
			plate_frame = Color(1.0, 0.18, 0.12, 1.0)
			final_text_color = Color(1.0, 0.20, 0.16, 1.0)
		_set_box(label, "normal", _metal_box(plate_fill, plate_frame, 2, 8, 3, true, _metallic_mode_arg()))
	_set_color(label, "font_color", final_text_color)
	_set_color(label, "font_outline_color", get_visual_theme_color(state_prefix + "text_outline", Color(0.025, 0.020, 0.014)))
	_set_const(label, "outline_size", maxi(1, roundi(float(STAT_NUMBER_OUTLINE_SIZE) * _font_scale())))
	_set_water_shield_overlay(label, water_visible)

func set_shield_ready_visual(active_value: bool) -> void:
	if shield_ready_visual == active_value:
		return
	shield_ready_visual = active_value
	_sync_shield_aura()

func _sync_shield_aura() -> void:
	if shield_ready_visual:
		if not is_instance_valid(_shield_aura):
			var shield_node := ShieldAuraOverlay.new()
			shield_node.name = "ShieldAuraOverlay"
			shield_node.position = Vector2.ZERO
			shield_node.size = size
			shield_node.z_index = 0
			add_child(shield_node)
			_shield_aura = shield_node
		_shield_aura.position = Vector2.ZERO
		_shield_aura.size = size
		_shield_aura.queue_redraw()
		if not ghost_mode and not is_instance_valid(_shield_gleam):   # v196: у призрака MetallicGleam не строится
			var gleam_node := MetallicGleamOverlay.new()
			gleam_node.name = "ShieldGleamOverlay"
			gleam_node.z_index = 1
			add_child(gleam_node)
			gleam_node.set_metal_color(Color(1.0, 0.85, 0.5))
			_shield_gleam = gleam_node
	elif is_instance_valid(_shield_aura):
		_shield_aura.queue_free()
		_shield_aura = null
		if is_instance_valid(_shield_gleam):
			_shield_gleam.queue_free()
			_shield_gleam = null

func set_casino_run_flat_mods(mods: Dictionary) -> void:
	casino_run_flat_mods = mods.duplicate(true)
	if data == null:
		return
	for flat_key_value in ["attack", "defense", "def_front", "def_top", "def_back"]:
		var flat_key := str(flat_key_value)
		var flat_value := int(mods.get(flat_key, 0))
		if flat_value == 0 or int(data.get(flat_key)) <= 0:
			continue
		data.set(flat_key, maxi(0, int(data.get(flat_key)) + flat_value))
		if flat_key == "attack":
			current_attack = maxi(0, current_attack + flat_value)
		elif flat_key == "defense":
			current_defense = maxi(0, current_defense + flat_value)
		elif flat_key == "def_front":
			current_front = maxi(0, current_front + flat_value)
		elif flat_key == "def_top":
			current_top = maxi(0, current_top + flat_value)
		elif flat_key == "def_back":
			current_back = maxi(0, current_back + flat_value)
	update_stats()

# v187: ШЛЕПОК (Battle._apply_player_slap) — прибавка к МАКСИМУМУ и к текущему
# значению каждой защиты карты, до конца боя. Хранится плоским модификатором
# casino_run_flat_mods: _apply_level_data применяет плоские прибавки ПОСЛЕ
# балансировки, поэтому прибавка переживает пересчёт уровня карты; ограничение
# «перегрева» в начале хода считает от нового максимума (data.def_*).
# Возвращает число зон, получивших прибавку.
func add_battle_defense_bonus(amount: int) -> int:
	if data == null or amount == 0:
		return 0
	var buffed := 0
	var mods := casino_run_flat_mods.duplicate(true)
	for zone_pair in [["front", "def_front"], ["top", "def_top"], ["back", "def_back"]]:
		var stat_key := str(zone_pair[1])
		var max_value := int(data.get(stat_key))
		if max_value <= 0:
			continue
		mods[stat_key] = int(mods.get(stat_key, 0)) + amount
		data.set(stat_key, max_value + amount)
		var zone := str(zone_pair[0])
		set("current_" + zone, maxi(0, int(get("current_" + zone)) + amount))
		buffed += 1
	casino_run_flat_mods = mods
	update_stats()
	return buffed

# v196: снять ШЛЕПОК с одной зоны (Battle._expire_slap_bonuses — конец фазы атаки хода
# и конец боя). Текущее значение возвращается к значению до шлепка, если не опустилось
# ниже него: current = min(current, base). Максимум зоны и плоская прибавка
# casino_run_flat_mods уменьшаются на bonus — бонус не переносится на следующий ход.
# Обратна add_battle_defense_bonus по максимуму.
func expire_slap_zone(zone: String, base: int, bonus: int) -> void:
	if data == null or bonus == 0:
		set("current_" + zone, mini(int(get("current_" + zone)), maxi(0, base)))
		update_stats()
		return
	var stat_key := "def_" + zone
	if int(data.get(stat_key)) > 0:
		data.set(stat_key, maxi(0, int(data.get(stat_key)) - bonus))
		var mods := casino_run_flat_mods.duplicate(true)
		mods[stat_key] = int(mods.get(stat_key, 0)) - bonus
		casino_run_flat_mods = mods
	set("current_" + zone, mini(int(get("current_" + zone)), maxi(0, base)))
	update_stats()

func update_stats() -> void:
	if is_instance_valid(def_front_lbl):
		_update_defense_stat_label(def_front_lbl, current_front, "front", is_dirty_front)
	if is_instance_valid(def_top_lbl):
		_update_defense_stat_label(def_top_lbl, current_top, "top", is_dirty_top)
	if is_instance_valid(def_back_lbl):
		_update_defense_stat_label(def_back_lbl, current_back, "back", is_dirty_back)
	if is_instance_valid(def_hp_lbl):
		var hp_text := str(maxi(0, current_defense))
		_set_text(def_hp_lbl, hp_text)
		_apply_stat_number_appearance(def_hp_lbl, hp_text, "hp")
		var hp_fill := get_visual_theme_color("defense_background", Color(0.88, 0.72, 0.38))
		var hp_frame := get_visual_theme_color("defense_frame", Color(0.025, 0.025, 0.02))
		var hp_shape := _get_badge_shape_overlay(def_hp_lbl)
		if not is_instance_valid(hp_shape) and _badge_overlay_enabled() and not _badge_shape_for(false).is_empty():
			_sync_badge_shape(def_hp_lbl, false, hp_fill, hp_frame)
		hp_shape = _get_badge_shape_overlay(def_hp_lbl)
		if is_instance_valid(hp_shape):
			_set_box(def_hp_lbl, "normal", _shared_empty_stylebox)
			hp_shape.shape = _badge_shape_for(false)
			hp_shape.badge_fill = hp_fill
			hp_shape.badge_border = hp_frame
			hp_shape.metal_mode = _metallic_mode_arg()
			hp_shape.position = def_hp_lbl.position
			hp_shape.size = def_hp_lbl.size
			hp_shape.visible = def_hp_lbl.visible
			hp_shape.queue_redraw()
		else:
			_set_box(def_hp_lbl, "normal", _metal_box(hp_fill, hp_frame, 2, 8, 3, true, _metallic_mode_arg()))
		_set_color(def_hp_lbl, "font_color", get_visual_theme_color("defense_text", Color(0.96, 0.95, 0.91)))
		_set_color(def_hp_lbl, "font_outline_color", get_visual_theme_color("defense_text_outline", Color(0.025, 0.020, 0.014)))
		_set_const(def_hp_lbl, "outline_size", maxi(1, roundi(float(STAT_NUMBER_OUTLINE_SIZE) * _font_scale())))
	_refresh_stun_visuals()
	if is_instance_valid(rage_icon):
		_set_vis(rage_icon, is_enraged)
	if is_instance_valid(chain_icon):
		_set_vis(chain_icon, not is_enemy_card and not auto_locked.is_empty())
	var monster_attack_boost := bool(get_meta("battle_monster_attack_boost", false))
	if is_instance_valid(atk_label):
		var attack_text := str(maxi(0, current_attack))
		if is_enraged or monster_attack_boost:
			attack_text += "x2"
		_set_text(atk_label, attack_text)
		_update_mult_badge()
		_apply_stat_number_appearance(atk_label, atk_label.text, "attack")
		var atk_fill := get_visual_theme_color("attack_background", Color(0.055, 0.060, 0.070))
		var atk_frame := get_visual_theme_color("attack_frame", Color(0.88, 0.72, 0.38))
		var atk_shape := _get_badge_shape_overlay(atk_label)
		if not is_instance_valid(atk_shape) and _badge_overlay_enabled() and not _badge_shape_for(true).is_empty():
			_sync_badge_shape(atk_label, true, atk_fill, atk_frame)
		atk_shape = _get_badge_shape_overlay(atk_label)
		if is_instance_valid(atk_shape):
			_set_box(atk_label, "normal", _shared_empty_stylebox)
			atk_shape.shape = _badge_shape_for(true)
			atk_shape.badge_fill = atk_fill
			atk_shape.badge_border = atk_frame
			atk_shape.metal_mode = _metallic_mode_arg()
			atk_shape.position = atk_label.position
			atk_shape.size = atk_label.size
			atk_shape.visible = atk_label.visible
			atk_shape.queue_redraw()
		else:
			_set_box(atk_label, "normal", _metal_box(atk_fill, atk_frame, 2, 8, 3, true, _metallic_mode_arg()))
		_set_color(atk_label, "font_color", get_visual_theme_color("attack_text", Color(1.0, 0.93, 0.76)))
		if not battle_forecast_active and bool(debuffed_stat_marks.get("attack", false)):
			_set_color(atk_label, "font_color", Color(1.0, 0.30, 0.24))
		_set_color(atk_label, "font_outline_color", get_visual_theme_color("attack_text_outline", Color(0.025, 0.020, 0.014)))
	if is_instance_valid(active_defense_label):
		_set_vis(active_defense_label, false)
	_refresh_effects_panel()
	if is_inside_tree():
		if is_instance_valid(def_top_lbl) and _is_zone_marked_by_heal("top") and not _is_water_shield_visible_on_zone("top"):
			_set_color(def_top_lbl, "font_color", Color(0.4, 1.0, 0.4))
		if is_instance_valid(def_front_lbl) and _is_zone_marked_by_heal("front") and not _is_water_shield_visible_on_zone("front"):
			_set_color(def_front_lbl, "font_color", Color(0.4, 1.0, 0.4))
		if is_instance_valid(def_back_lbl) and _is_zone_marked_by_heal("back") and not _is_water_shield_visible_on_zone("back"):
			_set_color(def_back_lbl, "font_color", Color(0.4, 1.0, 0.4))
	if battle_forecast_active:
		_apply_battle_forecast_visuals()
	_apply_monster_warning_visuals()
	if _display_size_target != Vector2.ZERO and (_layout_dirty or _layout_applied_size != _display_size_target):
		set_display_size(_display_size_target)

func _apply_monster_warning_visuals() -> void:
	var warning_zones: Array = get_meta("battle_monster_warning_zones", []) if has_meta("battle_monster_warning_zones") else []
	for zone_variant in warning_zones:
		var zone := str(zone_variant)
		if zone not in ["front", "back"] or _is_water_shield_visible_on_zone(zone):
			continue
		_apply_defense_zone_visual(zone, false, false)

func _on_mouse_entered() -> void:
	if is_on_board or is_dragging:
		return
	z_index = 100
	var target_scale = 1.05
	if get_parent() is Hand:
		_animate(home_position + Vector2(0, -50), target_scale)
	else:
		if _tween and _tween.is_valid():
			_tween.kill()
		_tween = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_tween.tween_property(self, "scale", Vector2.ONE * target_scale, 0.15)

func _on_mouse_exited() -> void:
	var battle := get_tree().current_scene
	if is_instance_valid(battle) and battle.has_method("_clear_interaction_forecast") and str(battle.get("_interaction_forecast_key")) != "":
		battle.call("_clear_interaction_forecast")
	if is_instance_valid(battle) and battle.has_method("_refresh_combat_forecast"):
		battle.call("_refresh_combat_forecast")
	if is_on_board or is_dragging:
		return
	_hide_trait_tooltip()
	if not is_inside_tree():
		return
	z_index = base_z
	if get_parent() is Hand:
		_animate(home_position, 1.0)
	else:
		if _tween and _tween.is_valid():
			_tween.kill()
		_tween = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_tween.tween_property(self, "scale", Vector2.ONE, 0.15)

func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				was_dragged = false
				click_count += 1
				click_timer.start()
				play_card_sfx("select", "card_select", -5.0)
				if click_count >= 2:
					click_count = 0
					click_timer.stop()
					double_clicked.emit(self)
			else:
				if click_count == 1 and not was_dragged:
					pressed.emit(self)
				accept_event()
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			if event.pressed:
				if has_meta("battle_rmb_click_mode") and _right_preview_active:
					_hide_right_button_preview()
				else:
					_right_preview_active = true
					if not has_meta("battle_rmb_click_mode"):
						set_process_input(true)
					preview_show.emit(self)
			elif not has_meta("battle_rmb_click_mode"):
				_hide_right_button_preview()
			accept_event()

func _input(event: InputEvent) -> void:
	if has_meta("battle_rmb_click_mode"):
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and not event.pressed:
		_hide_right_button_preview()

func _hide_right_button_preview() -> void:
	set_process_input(false)
	if not _right_preview_active:
		return
	_right_preview_active = false
	preview_hide.emit()

func _summon_tint_alpha() -> float:
	if has_meta("casino_summon"):
		return 0.85
	if has_meta("casino_summon_ghost"):
		return 0.3
	return 1.0

func _animate(target_pos: Vector2, target_scale: float) -> void:
	if _tween and _tween.is_valid():
		_tween.kill()
	_tween = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tween.tween_property(self, "position", target_pos, 0.15)
	_tween.tween_property(self, "scale", Vector2.ONE * target_scale, 0.15)

func _get_drag_data(_at_position: Vector2) -> Variant:
	if has_meta("no_drag"):
		return null
	if has_meta("battle_inline_defense_select"):
		return null
	if is_dragging:
		return null
	if data.defense > 0:
		return null
	if not is_on_board and not can_drag:
		return null
	was_dragged = true
	if _tween and _tween.is_valid():
		_tween.kill()
	if hand_tween and hand_tween.is_valid():
		hand_tween.kill()
	is_dragging = true
	scale = Vector2.ONE
	z_index = 4096
	drag_started.emit(self)
	modulate.a = 0.0
	var source_zone := ""
	if is_on_board and data.defense == 0:
		source_zone = _get_def_zone_at(_at_position)
	var is_heal_drag := source_zone != ""
	var wrapper := Control.new()
	wrapper.set_script(DragVisualScript)   # v188: preload-константа вместо load на каждый драг
	var preview_scale := 1.1
	var preview_card_size := CARD_SIZE * preview_scale
	wrapper.custom_minimum_size = preview_card_size
	wrapper.size = preview_card_size
	wrapper.clip_contents = false
	wrapper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var preview := duplicate() as Card
	if not is_instance_valid(preview):
		is_dragging = false
		modulate.a = _summon_tint_alpha()
		return null
	if data != null:
		preview.data = data.duplicate(true) as CardData
	else:
		preview.data = null
	preview.source_data = source_data
	preview.progress_level = progress_level
	preview.received_play_experience = received_play_experience
	preview.is_enemy_card = is_enemy_card
	preview.display_price = display_price
	preview.price_element_enabled = price_element_enabled
	preview.cost_element_enabled = cost_element_enabled
	preview.enable_tooltips = enable_tooltips
	preview.is_on_board = is_on_board
	preview.played_turn = played_turn
	preview.current_attack = current_attack
	preview.current_defense = current_defense
	preview.current_front = current_front
	preview.current_top = current_top
	preview.current_back = current_back
	preview.connections = connections.duplicate(true)
	preview.auto_locked = auto_locked.duplicate(true)
	preview.is_dirty_top = is_dirty_top
	preview.is_dirty_front = is_dirty_front
	preview.is_dirty_back = is_dirty_back
	preview.is_water_shield_front = is_water_shield_front
	preview.is_water_shield_back = is_water_shield_back
	preview.price_panel_background_enabled = price_panel_background_enabled
	preview.is_overhealed = is_overhealed
	preview.is_healing_top_locked = is_healing_top_locked
	preview.is_enraged = is_enraged
	preview.stun_turns = stun_turns
	preview.stun_cooldown = stun_cooldown
	preview.stunned_enemies = stunned_enemies.duplicate()
	preview.grudge_stunner = grudge_stunner
	preview.is_dead_visual = is_dead_visual
	preview.active_team_id = active_team_id
	preview.active_team_bonus_values = active_team_bonus_values.duplicate(true)
	preview.collection_battle_mods = collection_battle_mods.duplicate(true)
	preview.collection_mods_neutral = collection_mods_neutral
	preview.team_override_images = team_override_images.duplicate(true)
	if not run_class_visual_key.is_empty():
		preview.set_class_visual(run_class_visual_key, run_class_visual_level)
	preview.card_background = preview.get_node_or_null("CardBackground") as Panel
	preview.art_texture_rect = preview.get_node_or_null("CardArtworkMask/CardArtwork") as TextureRect
	preview.title_label = preview.get_node_or_null("CardTitle") as Label
	preview.desc_label = preview.get_node_or_null("CardDescription") as Label
	preview.desc_secondary_label = preview.get_node_or_null("CardDescriptionSecondary") as Label
	preview.flag_label = preview.get_node_or_null("CardFlag") as TextureRect
	preview.atk_label = preview.get_node_or_null("CardAttack") as Label
	preview.cost_label = preview.get_node_or_null("CardCost") as Label
	preview.def_top_lbl = preview.get_node_or_null("CardDefenseTop") as Label
	preview.def_front_lbl = preview.get_node_or_null("CardDefenseFront") as Label
	preview.def_back_lbl = preview.get_node_or_null("CardDefenseBack") as Label
	preview.def_hp_lbl = preview.get_node_or_null("CardHP") as Label
	preview.price_label = preview.get_node_or_null("CardPrice") as Label
	preview.active_defense_label = preview.get_node_or_null("CardActiveDefense") as Label
	preview.effects_background = preview.get_node_or_null("CardEffectsPriceSlot") as Panel
	preview.effects_row = preview.get_node_or_null("CardStatusEffects") as HBoxContainer
	preview.target_icon = preview.get_node_or_null("CardStatusEffects/CardTargetIcon") as TextureRect
	preview.stun_icon = preview.get_node_or_null("CardStatusEffects/CardStunIcon") as TextureRect
	preview.rage_icon = preview.get_node_or_null("CardStatusEffects/CardRageIcon") as TextureRect
	preview.chain_icon = preview.get_node_or_null("CardStatusEffects/CardChainIcon") as TextureRect
	preview.traits_box = preview.get_node_or_null("CardTraits") as VBoxContainer
	preview.xp_bar = preview.get_node_or_null("CardXPBar") as Control
	preview.xp_bar_fill = preview.get_node_or_null("CardXPBar/CardXPFill") as ColorRect
	preview._gloss = null
	for preview_child in preview.get_children():
		if preview_child is StatBadgeShapeOverlay:
			preview_child.shape = ""
	preview.call_deferred("_update_card_art")
	preview.is_drag_preview_visual = true
	preview._active_drag_preview = null
	preview.battle_forecast_active = false
	preview.battle_forecast_values.clear()
	preview.battle_forecast_dirty_zones.clear()
	preview._forecast_signature = ""
	preview.is_forecast_dead_visual = false
	preview.drag_preview_connected_zone = ""
	if preview.has_meta("battle_heal_target_zones"):
		preview.remove_meta("battle_heal_target_zones")
	preview._target_hover_zone = ""
	preview._drag_highlight_zones.clear()
	preview.call_deferred("_apply_battle_forecast_visuals")
	preview.modulate = Color(1, 1, 1, 0.52)
	_active_drag_preview = preview
	preview.scale = Vector2.ONE * preview_scale
	preview.pivot_offset = _at_position
	preview.position = -_at_position
	preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wrapper.visual_node = preview
	wrapper.add_child(preview)
	set_drag_preview(wrapper)
	return {"card": self, "is_heal": is_heal_drag, "source_zone": source_zone, "grab_offset": _at_position}

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		if not _badge_refresh_queued:
			_badge_refresh_queued = true
			call_deferred("_deferred_badge_refresh")
	if what == NOTIFICATION_DRAG_END:
		_clear_drag_highlights()
		var battle := get_tree().current_scene
		if is_instance_valid(battle) and battle.has_method("_clear_interaction_forecast") and str(battle.get("_interaction_forecast_key")) != "":
			battle.call("_clear_interaction_forecast")
		if is_instance_valid(battle) and battle.has_method("_refresh_combat_forecast"):
			battle.call("_refresh_combat_forecast")
		_active_drag_preview = null
		if is_dragging:
			is_dragging = false
		modulate.a = _summon_tint_alpha()
		var in_battle_animation := top_level and get_parent() != null and not (get_parent() is Slot) and not (get_parent() is Hand)
		if not in_battle_animation:
			z_index = 0
			top_level = false
			scale = Vector2.ONE
			if get_parent() is Slot:
				position = Vector2.ZERO
			elif get_parent() is Hand:
				get_parent().relayout()
		drag_ended.emit(self)

func _deferred_badge_refresh() -> void:
	_badge_refresh_queued = false
	if is_instance_valid(self):
		_refresh_badge_overlays_layout()

func _preview_battle_drop(battle: Node, source: Card, target: Card, zone: String, action_type: String) -> void:
	if is_instance_valid(battle) and battle.has_method("preview_interaction_forecast"):
		var drag_visual: Card = source._active_drag_preview if is_instance_valid(source._active_drag_preview) else null
		battle.call("preview_interaction_forecast", source, target, zone, action_type, drag_visual)

func _can_drop_data(_at_position: Vector2, drop_data: Variant) -> bool:
	if get_parent() is Hand:
		return get_parent()._can_drop_data(_at_position, drop_data)
	var battle = get_tree().current_scene
	if battle and "_busy" in battle and battle._busy:
		return false
	_clear_drag_highlights()
	if drop_data is Dictionary:
		if drop_data.get("type") == "water_shield":
			if not is_on_board or is_enemy_card or not is_instance_valid(battle) or not battle.has_method("_can_apply_water_shield"):
				_clear_drag_highlights()
				return false
			var water_zone := _get_def_zone_at(_at_position, false)
			var can_apply_water := bool(battle.call("_can_apply_water_shield", self, water_zone))
			if can_apply_water:
				_set_water_shield_drag_preview(water_zone, true)
			else:
				_clear_drag_highlights()
			return can_apply_water
		# v187: СПОСОБНОСТИ ПЕРЕНОСОМ (как щит): «stun» — на несвязанного врага,
		# «cleanse» — на загрязнённую зону защиты, «slap» (ШЛЕПОК) — на свою карту.
		# Годность цели решает бой (_can_apply_drag_ability); у очистки и шлепка
		# зоны-цели подсвечиваются зелёным, как у щита.
		if str(drop_data.get("type", "")) in ["stun", "cleanse", "slap"]:
			if not is_on_board or not is_instance_valid(battle) or not battle.has_method("_can_apply_drag_ability"):
				_clear_drag_highlights()
				return false
			var ability_type := str(drop_data.get("type", ""))
			var ability_zone := _get_def_zone_at(_at_position, false) if ability_type == "cleanse" else ""
			var can_apply_ability := bool(battle.call("_can_apply_drag_ability", ability_type, self, ability_zone))
			if can_apply_ability:
				if ability_type == "cleanse":
					if not _drag_highlight_zones.has(ability_zone):
						_clear_drag_highlights()
						_drag_highlight_zones.append(ability_zone)
					set_def_highlight(ability_zone, true)
				elif ability_type == "slap":
					# Шлепок действует на карту целиком — подсвечиваются все её зоны.
					if _drag_highlight_zones.is_empty():
						for highlight_zone in ["top", "front", "back"]:
							_drag_highlight_zones.append(highlight_zone)
							set_def_highlight(highlight_zone, true)
			else:
				_clear_drag_highlights()
			return can_apply_ability
		if drop_data.has("card"):
			var card = drop_data["card"]
			if card == self:
				return false
			if drop_data.get("is_heal", false):
				if not card.is_on_board:
					return false
				if card.data.defense > 0:
					return false
				var src_zone = drop_data.get("source_zone", "")
				if src_zone == "":
					return false
				if src_zone == "top" and card.is_dirty_top and card.connections.is_empty() and not is_enemy_card:
					var can_mutual_top_vamp: bool = bool(current_attack > 0 and current_top > 0 and not is_dirty_top and not connections.has("top") and not is_healing_top_locked and not is_zone_being_healed("top") and _zone_can_be_healed("top") and card._zone_can_be_healed("top"))
					if can_mutual_top_vamp and battle != null and battle.has_method("_has_active_flank"):
						can_mutual_top_vamp = not bool(battle.call("_has_active_flank", card))
					if can_mutual_top_vamp:
						_preview_battle_drop(battle, card, self, "top", "top_vamp")
						return can_mutual_top_vamp
				if is_enemy_card:
					if src_zone == "top" and card.is_dirty_top and card.connections.is_empty():
						var has_flank := battle != null and battle.has_method("_has_active_flank") and bool(battle.call("_has_active_flank", card))
						var can_vamp: bool = bool(current_top > 0 and not is_dirty_top and not connections.has("top") and not is_healing_top_locked and not is_zone_being_healed("top") and current_attack > 0 and card._zone_can_be_healed("top") and not has_flank)
						if can_vamp:
							_preview_battle_drop(battle, card, self, "top", "top_vamp")
						else:
							_preview_battle_drop(battle, card, self, "top", "clear")
						return can_vamp
					var action_type := "block"
					if src_zone == "top" and card.data.card_traits.has(CardData.CardTrait.HEAL_AS_FLANK) and _is_global_mouse_over_enemy_hp():
						action_type = "flank"
					_preview_battle_drop(battle, card, self, src_zone, action_type)
					return true
				if src_zone == "top":
					if data.defense > 0:
						return false
					var team_player: bool = bool(card.data.card_traits.has(CardData.CardTrait.TEAM_PLAYER))
					if not card.connections.is_empty() and not team_player:
						return false
					if card.current_top <= 0 or card.is_dirty_top or card.connections.has("top"):
						return false
					if card.is_healing_top_locked:
						return false
					if is_overhealed:
						return false
					if card.current_attack <= 0:
						return false
					if battle != null and battle.has_method("_has_active_heal") and bool(battle.call("_has_active_heal", card)):
						return false
					if battle != null and battle.has_method("_has_active_flank") and bool(battle.call("_has_active_flank", card)):
						return false
					var zone := _get_def_zone_at(_at_position)
					var reciprocal_non_top := battle != null and battle.has_method("_has_reciprocal_non_top_heal") and bool(battle.call("_has_reciprocal_non_top_heal", card, self))
					if zone == "":
						for candidate_zone in ["top", "front", "back"]:
							if reciprocal_non_top and candidate_zone == "top":
								continue
							if _zone_can_be_healed(candidate_zone, team_player):
								return true
						return false
					var reciprocal_zone_blocked := reciprocal_non_top and zone == "top"
					if _zone_can_be_healed(zone, team_player) and not reciprocal_zone_blocked:
						_set_drag_zone_highlight(zone, true)
						_preview_battle_drop(battle, card, self, zone, "heal")
					else:
						_clear_drag_highlights()
					return _zone_can_be_healed(zone, team_player) and not reciprocal_zone_blocked
				elif src_zone == "front" or src_zone == "back":
					if current_attack <= 0:
						return false
					if current_top <= 0 or is_dirty_top:
						return false
					if connections.has("top"):
						return false
					if is_healing_top_locked:
						return false
					if not card._zone_can_be_healed(src_zone):
						return false
					_preview_battle_drop(battle, card, self, src_zone, "reverse_heal")
					return true
				return false
			if is_enemy_card and not card.has_clean_defense():
				return false
			if is_enemy_card and not card.is_enemy_card and not drop_data.get("is_heal", false):
				var battle_for_retarget = get_tree().current_scene
				var enemy_slot_for_retarget := get_parent() as Slot
				var enemy_idx_for_retarget := int(battle_for_retarget.call("_get_enemy_slot_index", enemy_slot_for_retarget)) if battle_for_retarget != null and enemy_slot_for_retarget != null and battle_for_retarget.has_method("_get_enemy_slot_index") else -1
				var has_auto_target := bool(battle_for_retarget.call("_has_auto_connection_to_enemy", card, enemy_idx_for_retarget)) if battle_for_retarget != null and enemy_idx_for_retarget >= 0 and battle_for_retarget.has_method("_has_auto_connection_to_enemy") else false
				var can_add: bool = bool(card.can_add_connection()) and not has_auto_target
				if not can_add and not has_auto_target and battle_for_retarget != null and enemy_idx_for_retarget >= 0 and battle_for_retarget.has_method("_can_replace_manual_connection_to_enemy"):
					can_add = bool(battle_for_retarget.call("_can_replace_manual_connection_to_enemy", card, enemy_idx_for_retarget))
				var can_block: bool = bool(can_add and card.has_clean_defense() and current_defense > 0)
				if can_block:
					var source_zone := str(drop_data.get("source_zone", ""))
					var action_type := "block"
					if source_zone == "top" and card.data.card_traits.has(CardData.CardTrait.HEAL_AS_FLANK) and _is_global_mouse_over_enemy_hp():
						action_type = "flank"
					_preview_battle_drop(battle, card, self, source_zone, action_type)
				return can_block
			if is_on_board and card.is_on_board and get_parent() is Slot:
				return is_enemy_card == card.is_enemy_card
		elif drop_data.get("type") == "heal":
			var source = drop_data["source"]
			if source != self:
				if data.defense > 0:
					var can_flank_drag: bool = bool(current_defense > 0 and source.data.card_traits.has(CardData.CardTrait.HEAL_AS_FLANK))
					if can_flank_drag:
						_preview_battle_drop(battle, source, self, "top", "flank")
					return can_flank_drag
				var zone2 = _get_def_zone_at(_at_position)
				var allow_connected_heal: bool = bool(source.data.card_traits.has(CardData.CardTrait.TEAM_PLAYER))
				var can_heal2 = _zone_can_be_healed(zone2, allow_connected_heal)
				if can_heal2:
					_set_drag_zone_highlight(zone2, true)
					_preview_battle_drop(battle, source, self, zone2, "heal")
				else:
					_clear_drag_highlights()
				return can_heal2
		elif drop_data.get("type") == "multi_def":
			var source = drop_data["source"]
			if is_enemy_card:
				var battle_for_multi = get_tree().current_scene
				var enemy_slot_for_multi := get_parent() as Slot
				var enemy_idx_for_multi := int(battle_for_multi.call("_get_enemy_slot_index", enemy_slot_for_multi)) if battle_for_multi != null and enemy_slot_for_multi != null and battle_for_multi.has_method("_get_enemy_slot_index") else -1
				var has_auto_target_multi := bool(battle_for_multi.call("_has_auto_connection_to_enemy", source, enemy_idx_for_multi)) if battle_for_multi != null and enemy_idx_for_multi >= 0 and battle_for_multi.has_method("_has_auto_connection_to_enemy") else false
				var can_add_multi: bool = bool(source.can_add_connection()) and not has_auto_target_multi
				if not can_add_multi and not has_auto_target_multi and battle_for_multi != null and enemy_idx_for_multi >= 0 and battle_for_multi.has_method("_can_replace_manual_connection_to_enemy"):
					can_add_multi = bool(battle_for_multi.call("_can_replace_manual_connection_to_enemy", source, enemy_idx_for_multi))
				var can_preview_multi: bool = bool(can_add_multi and source.has_clean_defense())
				return can_preview_multi
			return false
	return false

func _drop_data(_at_position: Vector2, drop_data: Variant) -> void:
	_clear_drag_highlights()
	if get_parent() is Hand:
		get_parent()._drop_data(_at_position, drop_data)
		return
	if drop_data is Dictionary:
		if drop_data.get("type") == "water_shield":
			var water_battle := get_tree().current_scene
			var water_zone := _get_def_zone_at(_at_position, false)
			if is_instance_valid(water_battle) and water_battle.has_method("_apply_water_shield"):
				water_battle.call("_apply_water_shield", self, water_zone)
			return
		if str(drop_data.get("type", "")) in ["stun", "cleanse", "slap"]:
			# v187: применение способности, принесённой переносом (бой проверяет цель ещё раз).
			var ability_battle := get_tree().current_scene
			if is_instance_valid(ability_battle) and ability_battle.has_method("_apply_drag_ability"):
				var ability_zone := _get_def_zone_at(_at_position, false) if str(drop_data.get("type", "")) == "cleanse" else ""
				ability_battle.call("_apply_drag_ability", str(drop_data.get("type", "")), self, ability_zone)
			return
		if drop_data.has("card"):
			var card = drop_data["card"]
			if card == self:
				return
			if card.get_parent() == self:
				return
			card.is_dragging = false
			card.modulate.a = card._summon_tint_alpha()
			if drop_data.get("is_heal", false):
				var src_zone = drop_data.get("source_zone", "")
				if src_zone == "":
					return
				var battle_for_mutual_vamp := get_tree().current_scene
				if src_zone == "top" and card.is_dirty_top and card.connections.is_empty() and not is_enemy_card:
					if battle_for_mutual_vamp != null and battle_for_mutual_vamp.has_method("_create_heal") and current_attack > 0 and current_top > 0 and not is_dirty_top and not connections.has("top") and not is_healing_top_locked and not is_zone_being_healed("top") and _zone_can_be_healed("top") and card._zone_can_be_healed("top"):
						var no_flank := not bool(battle_for_mutual_vamp.call("_has_active_flank", card)) if battle_for_mutual_vamp.has_method("_has_active_flank") else true
						if no_flank:
							_clear_drag_highlights()
							battle_for_mutual_vamp.call("_create_heal", self, card, "top", true)
						return
				if is_enemy_card:
					var hit_hp := _is_global_mouse_over_enemy_hp()
					var battle = get_tree().current_scene
					if src_zone == "top" and card.is_dirty_top and card.connections.is_empty():
						var has_flank := battle != null and battle.has_method("_has_active_flank") and bool(battle.call("_has_active_flank", card))
						if battle and battle.has_method("_create_heal") and current_top > 0 and not is_dirty_top and not connections.has("top") and not is_healing_top_locked and not is_zone_being_healed("top") and current_attack > 0 and card._zone_can_be_healed("top") and not has_flank:
							battle._create_heal(self, card, "top", true)
							return
					if hit_hp and src_zone == "top":
						if battle and battle.has_method("_create_flank_attack"):
							battle._create_flank_attack(card, self)
						return
					if battle and battle.has_method("_try_block_via_zone"):
						await battle._try_block_via_zone(card, self, src_zone)
					return
				if src_zone == "top":
					var zone = _get_def_zone_at(_at_position)
					get_tree().current_scene._on_heal_dropped(card, self, zone)
				elif src_zone == "front" or src_zone == "back":
					get_tree().current_scene._on_reverse_heal(card, self, src_zone)
				return
			if is_enemy_card and not card.is_enemy_card and not drop_data.get("is_heal", false):
				var enemy_slot := get_parent() as Slot
				var battle = get_tree().current_scene
				if battle and enemy_slot and battle.has_method("_on_card_dropped_on_enemy"):
					await battle._on_card_dropped_on_enemy(card, enemy_slot, not card.is_on_board)
				return
			if is_on_board and card.is_on_board and is_enemy_card == card.is_enemy_card:
				var battle = get_tree().current_scene
				var destination_slot := get_parent() as Slot
				var grab_offset: Vector2 = drop_data.get("grab_offset", card.size * 0.5)
				var visual_drop_position := get_global_mouse_position() - grab_offset
				if battle and destination_slot:
					if is_enemy_card:
						await battle._move_enemy_card_manual(card, destination_slot, visual_drop_position)
					else:
						await battle._move_player_card_manual(card, destination_slot, visual_drop_position)
		elif drop_data.get("type") == "heal":
			heal_dropped_on_me.emit(drop_data["source"], self)
		elif drop_data.get("type") == "multi_def":
			get_tree().current_scene._show_multi_def_menu(drop_data["source"], self)
