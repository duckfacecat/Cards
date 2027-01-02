# VelvetTheme.gd — ЧЁРНОЕ СУКНО + ЗОЛОТО. Только визуал и кэши.
# Совместимость: старые имена (decorate_theme / style_room_panel / ONYX /
# VELVET_WARM / VELVET_MID / VELVET_DEEP) и новые (build_theme / refresh_room /
# style_panel / install / NOIR / VELVET_HI / VELVET_LO).
#
# v185: ПОДЛОЖКА БЕЗ УЗОРА. Ни ромбов, ни диагональной ткани, ни полос —
# только мягкий шум разной частоты + мелкое зерно: поверхность неоднородная,
# но рисунка нет. Центр текстуры ТАЙЛИТСЯ, поэтому разводов при растяжении нет.
# ГЛЯНЕЦ КАРТ ЗДЕСЬ БОЛЬШЕ НЕ СОЗДАЁТСЯ — он живёт на панелях значков (Card.gd).
extends RefCounted

const NOIR := Color(0.014, 0.014, 0.017)
const VELVET_DEEP := Color(0.022, 0.022, 0.026)
const VELVET_LO := Color(0.022, 0.022, 0.026)
const VELVET_MID := Color(0.048, 0.048, 0.054)
const VELVET := Color(0.048, 0.048, 0.054)
const VELVET_WARM := Color(0.092, 0.090, 0.100)
const VELVET_HI := Color(0.092, 0.090, 0.100)
const SURFACE := Color(0.060, 0.060, 0.068)
const ONYX := Color(0.030, 0.030, 0.035)
const CLOTH := Color(0.052, 0.052, 0.057)
const VELVET_RED := Color(0.130, 0.048, 0.058)
const GOLD := Color(0.86, 0.70, 0.36)
const GOLD_HI := Color(1.0, 0.90, 0.60)
const GOLD_DEEP := Color(0.40, 0.31, 0.14)
const CHAMPAGNE := Color(0.94, 0.92, 0.87)
const MUTED := Color(0.64, 0.62, 0.58)
const FAINT := Color(0.42, 0.41, 0.39)
const STEEL := Color(0.76, 0.80, 0.88)
const SUCCESS := Color(0.36, 0.86, 0.46)
const WARNING := Color(0.95, 0.76, 0.30)
const DANGER := Color(0.92, 0.32, 0.34)
const INFO := Color(0.50, 0.72, 0.98)

static var _box_cache: Dictionary = {}
static var _flat_cache: Dictionary = {}
static var _metal_cache: Dictionary = {}
static var _theme_cache: Theme = null

# ---------- кэшированные сеттеры ----------
static func set_font_size(c: Control, v: int) -> void:
	if c != null and c.get_theme_font_size("font_size") != v:
		c.add_theme_font_size_override("font_size", v)

static func set_color(c: Control, n: String, v: Color) -> void:
	if c != null and c.get_theme_color(n) != v:
		c.add_theme_color_override(n, v)

static func set_const(c: Control, n: String, v: int) -> void:
	if c != null and c.get_theme_constant(n) != v:
		c.add_theme_constant_override(n, v)

static func set_box(c: Control, n: String, v: StyleBox) -> void:
	if c != null and c.get_theme_stylebox(n) != v:
		c.add_theme_stylebox_override(n, v)

static func set_vis(c: CanvasItem, v: bool) -> void:
	if c != null and c.visible != v:
		c.visible = v

static func set_text(l: Label, t: String) -> void:
	if l != null and l.text != t:
		l.text = t

# Один металлический StyleBox на комбинацию параметров.
# ВАЖНО: бокс ОБЩИЙ — мутировать его нельзя, только присваивать.
static func metal_box(fill: Color, border: Color, bw: int, radius: int, depth: int, enabled: bool, mode: int, boost: float = 1.0) -> StyleBox:
	var key := "%s|%s|%d|%d|%d|%d|%d|%.2f" % [fill.to_html(), border.to_html(), bw, radius, depth, 1 if enabled else 0, mode, boost]
	var cached := _metal_cache.get(key) as StyleBox
	if cached != null:
		return cached
	var sb: StyleBox = Global.make_metallic_stylebox(fill, border, bw, radius, depth, enabled, mode, boost)
	_metal_cache[key] = sb
	return sb

