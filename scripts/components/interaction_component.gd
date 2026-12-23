extends Node2D
class_name InteractionComponent
## Reusable world interaction, independent of the owning object type.
## Configure callbacks and forward Area2D body signals from the owner.
## Registers when ready and unregisters when removed from the scene tree.

## Text displayed in the interaction hint.
@export var message_text: String = "Interact"
## Input Map action that triggers the interaction.
@export var input_action: StringName = &"interact"
## Local world-space anchor offset; camera zoom affects the screen gap.
@export var hint_offset: Vector2 = Vector2(0, -8)
## Optional custom hint style; null uses the default interaction preset.
@export var message_preset: MessagePreset
## Whether the interaction can currently be selected.
@export var enabled: bool = true

var _players_in_range: Array[Player] = []
var _interaction_callback: Callable
var _availability_callback: Callable


func _ready() -> void:
	InteractionManager.register_interaction(self)


func _exit_tree() -> void:
	if is_instance_valid(InteractionManager):
		InteractionManager.unregister_interaction(self)


## Sets hint content and callbacks before adding the component to the tree.
## Both callbacks receive a Player; availability returns bool, interaction returns void.
func configure(
	action: StringName,
	text: String,
	interaction_callback: Callable,
	availability_callback: Callable = Callable()
) -> void:
	input_action = action
	message_text = text
	_interaction_callback = interaction_callback
	_availability_callback = availability_callback


## Registers a player entering the interaction area.
func player_entered(body: Node2D) -> void:
	if body is Player and not _players_in_range.has(body):
		_players_in_range.append(body)


## Registers a player leaving the interaction area.
func player_exited(body: Node2D) -> void:
	if body is Player:
		_players_in_range.erase(body)


## Checks whether the interaction is available to the player.
func is_available(player: Player) -> bool:
	if not enabled or not is_instance_valid(player):
		return false

	if not is_inside_tree() or is_queued_for_deletion():
		return false

	if get_parent().is_queued_for_deletion():
		return false

	if not _players_in_range.has(player):
		return false

	if not _interaction_callback.is_valid():
		return false

	if not InputMap.has_action(input_action):
		return false

	if _availability_callback.is_valid():
		return _availability_callback.call(player)

	return true


## Executes the interaction if it is available.
func interact(player: Player) -> void:
	if is_available(player):
		_interaction_callback.call(player)


## Transforms the local hint anchor to viewport coordinates, including camera zoom.
func get_hint_screen_position() -> Vector2:
	return get_global_transform_with_canvas() * hint_offset
