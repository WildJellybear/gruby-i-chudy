@tool
extends Node2D
class_name RandomSpawner
## Reusable spawner that places Node2D-based objects at randomly selected 
## legal positions.
##
## Usage:
## 1. Place instance of random_spawner.tscn in the world under a Y-sorted node.
## 2. Enable Editable Children on the instance.
## 3. Add Marker2D nodes to SpawnPoints and place them on the map.
##		These will be the legal spawning positions.
## 4. Configure the spawn mode in the Inspector:
##    - LITE: Select scenes and the total number of random objects.
##    - PLUS: Select scenes and specify the exact amount of each.
## 5. Make sure there are enough markers for all requested objects!
##
## Each instance has its own independent set of legal positions.
## Each marker is used at most once per spawn operation.
## Invalid configurations prevent spawning and raise an error.
## Objects are spawned automatically on ready if Spawn On Ready is enabled.


## LITE randomly selects object types from a shared pool
## PLUS spawns an exact amount of each configured object type
enum SpawnMode {
	LITE,
	PLUS
}

@export var spawn_mode: SpawnMode = SpawnMode.LITE

@export_group("Lite")
@export var spawnable_scenes: Array[PackedScene] = []
@export_range(0, 1000, 1, "or_greater") var spawn_count: int = 1

@export_group("Plus")
## Each scene is associated with its required spawn amount.
@export var spawn_entries: Dictionary[PackedScene, int] = {}

@export_group("General")
@export var spawn_on_ready: bool = true

@onready var spawned_objects: Node2D = $SpawnedObjects

var _last_warnings: PackedStringArray = []


func _ready() -> void:
	if Engine.is_editor_hint():
		update_configuration_warnings()
		return

	# Configuration warnings only need to be refreshed in the editor.
	set_process(false)

	if spawn_on_ready:
		spawn_random_objects()


func _process(_delta: float) -> void:
	if not Engine.is_editor_hint():
		return

	var warnings: PackedStringArray = _get_configuration_warnings()

	if warnings != _last_warnings:
		_last_warnings = warnings
		update_configuration_warnings()


## Spawns configured objects at randomly selected legal positions.
func spawn_random_objects() -> void:
	if Engine.is_editor_hint():
		return

	# Validate the entire configuration before spawning any objects
	var errors: PackedStringArray = _get_configuration_errors()

	if not errors.is_empty():
		var message: String = "%s:\n%s" % [
			name,
			"\n".join(errors)
		]

		push_error(message)
		assert(false, message)
		return

	var available_points: Array[Marker2D] = get_spawn_points()
	var scenes: Array[PackedScene] = _get_scenes_to_spawn()

	available_points.shuffle()

	# Randomize object order, especially for PLUS mode,
	# where the initial scene list is grouped by object type.
	scenes.shuffle()

	var instances: Array[Node2D] = []

	for scene in scenes:
		var instance: Node = scene.instantiate()

		if not instance is Node2D:
			if instance != null:
				instance.free()

			for prepared_instance in instances:
				prepared_instance.free()

			var message: String = (
				"%s: Spawned scene must have a Node2D root."
				% name
			)

			push_error(message)
			assert(false, message)
			return

		instances.append(instance as Node2D)

	for i in range(instances.size()):
		_spawn_object(instances[i], available_points[i])


## Builds a common scene list for both spawning modes.
func _get_scenes_to_spawn() -> Array[PackedScene]:
	var scenes: Array[PackedScene] = []

	match spawn_mode:
		SpawnMode.LITE:
			# Random selection is performed with replacement.
			# The same scene may be selected multiple times.
			for i in range(spawn_count):
				var scene: PackedScene = spawnable_scenes.pick_random()
				scenes.append(scene)

		SpawnMode.PLUS:
			# Add each scene exactly as many times as requested.
			# Only the positions are randomized in this mode.
			for scene: PackedScene in spawn_entries:
				var amount: int = spawn_entries[scene]

				for i in range(amount):
					scenes.append(scene)

	return scenes


## Places a prepared object at the selected legal position.
func _spawn_object(object: Node2D, point: Marker2D) -> void:
	# Convert the marker's global position into the parent's
	# local coordinate system to support transformed spawners.
	object.position = spawned_objects.to_local(
		point.global_position
	)

	# Force readable names to make debugging spawned objects easier
	spawned_objects.add_child(object, true)


## Returns all legal positions belonging to this spawner.
func get_spawn_points() -> Array[Marker2D]:
	var points: Array[Marker2D] = []
	var container: Node2D = get_node_or_null("SpawnPoints") as Node2D

	# This function is also used by editor validation, which may
	# run before the spawner's @onready variables are initialized.
	if container == null:
		return points

	# Only direct Marker2D children represent legal spawn positions
	# Other nodes inside the container are intentionally ignored
	for child in container.get_children():
		if child is Marker2D:
			points.append(child)

	return points


## Returns the total number of requested objects.
func _get_requested_count() -> int:
	if spawn_mode == SpawnMode.LITE:
		return spawn_count

	var total: int = 0

	for amount: int in spawn_entries.values():
		# Invalid negative amounts are reported separately.
		# They must not reduce the total number of required points.
		total += maxi(amount, 0)

	return total


## Validates the configuration independently of the execution context.
func _get_configuration_errors() -> PackedStringArray:
	var errors: PackedStringArray = []

	if not get_node_or_null("SpawnPoints") is Node2D:
		errors.append("Missing or invalid SpawnPoints node.")

	if not get_node_or_null("SpawnedObjects") is Node2D:
		errors.append("Missing or invalid SpawnedObjects node.")

	match spawn_mode:
		SpawnMode.LITE:
			if spawn_count < 0:
				errors.append("Spawn Count cannot be negative.")

			# An empty pool is valid when no objects are requested.
			if spawn_count > 0 and spawnable_scenes.is_empty():
				errors.append("No spawnable scenes configured.")

			for scene in spawnable_scenes:
				if scene == null:
					errors.append("Empty scene in Spawnable Scenes.")
					break

		SpawnMode.PLUS:
			for scene: PackedScene in spawn_entries:
				if scene == null:
					errors.append("Empty scene in Spawn Entries.")

				var amount: int = spawn_entries[scene]

				if amount <= 0:
					errors.append("Spawn amount must be positive.")

	# Both modes require enough legal positions to fulfill
	# the entire request without reusing any marker
	var point_count: int = get_spawn_points().size()
	var requested_count: int = _get_requested_count()

	if requested_count > point_count:
		errors.append(
			"Requested %d objects, but only %d spawn points exist."
			% [requested_count, point_count]
		)

	return errors


## Exposes configuration errors through Godot's editor warning system.
func _get_configuration_warnings() -> PackedStringArray:
	# Use the same validation rules in the editor and at runtime
	# to avoid inconsistent behavior between the two environments
	return _get_configuration_errors()