static func flat(bg: Color, border: Color = Color(0, 0, 0, 0), radius: int = 8, border_w: int = 0, cm: Vector4 = Vector4.ZERO) -> StyleBoxFlat:
	var key := "%s|%s|%d|%d|%s" % [bg.to_html(), border.to_html(), radius, border_w, str(cm)]
	var cached := _flat_cache.get(key) as StyleBoxFlat
	if cached != null:
		return cached
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(radius)
	if border_w > 0:
		sb.set_border_width_all(border_w)
		sb.border_color = border
	sb.content_margin_left = cm.x
	sb.content_margin_top = cm.y
	sb.content_margin_right = cm.z
	sb.content_margin_bottom = cm.w
	_flat_cache[key] = sb
	return sb

static func _flat(bg: Color, border: Color = Color(0, 0, 0, 0), radius: int = 8, border_w: int = 0, cm: Vector4 = Vector4.ZERO) -> StyleBoxFlat:
	return flat(bg, border, radius, border_w, cm)

# ---------- генерация изображений ----------
static func _write_px(bytes: PackedByteArray, idx: int, c: Color) -> void:
	bytes[idx] = clampi(int(c.r * 255.0), 0, 255)
	bytes[idx + 1] = clampi(int(c.g * 255.0), 0, 255)
	bytes[idx + 2] = clampi(int(c.b * 255.0), 0, 255)
	bytes[idx + 3] = clampi(int(c.a * 255.0), 0, 255)

static func _sdf(p: Vector2, half: Vector2, r: float) -> float:
	var q := (p - half).abs() - (half - Vector2(r, r))
	return Vector2(maxf(q.x, 0.0), maxf(q.y, 0.0)).length() + minf(maxf(q.x, q.y), 0.0) - r

static func _build_box(img: Image, margin: float, cm: Vector4, tile: bool) -> StyleBoxTexture:
	var st := StyleBoxTexture.new()
	st.texture = ImageTexture.create_from_image(img)
	st.texture_margin_left = margin
	st.texture_margin_right = margin
	st.texture_margin_top = margin
	st.texture_margin_bottom = margin
	st.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE if tile else StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	st.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE if tile else StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	st.content_margin_left = cm.x
	st.content_margin_top = cm.y
	st.content_margin_right = cm.z
	st.content_margin_bottom = cm.w
	return st

# ГРАДИЕНТНАЯ панель (кнопки/вкладки): градиент только в полях среза,
# центр — один ровный цвет, поэтому растяжение не даёт полос и пятен.
static func _render_gradient(top: Color, mid: Color, bottom: Color, rim: Color, radius: int, border_w: int) -> Image:
	var S := 64
	var m := clampi(radius + border_w + 2, 4, S / 2 - 2)
	var bytes := PackedByteArray()
	bytes.resize(S * S * 4)
	bytes.fill(0)
	var half := Vector2(S * 0.5 - 1.0, S * 0.5 - 1.0)
	var r := float(clampi(radius, 1, S / 2 - 2))
	var fm := float(m)
	for y in S:
		var fy := float(y) + 0.5
		var body: Color
		var rim_t: Color
		if fy < fm:
			var kt := fy / fm
			body = top.lerp(mid, kt)
			rim_t = rim.lightened(0.34).lerp(rim, kt)
		elif fy > float(S) - fm:
			var kb := (fy - (float(S) - fm)) / fm
			body = mid.lerp(bottom, kb)
			rim_t = rim.lerp(rim.darkened(0.40), kb)
		else:
			body = mid
			rim_t = rim
		for x in S:
			var d := _sdf(Vector2(float(x) + 0.5, fy), half, r)
			if d > 0.5:
				continue
			var col: Color
			if d > -float(border_w):
				col = rim_t
			else:
				col = body
				if d > -float(border_w) - 1.2:
					col = col.lerp(rim_t.lightened(0.20), 0.20)
			col.a *= clampf(0.5 - d, 0.0, 1.0)
			_write_px(bytes, (y * S + x) * 4, col)
	return Image.create_from_data(S, S, false, Image.FORMAT_RGBA8, bytes)

