extends Node2D
class_name RandomSpawner

@export var spawnable_scenes: Array[PackedScene] = []
@export var spawn_count: int = 1
@export var spawn_on_ready: bool = true

@onready var spawn_points: Node2D = $SpawnPoints
@onready var spawned_objects: Node2D = $SpawnedObjects


func _ready() -> void:
	if spawn_on_ready:
		spawn_random_objects()


func spawn_random_objects() -> void:
	if spawnable_scenes.is_empty():
		return

	var available_points: Array[Marker2D] = get_spawn_points()
	available_points.shuffle()

	var amount: int = clampi(
		spawn_count, 0, available_points.size()
	)

	for i in range(amount):
		var scene: PackedScene = spawnable_scenes.pick_random()

		if scene == null:
			continue

		var instance: Node = scene.instantiate()

		if not instance is Node2D:
			instance.free()
			push_warning("Spawned object must be Node2D.")
			continue

		var object: Node2D = instance as Node2D

		object.position = spawned_objects.to_local(
			available_points[i].global_position
		)

		spawned_objects.add_child(object)


func get_spawn_points() -> Array[Marker2D]:
	var points: Array[Marker2D] = []

	for child in spawn_points.get_children():
		if child is Marker2D:
			points.append(child)

	return points
