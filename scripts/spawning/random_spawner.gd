@tool
extends Node2D
class_name RandomSpawner

enum SpawnMode {
	LITE,
	PLUS
}

@export var spawn_mode: SpawnMode = SpawnMode.LITE

@export_group("Lite")
@export var spawnable_scenes: Array[PackedScene] = []
@export_range(0, 1000, 1, "or_greater") var spawn_count: int = 1

@export_group("Plus")
@export var spawn_entries: Dictionary[PackedScene, int] = {}

@export_group("General")
@export var spawn_on_ready: bool = true

@onready var spawn_points: Node2D = $SpawnPoints
@onready var spawned_objects: Node2D = $SpawnedObjects

var _last_warnings: PackedStringArray = []


func _ready() -> void:
	if Engine.is_editor_hint():
		update_configuration_warnings()
		return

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


## Spawns objects at randomly selected legal positions
func spawn_random_objects() -> void:
	if Engine.is_editor_hint():
		return

	var available_points: Array[Marker2D] = get_spawn_points()
	var scenes: Array[PackedScene] = _get_scenes_to_spawn()

	if scenes.size() > available_points.size():
		push_warning(
			"%s: Requested %d objects, but only %d spawn points exist."
			% [name, scenes.size(), available_points.size()]
		)

		if spawn_mode == SpawnMode.PLUS:
			return

	available_points.shuffle()
	scenes.shuffle()

	var amount: int = mini(
		scenes.size(), available_points.size()
	)

	for i in range(amount):
		_spawn_object(scenes[i], available_points[i])


## Builds the list of scenes according to the selected mode
func _get_scenes_to_spawn() -> Array[PackedScene]:
	var scenes: Array[PackedScene] = []

	match spawn_mode:
		SpawnMode.LITE:
			var valid_scenes: Array[PackedScene] = []

			for scene in spawnable_scenes:
				if scene != null:
					valid_scenes.append(scene)

			if valid_scenes.is_empty():
				return scenes

			for i in range(spawn_count):
				var scene: PackedScene = valid_scenes.pick_random()
				scenes.append(scene)

		SpawnMode.PLUS:
			for scene: PackedScene in spawn_entries:
				var amount: int = spawn_entries[scene]

				if scene == null or amount <= 0:
					push_warning(
						"%s: Invalid spawn entry." % name
					)
					scenes.clear()
					return scenes

				for i in range(amount):
					scenes.append(scene)

	return scenes


## Instantiates a scene at the selected spawn point
func _spawn_object(scene: PackedScene, point: Marker2D) -> void:
	var instance: Node = scene.instantiate()

	if not instance is Node2D:
		instance.free()
		push_warning("Spawned object must be Node2D.")
		return

	var object: Node2D = instance as Node2D

	object.position = spawned_objects.to_local(
		point.global_position
	)

	spawned_objects.add_child(object, true)


## Returns all legal spawn positions
func get_spawn_points() -> Array[Marker2D]:
	var points: Array[Marker2D] = []
	var container: Node2D = get_node_or_null("SpawnPoints") as Node2D

	if container == null:
		return points

	for child in container.get_children():
		if child is Marker2D:
			points.append(child)

	return points


## Returns the requested number of objects.
func _get_requested_count() -> int:
	if spawn_mode == SpawnMode.LITE:
		return spawn_count

	var total: int = 0

	for amount: int in spawn_entries.values():
		total += maxi(amount, 0)

	return total


## Displays configuration problems in the editor.
func _get_configuration_warnings() -> PackedStringArray:
	var warnings: PackedStringArray = []

	if not has_node("SpawnPoints"):
		warnings.append("Missing SpawnPoints node.")

	if not has_node("SpawnedObjects"):
		warnings.append("Missing SpawnedObjects node.")

	var point_count: int = get_spawn_points().size()
	var requested_count: int = _get_requested_count()

	if requested_count > point_count:
		warnings.append(
			"Requested %d objects, but only %d spawn points exist."
			% [requested_count, point_count]
		)

		if spawn_mode == SpawnMode.PLUS:
			warnings.append(
				"PLUS mode will not spawn objects until enough points exist."
			)

	match spawn_mode:
		SpawnMode.LITE:
			if spawnable_scenes.is_empty():
				warnings.append("No spawnable scenes configured.")

			for scene in spawnable_scenes:
				if scene == null:
					warnings.append("Empty scene in Spawnable Scenes.")
					break

		SpawnMode.PLUS:
			if spawn_entries.is_empty():
				warnings.append("No spawn entries configured.")

			for scene: PackedScene in spawn_entries:
				if scene == null:
					warnings.append("Empty scene in Spawn Entries.")
					break

				var amount: int = spawn_entries[scene]

				if amount <= 0:
					warnings.append("Spawn amount must be positive.")
					break

	return warnings