static func _rand2(x: int, y: int) -> float:
	var s := sin(float(x) * 12.9898 + float(y) * 78.233) * 43758.5453
	return s - floor(s)

# Периодический value-noise: сетка замыкается сама на себя — тайл без швов.
static func _vnoise(px: float, py: float, cell: float, period: int) -> float:
	var gx := px / cell
	var gy := py / cell
	var x0 := int(floor(gx))
	var y0 := int(floor(gy))
	var fx := gx - float(x0)
	var fy := gy - float(y0)
	var ux := fx * fx * (3.0 - 2.0 * fx)
	var uy := fy * fy * (3.0 - 2.0 * fy)
	var ax := posmod(x0, period)
	var ay := posmod(y0, period)
	var bx := posmod(x0 + 1, period)
	var by := posmod(y0 + 1, period)
	var n00 := _rand2(ax, ay)
	var n10 := _rand2(bx, ay)
	var n01 := _rand2(ax, by)
	var n11 := _rand2(bx, by)
	return lerpf(lerpf(n00, n10, ux), lerpf(n01, n11, ux), uy)

# v185: СУКНО БЕЗ УЗОРА — только шум двух масштабов и мелкое зерно.
# Никаких диагоналей, ромбов и решёток: поверхность матовая, неоднородная,
# но рисунка на ней нет.
static func _cloth_shade(x: int, y: int, base: Color) -> Color:
	var n1 := _vnoise(float(x), float(y), 8.0, 8)
	var n2 := _vnoise(float(x), float(y), 4.0, 16)
	var grain := _rand2(x + 131, y + 271)
	var shade := (n1 - 0.5) * 0.020 + (n2 - 0.5) * 0.010 + (grain - 0.5) * 0.007
	return Color(base.r + shade, base.g + shade, base.b + shade, 1.0)

static func _render_cloth(radius: int, border_w: int, rim: Color) -> Image:
	var S := 64
	var bytes := PackedByteArray()
	bytes.resize(S * S * 4)
	bytes.fill(0)
	var half := Vector2(S * 0.5 - 1.0, S * 0.5 - 1.0)
	var r := float(clampi(radius, 2, 13))
	for y in S:
		for x in S:
			var d := _sdf(Vector2(float(x) + 0.5, float(y) + 0.5), half, r)
			if d > 0.5:
				continue
			var body := _cloth_shade(x, y, CLOTH)
			var col: Color
			if d > -float(border_w):
				col = rim
			elif d > -float(border_w) - 1.5:
				col = body.darkened(0.30)
			else:
				col = body
			col.a = clampf(0.5 - d, 0.0, 1.0)
			_write_px(bytes, (y * S + x) * 4, col)
	return Image.create_from_data(S, S, false, Image.FORMAT_RGBA8, bytes)

# ---------- публичные фабрики стильбоксов ----------
static func velvet_panel_cm(top: Color, bottom: Color, radius: int, rim: Color, border_w: int, cm: Vector4) -> StyleBoxTexture:
	var mid := top.lerp(bottom, 0.62)
	var key := "v|%s|%s|%d|%s|%d|%s" % [top.to_html(), bottom.to_html(), radius, rim.to_html(), border_w, str(cm)]
	var cached := _box_cache.get(key) as StyleBoxTexture
	if cached != null:
		return cached
	var m := clampi(radius + border_w + 2, 4, 30)
	var st := _build_box(_render_gradient(top, mid, bottom, rim, radius, border_w), float(m), cm, false)
	_box_cache[key] = st
	return st

static func velvet_panel(top: Color, bottom: Color, radius: int, rim: Color = GOLD_DEEP, border_w: int = 2) -> StyleBoxTexture:
	return velvet_panel_cm(top, bottom, radius, rim, border_w, Vector4.ZERO)

