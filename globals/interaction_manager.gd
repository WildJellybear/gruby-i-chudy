extends Node

const SECONDARY_OPACITY: float = 0.4

var _interactions: Array[InteractionComponent] = []
var _hints: Dictionary[InteractionComponent, MessageBox] = {}


func _ready() -> void:
	Events.level_changing.connect(_clear_hints)


func register_interaction(component: InteractionComponent) -> void:
	if not _interactions.has(component):
		_interactions.append(component)


func unregister_interaction(component: InteractionComponent) -> void:
	_interactions.erase(component)
	_remove_hint(component)


func _process(_delta: float) -> void:
	var candidates := _get_candidates()

	_update_hints(candidates)
	_update_hint_positions(candidates)
	_update_hint_priorities(candidates)


## Returns all available interactions ordered by distance.
func _get_candidates() -> Array[InteractionComponent]:
	var candidates: Array[InteractionComponent] = []

	if NavigationManager.level_change_in_progress:
		return candidates

	var player := Game.player

	if not is_instance_valid(player):
		return candidates

	if not player.is_inside_tree():
		return candidates

	if not player.can_act():
		return candidates

	for component in _interactions:
		if not is_instance_valid(component):
			continue

		if not component.is_inside_tree():
			continue

		if component.is_queued_for_deletion():
			continue

		if component.is_available(player):
			candidates.append(component)

	candidates.sort_custom(_is_closer)

	return candidates


## Compares distances to the active player.
func _is_closer(
	a: InteractionComponent,
	b: InteractionComponent
) -> bool:
	var player_position := Game.player.global_position

	var distance_a := player_position.distance_squared_to(
		a.global_position
	)

	var distance_b := player_position.distance_squared_to(
		b.global_position
	)

	if distance_a == distance_b:
		return a.get_instance_id() < b.get_instance_id()

	return distance_a < distance_b


## Creates and removes hints based on interaction availability.
func _update_hints(
	candidates: Array[InteractionComponent]
) -> void:
	for component in _hints.keys():
		if not candidates.has(component):
			_remove_hint(component)

	for component in candidates:
		if is_instance_valid(_hints.get(component)):
			continue

		_hints[component] = MessageManager.create_interaction_hint(
			component.input_action,
			component.message_text,
			component.message_preset
		)


func _remove_hint(component: InteractionComponent) -> void:
	var hint: MessageBox = _hints.get(component)

	if is_instance_valid(hint):
		if hint.is_inside_tree() and not hint.is_queued_for_deletion():
			hint.dismiss()

	_hints.erase(component)


## Positions each hint above its interaction component.
func _update_hint_positions(
	candidates: Array[InteractionComponent]
) -> void:
	for component in candidates:
		var hint: MessageBox = _hints.get(component)

		if not is_instance_valid(hint):
			continue

		hint.position = (
			component.get_hint_screen_position()
			- Vector2(hint.size.x / 2.0, hint.size.y)
		)


## Gives the nearest interaction full visibility.
func _update_hint_priorities(
	candidates: Array[InteractionComponent]
) -> void:
	for i in range(candidates.size()):
		var hint: MessageBox = _hints.get(candidates[i])

		if not is_instance_valid(hint):
			continue

		hint.set_overlap_opacity(
			1.0 if i == 0 else SECONDARY_OPACITY
		)

		hint.z_index = mini(
			candidates.size() - i,
			4096
		)


## Executes the nearest available interaction.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_echo():
		return

	var candidates := _get_candidates()

	if candidates.is_empty():
		return

	var component := candidates[0]

	if not event.is_action_pressed(component.input_action):
		return

	get_viewport().set_input_as_handled()

	component.interact(Game.player)


func _clear_hints() -> void:
	_hints.clear()
