extends Node
## Autoload that creates messages, manages their lifetime and owns UI layers.
## Global notifications stack above inventory; world messages are positioned by callers.
## Interaction selection belongs to InteractionManager.

const MESSAGE_BOX_SCENE: PackedScene = preload(
	"res://scenes/ui/message_box.tscn"
)

const DEFAULT_PRESET: MessagePreset = preload(
	"res://resources/messages/presets/default.tres"
)

const ERROR_PRESET: MessagePreset = preload(
	"res://resources/messages/presets/error.tres"
)

const WARNING_PRESET: MessagePreset = preload(
	"res://resources/messages/presets/warning.tres"
)

const SUCCESS_PRESET: MessagePreset = preload(
	"res://resources/messages/presets/success.tres"
)

const INTERACTION_PRESET: MessagePreset = preload(
	"res://resources/messages/presets/interaction.tres"
)

const MAX_GLOBAL_MESSAGES: int = 3
const BOTTOM_MARGIN: float = 24.0

var _global_messages: VBoxContainer
var _world_messages: Control


func _ready() -> void:
	var layer := CanvasLayer.new()
	layer.layer = UiLayers.Layer.MESSAGES
	add_child(layer)

	var root := Control.new()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(root)
	root.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	_world_messages = Control.new()
	_world_messages.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_world_messages)
	_world_messages.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	_global_messages = VBoxContainer.new()
	_global_messages.z_index = UiLayers.GLOBAL_MESSAGE_Z_INDEX
	_global_messages.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_global_messages.alignment = BoxContainer.ALIGNMENT_END
	_global_messages.add_theme_constant_override(
		"separation", 6
	)
	root.add_child(_global_messages)

	Events.level_changing.connect(clear_all)


func _process(_delta: float) -> void:
	_update_global_position()


## Positions global messages above the inventory UI.
func _update_global_position() -> void:
	var viewport_size := get_viewport().get_visible_rect().size
	var bottom: float = viewport_size.y - BOTTOM_MARGIN

	if is_instance_valid(Inventory.hotbar_grid):
		var inventory_container := (
			Inventory.hotbar_grid.get_parent() as Control
		)

		if inventory_container != null:
			bottom = (
				inventory_container.get_global_rect().position.y
				- BOTTOM_MARGIN
			)

	_global_messages.reset_size()

	_global_messages.position = Vector2(
		(viewport_size.x - _global_messages.size.x) / 2.0,
		bottom - _global_messages.size.y
	)


## Displays a global message with the selected preset.
func show_message(
	message: String,
	preset: MessagePreset = null
) -> MessageBox:
	if preset == null:
		preset = DEFAULT_PRESET

	var active_messages: Array[MessageBox] = []

	for child in _global_messages.get_children():
		var box := child as MessageBox

		if box != null and not box.is_closing():
			active_messages.append(box)

	if active_messages.size() >= MAX_GLOBAL_MESSAGES:
		active_messages[0].dismiss()

	var box := _create_message(
		_global_messages,
		preset,
		message
	)

	box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER

	return box


## Displays a failed action or unmet gameplay requirement.
func show_error(message: String) -> MessageBox:
	return show_message(message, ERROR_PRESET)


## Displays a warning or gameplay limitation.
func show_warning(message: String) -> MessageBox:
	return show_message(message, WARNING_PRESET)


## Displays confirmation of a completed action.
func show_success(message: String) -> MessageBox:
	return show_message(message, SUCCESS_PRESET)


## Creates a world-layer message; the caller sets its position.
## Its lifetime follows the preset (zero means manual dismissal).
func create_world_message(
	message: String,
	preset: MessagePreset = null
) -> MessageBox:
	if preset == null:
		preset = INTERACTION_PRESET

	return _create_message(
		_world_messages,
		preset,
		message
	)


## Creates a persistent hint with a key from the Input Map.
## Copies the preset so per-interaction settings do not mutate shared resources.
func create_interaction_hint(
	action: StringName,
	message: String,
	custom_preset: MessagePreset = null
) -> MessageBox:
	var source := INTERACTION_PRESET

	if custom_preset != null:
		source = custom_preset

	var preset := source.duplicate() as MessagePreset

	preset.input_action = action
	preset.duration = 0.0

	return create_world_message(message, preset)


## Adds the box to the tree before configuration so onready nodes are available.
func _create_message(
	parent: Control,
	preset: MessagePreset,
	message: String
) -> MessageBox:
	var box := MESSAGE_BOX_SCENE.instantiate() as MessageBox

	parent.add_child(box)

	box.configure(preset, message)
	box.fade_in()

	if preset.duration > 0.0:
		var timer := Timer.new()
		timer.one_shot = true
		timer.wait_time = preset.duration

		box.add_child(timer)
		timer.timeout.connect(box.dismiss)
		timer.start()

	return box


## Removes messages when changing levels.
func clear_all() -> void:
	for parent in [_global_messages, _world_messages]:
		for child in parent.get_children():
			parent.remove_child(child)
			child.queue_free()