# v196: ОДНОРОДНАЯ матовая подложка панелей. Раньше центр подложки ТАЙЛИЛСЯ 64-пиксельной
# текстурой шума (StyleBoxTexture, AXIS_STRETCH_MODE_TILE, поля среза 16 px — повтор 32×32):
# на панели действий и каталога карт были видны повторяющиеся квадраты. Теперь это
# StyleBoxFlat одного цвета CLOTH с матовой рамкой neutral_rim: без текстуры, без тайлинга
# и швов при любом размере окна и прокрутке. Радиус, рамка и content margins — прежние;
# _render_cloth/_cloth_shade остаются в файле (не удаляются), но подложки их больше не используют.
static func cloth_panel_cm(radius: int, rim: Color, border_w: int, cm: Vector4) -> StyleBox:
	var r := clampi(radius, 2, 13)
	var bw := clampi(border_w, 1, 3)
	var neutral_rim := rim.lerp(Color(0.150, 0.150, 0.160), 0.82)
	var key := "cloth_flat|%d|%d|%s|%s" % [r, bw, neutral_rim.to_html(), str(cm)]
	var cached := _box_cache.get(key) as StyleBoxFlat
	if cached != null:
		return cached
	var sb := StyleBoxFlat.new()
	sb.bg_color = CLOTH
	sb.set_corner_radius_all(r)
	sb.set_border_width_all(bw)
	sb.border_color = neutral_rim
	sb.set_border_blend(true)
	sb.anti_aliasing = true
	sb.content_margin_left = cm.x
	sb.content_margin_top = cm.y
	sb.content_margin_right = cm.z
	sb.content_margin_bottom = cm.w
	_box_cache[key] = sb
	return sb

# v196: тип возврата — StyleBox (однородная заливка, см. cloth_panel_cm).
static func cloth_panel(radius: int = 14, rim: Color = GOLD_DEEP, border_w: int = 2) -> StyleBox:
	return cloth_panel_cm(radius, rim, border_w, Vector4.ZERO)

static func badge_plate(fill: Color, rim: Color, radius: int = 8) -> StyleBoxTexture:
	var key := "b|%s|%s|%d" % [fill.to_html(), rim.to_html(), radius]
	var cached := _box_cache.get(key) as StyleBoxTexture
	if cached != null:
		return cached
	var m := clampi(radius + 4, 4, 30)
	var st := _build_box(_render_gradient(fill.lightened(0.16), fill, fill.darkened(0.22), rim, radius, 2), float(m), Vector4(3, 3, 3, 3), false)
	_box_cache[key] = st
	return st

static func frame_plate(fill: Color, rim: Color, radius: int = 14, border_w: int = 3) -> StyleBoxTexture:
	var key := "f|%s|%s|%d|%d" % [fill.to_html(), rim.to_html(), radius, border_w]
	var cached := _box_cache.get(key) as StyleBoxTexture
	if cached != null:
		return cached
	var m := clampi(radius + border_w + 2, 4, 30)
	var st := _build_box(_render_gradient(fill.lightened(0.10), fill, fill.darkened(0.18), rim, radius, border_w), float(m), Vector4.ZERO, false)
	_box_cache[key] = st
	return st

static func frame_ring(rim: Color, radius: int = 14, border_w: int = 3) -> StyleBoxTexture:
	var clear := Color(0, 0, 0, 0)
	var key := "r|%s|%d|%d" % [rim.to_html(), radius, border_w]
	var cached := _box_cache.get(key) as StyleBoxTexture
	if cached != null:
		return cached
	var m := clampi(radius + border_w + 2, 4, 30)
	var st := _build_box(_render_gradient(clear, clear, clear, rim, radius, border_w), float(m), Vector4.ZERO, false)
	_box_cache[key] = st
	return st

static func hairline_ring(rim: Color, radius: int = 10) -> StyleBoxTexture:
	return frame_ring(rim, radius, 1)

static func scrim_texture(top: bool) -> GradientTexture2D:
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(0, 0, 0, 1), Color(0, 0, 0, 0)]) if top else PackedColorArray([Color(0, 0, 0, 0), Color(0, 0, 0, 1)])
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.fill_from = Vector2(0, 0)
	tex.fill_to = Vector2(0, 1)
	tex.width = 4
	tex.height = 64
	return tex

