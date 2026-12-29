# v43: TAB-отступы по всему проекту — исправление «Parse Error: Used space character for indentation instead of tab».
extends Control
## FragmentShadeOverlay — прозрачная накладка поверх карты в списках.
## Делит карту на 5 частей 4 диагональными линиями (снизу вверх).
## Сколько фрагментов карты есть у игрока — столько НИЖНИХ частей остаются
## светлыми (видна обложка), остальные части затемняются.
## Если карта принадлежит игроку целиком, накладка не используется.
##
## Здесь же живут статические функции геометрии диагональных частей:
## ими пользуется CardFragmentsFX, чтобы фрагменты в анимациях измельчения
## и сборки совпадали с разметкой на картах в списках.

const BAND_COUNT := 5
const BAND_SLOPE := 26.0 # Насколько линия поднимается вправо (в пикселях).
const DARK_COLOR := Color(0.012, 0.014, 0.022, 0.82)
const LINE_COLOR := Color(1.0, 1.0, 1.0, 0.26)
const NEXT_LINE_COLOR := Color(1.0, 1.0, 1.0, 0.5)

var fragments_visible: int = 0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true

func setup_shading(fragments: int) -> void:
	fragments_visible = clampi(fragments, 0, BAND_COUNT)
	queue_redraw()

func _draw() -> void:
	var card_size := size
	if card_size.x <= 1.0 or card_size.y <= 1.0:
		return
	# v33: тёмные части рисуются с ЗАПАСОМ 2px за края карты (обрезается
	# clip_contents). Раньше растеризация полигона оставляла у правого и
	# верхнего края светлую щель — «тёмные фрагменты не полностью
	# перекрывают карту». Точки на внутренних границах не сдвигаются:
	# разметка полос остаётся точно той же (совпадает с анимацией
	# CardFragmentsFX).
	var edge_overshoot := 2.0
	for band in range(BAND_COUNT):
		if band < fragments_visible:
			continue
		var polygon := band_polygon_points(card_size, band, BAND_SLOPE)
		var inflated := PackedVector2Array()
		for point in polygon:
			var adjusted := Vector2(point)
			if adjusted.x <= 0.0:
				adjusted.x = -edge_overshoot
			elif adjusted.x >= card_size.x:
				adjusted.x = card_size.x + edge_overshoot
			if adjusted.y <= 0.0:
				adjusted.y = -edge_overshoot
			elif adjusted.y >= card_size.y:
				adjusted.y = card_size.y + edge_overshoot
			inflated.append(adjusted)
		draw_polygon(inflated, PackedColorArray([DARK_COLOR, DARK_COLOR, DARK_COLOR, DARK_COLOR]))
	# Диагональные линии-разделители частей.
	var next_boundary := clampi(fragments_visible, 0, BAND_COUNT - 1) # граница над верхней светлой частью
	for k in range(1, BAND_COUNT):
		var line_points := band_boundary_line(card_size, k, BAND_SLOPE)
		draw_line(line_points[0], line_points[1], NEXT_LINE_COLOR if k == next_boundary else LINE_COLOR, 1.6, true)

# --- Геометрия диагональных частей (общая для накладки и анимаций) ----------

static func band_boundary_line(card_size: Vector2, boundary_index: int, slope: float = BAND_SLOPE) -> PackedVector2Array:
	# Граница k (1..4): точка на ЛЕВОМ крае y = h*(5-k)/5, на ПРАВОМ крае
	# на slope пикселей выше. Границы делят карту на 5 частей.
	var clamped := clampi(boundary_index, 0, BAND_COUNT)
	var y_left := card_size.y * float(BAND_COUNT - clamped) / float(BAND_COUNT)
	var y_right := y_left - slope
	var result := PackedVector2Array()
	result.append(Vector2(0.0, y_left))
	result.append(Vector2(card_size.x, y_right))
	return result

static func band_polygon_points(card_size: Vector2, band_from_bottom: int, slope: float = BAND_SLOPE) -> PackedVector2Array:
	# Часть band_from_bottom (0 — самая нижняя, 4 — самая верхняя).
	# Каждая часть — четырёхугольник между двумя соседними границами;
	# крайние части ограничены нижним/верхним краем карты.
	var lower := clampi(band_from_bottom, 0, BAND_COUNT - 1)
	var upper := lower + 1
	var polygon := PackedVector2Array()
	if lower == 0:
		var bottom_line := band_boundary_line(card_size, 1, slope)
		polygon.append(Vector2(0.0, card_size.y))
		polygon.append(Vector2(card_size.x, card_size.y))
		polygon.append(bottom_line[1])
		polygon.append(bottom_line[0])
	elif upper == BAND_COUNT:
		var top_line := band_boundary_line(card_size, BAND_COUNT - 1, slope)
		polygon.append(top_line[0])
		polygon.append(top_line[1])
		polygon.append(Vector2(card_size.x, 0.0))
		polygon.append(Vector2(0.0, 0.0))
	else:
		var lower_line := band_boundary_line(card_size, lower, slope)
		var upper_line := band_boundary_line(card_size, upper, slope)
		polygon.append(lower_line[0])
		polygon.append(lower_line[1])
		polygon.append(upper_line[1])
		polygon.append(upper_line[0])
	return polygon

static func polygon_centroid(polygon: PackedVector2Array) -> Vector2:
	# Среднее вершин — для простых четырёхугольников этого достаточно.
	var sum := Vector2.ZERO
	if polygon.is_empty():
		return sum
	for point in polygon:
		sum += point
	return sum / float(polygon.size())

static func polygon_bounds(polygon: PackedVector2Array) -> Rect2:
	if polygon.is_empty():
		return Rect2()
	var minimum := polygon[0]
	var maximum := polygon[0]
	for point in polygon:
		minimum = minimum.min(point)
		maximum = maximum.max(point)
	return Rect2(minimum, maximum - minimum)
