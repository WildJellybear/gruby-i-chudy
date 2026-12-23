extends PanelContainer
class_name MessageBox
## Visual component for a single message; configure after adding it to the tree.
## Owns layout and opacity animations, not positioning, lifetime or input.

@onready var content: HBoxContainer = $Content
@onready var icon_container: PanelContainer = $Content/IconContainer
@onready var icon_texture: TextureRect = $Content/IconContainer/IconTexture
@onready var icon_label: Label = $Content/IconContainer/IconLabel
@onready var message_label: Label = $Content/MessageLabel

var _preset: MessagePreset
var _visibility_alpha: float = 1.0
var _priority_alpha: float = 1.0
var _priority_target: float = 1.0

var _fade_tween: Tween
var _priority_tween: Tween
var _closing: bool = false


## Configures the appearance and content of the message.
func configure(
	preset: MessagePreset,
	message: String = ""
) -> void:
	_preset = preset

	message_label.text = (
		preset.default_text if message.is_empty() else message
	)

	_apply_style()
	_apply_icon()
	_update_text_width()
	_update_opacity()


## Applies colors, borders and spacing.
func _apply_style() -> void:
	var panel := StyleBoxFlat.new()

	panel.bg_color = _preset.background_color
	panel.border_color = _preset.border_color

	panel.set_border_width_all(_preset.border_width)
	panel.set_corner_radius_all(_preset.corner_radius)

	panel.content_margin_left = _preset.padding
	panel.content_margin_right = _preset.padding
	panel.content_margin_top = _preset.padding
	panel.content_margin_bottom = _preset.padding

	add_theme_stylebox_override("panel", panel)

	content.add_theme_constant_override(
		"separation", _preset.separation
	)

	message_label.add_theme_color_override(
		"font_color", _preset.text_color
	)

	message_label.add_theme_font_size_override(
		"font_size", _preset.font_size
	)

	var circle := StyleBoxFlat.new()
	circle.bg_color = _preset.icon_background_color
	circle.set_corner_radius_all(
		roundi(_preset.icon_size / 2.0)
	)

	circle.content_margin_left = 0.0
	circle.content_margin_right = 0.0
	circle.content_margin_top = 0.0
	circle.content_margin_bottom = 0.0

	icon_container.add_theme_stylebox_override(
		"panel", circle
	)

	icon_container.custom_minimum_size = Vector2(
		_preset.icon_size,
		_preset.icon_size
	)

	icon_label.add_theme_color_override(
		"font_color", _preset.icon_color
	)

	icon_label.add_theme_font_size_override(
		"font_size", _preset.font_size
	)

	icon_texture.modulate = _preset.icon_color


## Displays an action key, texture or text symbol.
func _apply_icon() -> void:
	var action_text := _get_action_text(_preset.input_action)
	var symbol := action_text if not action_text.is_empty() else _preset.icon_text
	var use_texture := action_text.is_empty() and _preset.icon_texture != null

	icon_texture.texture = _preset.icon_texture
	icon_texture.visible = use_texture

	icon_label.text = symbol
	icon_label.visible = not use_texture and not symbol.is_empty()

	icon_container.visible = (
		icon_texture.visible or icon_label.visible
	)


## Returns the current keyboard binding for an input action.
func _get_action_text(action: StringName) -> String:
	if action == &"" or not InputMap.has_action(action):
		return ""

	for event in InputMap.action_get_events(action):
		if event is InputEventKey:
			if event.physical_keycode != 0:
				return OS.get_keycode_string(
					DisplayServer.keyboard_get_keycode_from_physical(
						event.physical_keycode
					)
				)

			return OS.get_keycode_string(event.keycode)

	return ""


## Limits message width without forcing short messages to expand.
func _update_text_width() -> void:
	var available_width: float = (
		_preset.max_width - _preset.padding * 2.0
	)

	if icon_container.visible:
		available_width -= (
			icon_container.get_combined_minimum_size().x
			+ _preset.separation
		)

	available_width = maxf(32.0, available_width)

	message_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	message_label.custom_minimum_size = Vector2.ZERO

	var font: Font = message_label.get_theme_font("font")
	var font_size: int = _preset.font_size
	var text_width: float = 0.0

	for line in message_label.text.split("\n"):
		text_width = maxf(
			text_width,
			font.get_string_size(
				line,
				HORIZONTAL_ALIGNMENT_LEFT,
				-1,
				font_size
			).x
		)

	if text_width > available_width:
		message_label.autowrap_mode = (
			TextServer.AUTOWRAP_WORD_SMART
		)

		message_label.custom_minimum_size.x = available_width

	reset_size()


## Starts the fade-in animation.
func fade_in() -> void:
	if _closing:
		return

	_visibility_alpha = 0.0
	_update_opacity()
	_animate_visibility(1.0)


## Fades out and removes the message.
func dismiss() -> void:
	if _closing:
		return

	_closing = true

	var tween := _animate_visibility(0.0)
	tween.tween_callback(queue_free)


## Returns whether the message is fading out before deletion.
func is_closing() -> bool:
	return _closing


## Sets the priority multiplier independently of the fade animation.
func set_priority_opacity(alpha: float) -> void:
	var target := clampf(alpha, 0.0, 1.0)

	if is_equal_approx(target, _priority_target):
		return

	_priority_target = target

	if _priority_tween:
		_priority_tween.kill()

	_priority_tween = create_tween()

	_priority_tween.tween_method(
		_set_priority_alpha,
		_priority_alpha,
		target,
		0.1
	)


func _animate_visibility(target: float) -> Tween:
	if _fade_tween:
		_fade_tween.kill()

	_fade_tween = create_tween()

	_fade_tween.tween_method(
		_set_visibility_alpha,
		_visibility_alpha,
		target,
		_preset.fade_duration
	)

	return _fade_tween


func _set_visibility_alpha(value: float) -> void:
	_visibility_alpha = value
	_update_opacity()


func _set_priority_alpha(value: float) -> void:
	_priority_alpha = value
	_update_opacity()


func _update_opacity() -> void:
	modulate.a = (
		_preset.opacity
		* _visibility_alpha
		* _priority_alpha
	)