# ---------- глянец карт здесь БОЛЬШЕ НЕ СОЗДАЁТСЯ ----------
# Совместимость имён: любой старый вызов теперь только СНИМАЕТ глянец с карты
# (он живёт на панелях значков — см. Card.gd, CardGlossOverlay/BadgeGloss).
static func attach_gloss(card: Control) -> void:
	if not is_instance_valid(card):
		return
	var old := card.get_node_or_null("CardGloss")
	if old != null:
		old.queue_free()

static func attach_card_gloss(card: Control, _enemy: bool = false) -> void:
	attach_gloss(card)

static func attach_card_frame(card: Control, _enemy: bool = false) -> void:
	attach_gloss(card)

# ---------- ФОН КАБИНЕТА: чёрная матовая ткань, БЕЗ УЗОРА ----------
class RoomBackdrop extends Control:
	static var _fabric: Texture2D = null

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		if _fabric == null:
			_fabric = _build_fabric()
		var grad := Gradient.new()
		grad.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
		grad.colors = PackedColorArray([Color(0.052, 0.052, 0.058), Color(0.024, 0.024, 0.028), Color(0.010, 0.010, 0.012)])
		var grad_tex := GradientTexture2D.new()
		grad_tex.gradient = grad
		grad_tex.fill_from = Vector2(0, 0)
		grad_tex.fill_to = Vector2(0, 1)
		grad_tex.width = 8
		grad_tex.height = 256
		var base := TextureRect.new()
		base.texture = grad_tex
		base.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		base.stretch_mode = TextureRect.STRETCH_SCALE
		base.mouse_filter = Control.MOUSE_FILTER_IGNORE
		base.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		add_child(base)
		var weave := TextureRect.new()
		weave.texture = _fabric
		weave.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		weave.stretch_mode = TextureRect.STRETCH_TILE
		weave.mouse_filter = Control.MOUSE_FILTER_IGNORE
		weave.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		add_child(weave)
		var vig := Gradient.new()
		vig.colors = PackedColorArray([Color(0, 0, 0, 0), Color(0, 0, 0, 0.52)])
		var vig_tex := GradientTexture2D.new()
		vig_tex.gradient = vig
		vig_tex.fill = GradientTexture2D.FILL_RADIAL
		vig_tex.fill_from = Vector2(0.5, 0.44)
		vig_tex.fill_to = Vector2(0.5, 1.05)
		vig_tex.width = 256
		vig_tex.height = 256
		var vignette := TextureRect.new()
		vignette.texture = vig_tex
		vignette.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		vignette.stretch_mode = TextureRect.STRETCH_SCALE
		vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vignette.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		add_child(vignette)

	static func _rand(x: int, y: int) -> float:
		var s := sin(float(x) * 12.9898 + float(y) * 78.233) * 43758.5453
		return s - floor(s)

	static func _noise(px: float, py: float, cell: float, period: int) -> float:
		var gx := px / cell
		var gy := py / cell
		var x0 := int(floor(gx))
		var y0 := int(floor(gy))
		var fx := gx - float(x0)
		var fy := gy - float(y0)
		var ux := fx * fx * (3.0 - 2.0 * fx)
		var uy := fy * fy * (3.0 - 2.0 * fy)
		var ax := posmod(x0, period)
		var ay := posmod(y0, period)
		var bx := posmod(x0 + 1, period)
		var by := posmod(y0 + 1, period)
		return lerpf(lerpf(_rand(ax, ay), _rand(bx, ay), ux), lerpf(_rand(ax, by), _rand(bx, by), ux), uy)

	# v185: только шум + зерно. Тайлится 1:1 — ни узора, ни разводов.
	static func _build_fabric() -> Texture2D:
		var S := 64
		var bytes := PackedByteArray()
		bytes.resize(S * S * 4)
		bytes.fill(0)
		for y in S:
			for x in S:
				var n1 := _noise(float(x), float(y), 8.0, 8)
				var n2 := _noise(float(x), float(y), 4.0, 16)
				var grain := _rand(x + 57, y + 193)
				var shade := (n1 - 0.5) * 0.022 + (n2 - 0.5) * 0.011 + (grain - 0.5) * 0.008
				var v := clampf(0.030 + shade, 0.0, 1.0)
				var c := clampi(int(v * 255.0), 0, 255)
				var idx := (y * S + x) * 4
				bytes[idx] = c
				bytes[idx + 1] = c
				bytes[idx + 2] = c
				bytes[idx + 3] = 255
		return ImageTexture.create_from_image(Image.create_from_data(S, S, false, Image.FORMAT_RGBA8, bytes))

