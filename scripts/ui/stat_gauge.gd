@tool
class_name StatGauge
extends Control

@export var title: String = "Stat":
	set(v):
		title = v
		_refresh_size()

@export var max_value: float = 100.0:
	set(v):
		max_value = maxf(v, 0.001)
		value = value

@export var value: float = 100.0:
	set = set_value

## Diameter of the circle in pixels. The whole control is a bit taller (title).
@export var diameter: float = 64.0:
	set(v):
		diameter = maxf(v, 8.0)
		_refresh_size()

@export_group("Look")
@export var fill_color: Color = Color(0.35, 0.85, 0.4)
@export var track_color: Color = Color(0.0, 0.0, 0.0, 0.5)
@export var background_color: Color = Color(0.08, 0.08, 0.1, 0.8)
@export var text_color: Color = Color(1, 1, 1)
@export var outline_color: Color = Color(0, 0, 0)
@export_range(0.05, 0.4) var ring_width_ratio: float = 0.14

@export_group("Low or Depleted")

@export_range(0.0, 1.0) var low_threshold: float = 0.25

@export var depleted_color: Color = Color(0.95, 0.15, 0.15)

@export var depleted_text: String = "!"

@export var pulse_speed: float = 1.5
@export var shake_duration: float = 0.4
@export var shake_strength: float = 3.0

@export_group("Animation")
@export var animate_changes: bool = true
@export var animation_duration: float = 0.3

var _shown_ratio: float = 1.0
var _is_depleted: bool = false
var _pulse_time: float = 0.0
var _shake_time: float = 0.0
var _ratio_tween: Tween


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shown_ratio = get_ratio()
	_is_depleted = value <= 0.0
	_refresh_size()
	_update_processing()


func set_value(v: float) -> void:
	value = clampf(v, 0.0, max_value)
	var target := get_ratio()

	if not is_node_ready() or Engine.is_editor_hint() or not animate_changes:
		_shown_ratio = target
	else:
		if _ratio_tween:
			_ratio_tween.kill()
		_ratio_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_ratio_tween.tween_method(_set_shown_ratio, _shown_ratio, target, animation_duration)

	var now_depleted := value <= 0.0
	if now_depleted != _is_depleted:
		_is_depleted = now_depleted
		_pulse_time = 0.0
		if _is_depleted and is_node_ready():
			_shake_time = shake_duration
		_update_processing()

	queue_redraw()


func get_ratio() -> float:
	return value / max_value


func is_depleted() -> bool:
	return _is_depleted

func get_size_for_diameter(d: float) -> Vector2:
	var font := get_theme_default_font()
	var title_size := font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, _title_font_size(d))
	return Vector2(maxf(d, title_size.x + 4.0), d + _title_height(d))


func _process(delta: float) -> void:
	_pulse_time += delta
	_shake_time = maxf(_shake_time - delta, 0.0)
	queue_redraw()
	if not _is_depleted and _shake_time <= 0.0:
		_update_processing()

func _update_processing() -> void:
	set_process(not Engine.is_editor_hint() and (_is_depleted or _shake_time > 0.0))

func _set_shown_ratio(r: float) -> void:
	_shown_ratio = r
	queue_redraw()

func _refresh_size() -> void:
	if not is_inside_tree():
		return
	custom_minimum_size = get_size_for_diameter(diameter)
	reset_size()
	queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_ENTER_TREE or what == NOTIFICATION_THEME_CHANGED:
		_refresh_size()

func _title_font_size(d: float) -> int:
	return maxi(8, roundi(d * 0.17))

func _title_height(d: float) -> float:
	return get_theme_default_font().get_height(_title_font_size(d)) + 2.0

func _draw() -> void:
	var font := get_theme_default_font()
	var r := diameter * 0.5
	var ring_w := diameter * ring_width_ratio
	var ring_r := r - ring_w * 0.5
	var center := Vector2(size.x * 0.5, r)
	if _shake_time > 0.0:
		var k := _shake_time / shake_duration
		center.x += sin(_shake_time * 70.0) * shake_strength * k
	var pulse := 0.5 + 0.5 * sin(_pulse_time * TAU * pulse_speed)
	if _is_depleted:
		draw_circle(center, r + ring_w * (0.3 + 0.5 * pulse), Color(depleted_color, 0.15 + 0.25 * pulse), true, -1.0, true)

	draw_circle(center, r - ring_w * 0.5, background_color, true, -1.0, true)
	draw_arc(center, ring_r, 0.0, TAU, 64, track_color, ring_w, true)

	if _shown_ratio > 0.0:
		var start := -PI * 0.5
		var points := maxi(8, ceili(64 * _shown_ratio))
		draw_arc(center, ring_r, start, start + TAU * _shown_ratio, points, _current_fill_color(), ring_w, true)

	if _is_depleted:
		draw_arc(center, ring_r, 0.0, TAU, 64, Color(depleted_color, 0.4 + 0.6 * pulse), ring_w * 0.6, true)

	var center_text: String
	var center_color := text_color
	var center_fs := maxi(8, roundi(diameter * 0.24))
	if _is_depleted:
		center_text = depleted_text
		center_color = text_color.lerp(depleted_color, pulse)
		center_fs = maxi(8, roundi(diameter * 0.22 * (1.0 + 0.08 * pulse)))
	else:
		center_text = "%d%%" % ceili(_shown_ratio * 100.0 - 0.001)
	_draw_centered_text(font, center_text, center, center_fs, center_color)

	var title_fs := _title_font_size(diameter)
	var title_color := text_color.lerp(depleted_color, pulse) if _is_depleted else text_color
	var title_center := Vector2(size.x * 0.5, diameter + _title_height(diameter) * 0.5)
	_draw_centered_text(font, title, title_center, title_fs, title_color)


func _current_fill_color() -> Color:
	var ratio := get_ratio()
	if low_threshold <= 0.0 or ratio >= low_threshold:
		return fill_color
	return depleted_color.lerp(fill_color, ratio / low_threshold)


func _draw_centered_text(font: Font, text: String, center: Vector2, font_size: int, color: Color) -> void:
	var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var baseline := Vector2(
		center.x - w * 0.5,
		center.y + (font.get_ascent(font_size) - font.get_descent(font_size)) * 0.5
	)
	var outline := maxi(2, font_size / 6)
	draw_string_outline(font, baseline, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, outline, outline_color)
	draw_string(font, baseline, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
