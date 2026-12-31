extends Node
## Coordinates all available interactions for the currently controlled player.
## The closest candidate for each Input Map action receives full priority.
## Different actions remain independently available.
## Gameplay behavior stays in each registered InteractionComponent callback.

## Opacity multiplier for hints with a closer candidate for the same action.
const SECONDARY_OPACITY: float = 0.4

## Nearby interactions indexed separately for each player.
## Updated by interaction range enter and exit events.
var _nearby_interactions: Dictionary[Player, Array] = {}
var _hints: Dictionary[InteractionComponent, MessageBox] = {}


func _ready() -> void:
	Events.level_changing.connect(_clear_hints)


## Registers an interaction when a player enters its range.
func register_nearby_interaction(
	player: Player,
	component: InteractionComponent
) -> void:
	if not _nearby_interactions.has(player):
		_nearby_interactions[player] = []

	var interactions: Array = _nearby_interactions[player]

	if not interactions.has(component):
		interactions.append(component)


## Removes an interaction when a player leaves its range.
func unregister_nearby_interaction(
	player: Player,
	component: InteractionComponent
) -> void:
	if not _nearby_interactions.has(player):
		return

	var interactions: Array = _nearby_interactions[player]
	interactions.erase(component)

	if interactions.is_empty():
		_nearby_interactions.erase(player)


## Removes a component from every player's list when it leaves the tree.
func unregister_interaction(component: InteractionComponent) -> void:
	for player in _nearby_interactions.keys():
		var interactions: Array = _nearby_interactions[player]
		interactions.erase(component)

		if interactions.is_empty():
			_nearby_interactions.erase(player)

	_remove_hint(component)


## Checks whether a player is within interaction range.
func is_in_range(
	player: Player,
	component: InteractionComponent
) -> bool:
	if not _nearby_interactions.has(player):
		return false

	return _nearby_interactions[player].has(component)


func _process(_delta: float) -> void:
	var candidates := _get_candidates()

	_update_hints(candidates)
	_update_hint_positions(candidates)
	_update_hint_priorities(candidates)


## Returns available nearby interactions ordered by distance.
## Only interactions within the active player's range are checked.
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

	var nearby: Array = _nearby_interactions.get(player, [])

	for component: InteractionComponent in nearby:
		if not is_instance_valid(component):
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


## Dismisses a hint if MessageManager has not already removed it.
func _remove_hint(component: InteractionComponent) -> void:
	var hint: MessageBox = _hints.get(component)

	if is_instance_valid(hint):
		if hint.is_inside_tree() and not hint.is_queued_for_deletion():
			hint.z_index = UiLayers.DISMISSING_HINT_Z_INDEX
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


## Gives the closest candidate for each action full visibility.
## Primary hints draw above secondary hints; distance breaks drawing ties.
func _update_hint_priorities(
	candidates: Array[InteractionComponent]
) -> void:
	var seen_actions: Dictionary[StringName, bool] = {}

	for i in range(candidates.size()):
		var component := candidates[i]
		var action := component.input_action
		var is_primary := not seen_actions.has(action)
		seen_actions[action] = true

		var hint: MessageBox = _hints.get(component)
		if not is_instance_valid(hint):
			continue

		hint.set_priority_opacity(
			1.0 if is_primary else SECONDARY_OPACITY
		)

		var distance_priority := mini(
			candidates.size() - i,
			UiLayers.MAX_HINT_DISTANCE_PRIORITY
		)
		hint.z_index = distance_priority + (
			UiLayers.PRIMARY_HINT_Z_INDEX_OFFSET if is_primary else 0
		)


## Executes the closest available interaction matching the pressed action.
## A single input event executes at most one interaction.
func _unhandled_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo():
		return

	for component in _get_candidates():
		if not event.is_action_pressed(component.input_action):
			continue

		get_viewport().set_input_as_handled()
		component.interact(Game.player)
		return


## Clears references; MessageManager owns deletion during a level change.
func _clear_hints() -> void:
	_hints.clear()