# ---------- ПОДКЛАДКИ: матовое сукно, content margins сохраняются ----------
static func style_panel(panel: PanelContainer, accent: Color = GOLD_DEEP, radius: int = 14) -> void:
	if not is_instance_valid(panel):
		return
	for legacy_name in ["VelvetTrim", "VelvetSheen", "VelvetPanelSheen"]:
		var legacy := panel.get_node_or_null(NodePath(legacy_name))
		if legacy != null:
			legacy.queue_free()
	var cm := Vector4.ZERO
	var old := panel.get_theme_stylebox("panel")
	if old != null:
		cm = Vector4(old.content_margin_left, old.content_margin_top, old.content_margin_right, old.content_margin_bottom)
	panel.add_theme_stylebox_override("panel", cloth_panel_cm(radius, accent, 2, cm))
	panel.set_meta("tm_skip", true)

static func style_room_panel(panel: PanelContainer, accent: Color = GOLD_DEEP, radius: int = 14) -> void:
	style_panel(panel, accent, radius)

# ---------- ТЕМА (кнопки/вкладки/поля — прежний бархат с золотом) ----------
static func _decorate(t: Theme) -> void:
	t.set_color("font_color", "Label", CHAMPAGNE)
	t.set_color("font_color", "RichTextLabel", CHAMPAGNE)
	var btn_cm := Vector4(14, 8, 14, 8)
	var btn_normal := velvet_panel_cm(VELVET_WARM, VELVET_MID, 9, GOLD_DEEP, 1, btn_cm)
	var btn_hover := velvet_panel_cm(Color(0.135, 0.130, 0.148), VELVET_MID, 9, GOLD, 1, btn_cm)
	var btn_pressed := velvet_panel_cm(VELVET_MID, VELVET_LO, 9, GOLD_DEEP, 1, btn_cm)
	for btn_type in ["Button", "OptionButton"]:
		t.set_stylebox("normal", btn_type, btn_normal)
		t.set_stylebox("hover", btn_type, btn_hover)
		t.set_stylebox("pressed", btn_type, btn_pressed)
		t.set_stylebox("disabled", btn_type, flat(VELVET_LO, Color(0.20, 0.19, 0.17), 9, 1, btn_cm))
		t.set_stylebox("focus", btn_type, flat(Color(0, 0, 0, 0), GOLD, 9, 1, btn_cm))
		t.set_color("font_color", btn_type, CHAMPAGNE)
		t.set_color("font_hover_color", btn_type, GOLD_HI)
		t.set_color("font_pressed_color", btn_type, GOLD)
		t.set_color("font_focus_color", btn_type, CHAMPAGNE)
		t.set_color("font_disabled_color", btn_type, FAINT)
	var in_cm := Vector4(10, 6, 10, 6)
	for input_type in ["LineEdit", "TextEdit"]:
		t.set_stylebox("normal", input_type, flat(ONYX, GOLD_DEEP, 7, 1, in_cm))
		t.set_stylebox("focus", input_type, flat(Color(0, 0, 0, 0), GOLD, 7, 1, in_cm))
		t.set_stylebox("read_only", input_type, flat(Color(0.024, 0.024, 0.028), Color(0.20, 0.19, 0.17), 7, 1, in_cm))
		t.set_color("font_color", input_type, CHAMPAGNE)
		t.set_color("caret_color", input_type, GOLD_HI)
		t.set_color("selection_color", input_type, Color(GOLD.r, GOLD.g, GOLD.b, 0.30))
	t.set_color("font_placeholder_color", "LineEdit", MUTED)
	t.set_color("clear_button_color", "LineEdit", MUTED)
	t.set_color("clear_button_color_pressed", "LineEdit", GOLD_HI)
	t.set_stylebox("panel", "PopupMenu", velvet_panel(VELVET_MID, VELVET_LO, 8, GOLD_DEEP, 1))
	t.set_stylebox("hover", "PopupMenu", flat(Color(GOLD.r, GOLD.g, GOLD.b, 0.16), Color(0, 0, 0, 0), 5))
	t.set_color("font_color", "PopupMenu", CHAMPAGNE)
	t.set_color("font_hover_color", "PopupMenu", GOLD_HI)
	t.set_constant("v_separation", "PopupMenu", 6)
	var tab_cm := Vector4(14, 8, 14, 8)
	var tab_sel := flat(VELVET_WARM, Color(0, 0, 0, 0), 8, 0, tab_cm)
	tab_sel.corner_radius_bottom_left = 0
	tab_sel.corner_radius_bottom_right = 0
	tab_sel.border_width_bottom = 2
	tab_sel.border_color = GOLD
	var tab_un := flat(VELVET_LO, Color(0, 0, 0, 0), 8, 0, tab_cm)
	tab_un.corner_radius_bottom_left = 0
	tab_un.corner_radius_bottom_right = 0
	var tab_hov := flat(VELVET_MID, Color(0, 0, 0, 0), 8, 0, tab_cm)
	tab_hov.corner_radius_bottom_left = 0
	tab_hov.corner_radius_bottom_right = 0
	t.set_stylebox("tab_selected", "TabContainer", tab_sel)
	t.set_stylebox("tab_unselected", "TabContainer", tab_un)
	t.set_stylebox("tab_hovered", "TabContainer", tab_hov)
	t.set_stylebox("tab_disabled", "TabContainer", tab_un)
	t.set_stylebox("tab_focus", "TabContainer", StyleBoxEmpty.new())
	t.set_stylebox("panel", "TabContainer", cloth_panel_cm(10, GOLD_DEEP, 1, Vector4.ZERO))
	t.set_color("font_selected_color", "TabContainer", GOLD_HI)
	t.set_color("font_unselected_color", "TabContainer", MUTED)
	t.set_color("font_hovered_color", "TabContainer", CHAMPAGNE)
	t.set_constant("tab_separation", "TabContainer", 4)
	for bar_type in ["VScrollBar", "HScrollBar"]:
		t.set_stylebox("scroll", bar_type, flat(Color(0.018, 0.018, 0.022), Color(0, 0, 0, 0), 5))
		t.set_stylebox("grabber", bar_type, flat(GOLD_DEEP, Color(0, 0, 0, 0), 5))
		t.set_stylebox("grabber_highlight", bar_type, flat(GOLD, Color(0, 0, 0, 0), 5))
		t.set_stylebox("grabber_pressed", bar_type, flat(GOLD_HI, Color(0, 0, 0, 0), 5))
		t.set_stylebox("scroll_focus", bar_type, StyleBoxEmpty.new())
	var sep := StyleBoxLine.new()
	sep.color = Color(GOLD.r, GOLD.g, GOLD.b, 0.22)
	sep.thickness = 1
	t.set_stylebox("separator", "HSeparator", sep)
	t.set_stylebox("separator", "VSeparator", sep)
	t.set_color("font_color", "CheckBox", CHAMPAGNE)
	t.set_color("font_hover_color", "CheckBox", GOLD_HI)
	t.set_color("font_pressed_color", "CheckBox", GOLD_HI)
	t.set_color("font_hover_pressed_color", "CheckBox", GOLD_HI)
	t.set_stylebox("panel", "TooltipPanel", flat(VELVET_MID, GOLD_DEEP, 6, 1, Vector4(8, 6, 8, 6)))
	t.set_color("font_color", "TooltipLabel", CHAMPAGNE)
	t.set_font_size("font_size", "TooltipLabel", 12)
	t.set_stylebox("panel", "ItemList", flat(ONYX, GOLD_DEEP, 6, 1))
	t.set_stylebox("hovered", "ItemList", flat(Color(GOLD.r, GOLD.g, GOLD.b, 0.10), Color(0, 0, 0, 0), 5))
	t.set_stylebox("selected", "ItemList", flat(Color(GOLD.r, GOLD.g, GOLD.b, 0.22), GOLD_DEEP, 5, 1))
	t.set_stylebox("selected_focus", "ItemList", flat(Color(GOLD.r, GOLD.g, GOLD.b, 0.22), GOLD, 5, 1))
	t.set_color("font_color", "ItemList", CHAMPAGNE)
	t.set_color("font_selected_color", "ItemList", GOLD_HI)
	var win_sb := flat(Color(0.036, 0.036, 0.043), GOLD_DEEP, 10, 1, Vector4(12, 12, 12, 12))
	t.set_stylebox("embedded_border", "Window", win_sb)
	t.set_stylebox("embedded_unfocused_border", "Window", win_sb)
	t.set_stylebox("panel", "Window", win_sb)
	t.set_color("title_color", "Window", CHAMPAGNE)

static func decorate_theme(t: Theme) -> void:
	if t != null:
		_decorate(t)

static func build_theme(base: Theme) -> Theme:
	var t := base if base != null else Theme.new()
	_decorate(t)
	return t

# ---------- применение к кабинету (идемпотентно) ----------
static func refresh_room(room: Control) -> void:
	if not is_instance_valid(room) or not room.is_inside_tree():
		return
	if _theme_cache == null:
		var base: Theme = room.theme.duplicate() as Theme if room.theme != null else Theme.new()
		_theme_cache = build_theme(base)
	room.theme = _theme_cache
	for child in room.get_children():
		if child is ColorRect and (child as ColorRect).z_index == -10:
			var bg := child as ColorRect
			bg.color = NOIR
			for legacy in bg.get_children():
				if legacy is CanvasItem and legacy.name != "VelvetBackdrop":
					(legacy as CanvasItem).visible = false
			if not bg.has_node("VelvetBackdrop"):
				var backdrop := RoomBackdrop.new()
				backdrop.name = "VelvetBackdrop"
				bg.add_child(backdrop)
			break
	var pending: Array[Node] = [room]
	while not pending.is_empty():
		var node: Node = pending.pop_back()
		for child in node.get_children():
			pending.append(child)
		if node is PanelContainer:
			var panel := node as PanelContainer
			if panel.has_meta("tile_style"):
				continue
			var sb := panel.get_theme_stylebox("panel")
			if sb is StyleBoxFlat and (sb as StyleBoxFlat).bg_color.a < 0.02:
				continue
			style_panel(panel, GOLD_DEEP, 14)
		elif node is ScrollContainer:
			var sc := node as ScrollContainer
			for bar in [sc.get_v_scroll_bar(), sc.get_h_scroll_bar()]:
				if not is_instance_valid(bar):
					continue
				bar.custom_minimum_size = Vector2(10, 10)
				bar.add_theme_stylebox_override("scroll", flat(Color(0.018, 0.018, 0.022), Color(0, 0, 0, 0), 5))
				bar.add_theme_stylebox_override("grabber", flat(GOLD_DEEP, Color(0, 0, 0, 0), 5))
				bar.add_theme_stylebox_override("grabber_highlight", flat(GOLD, Color(0, 0, 0, 0), 5))
				bar.add_theme_stylebox_override("grabber_pressed", flat(GOLD_HI, Color(0, 0, 0, 0), 5))
				bar.add_theme_stylebox_override("scroll_focus", StyleBoxEmpty.new())

static func install(host: Node) -> void:
	if not is_instance_valid(host):
		return
	var tree := host.get_tree()
	if tree == null or tree.has_meta("velvet_watched"):
		return
	tree.set_meta("velvet_watched", true)
	tree.node_added.connect(_on_node_added)

static func _on_node_added(node: Node) -> void:
	if not (node is Control):
		return
	if node.has_method("set_display_size") and node.has_method("update_stats"):
		_dress_card.call_deferred(node)
	elif node.has_method("_refresh_bench") and node.has_signal("closed"):
		refresh_room.call_deferred(node)
	elif node.name == "CardActionsPopup":
		refresh_room.call_deferred(node)

static func _dress_card(card: Control) -> void:
	if not is_instance_valid(card) or not card.is_inside_tree():
		return
	# Глянец карты не создаём: Card.gd сама вешает его на панели значков.
	if not card.has_method("_ensure_gloss"):
		attach_gloss(card)
	if card.mouse_filter == Control.MOUSE_FILTER_IGNORE:
		card.set_process(false)
		card.set_process_input(false)
		card.set_physics_process(false)
