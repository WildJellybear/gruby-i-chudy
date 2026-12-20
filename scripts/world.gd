class_name Level
extends Node2D

## Camera responsible for following the active character.
@onready var camera: Camera2D = $"Camera2D"
## Spawn location of player on level load
@onready var spawn_point: Marker2D = $SpawnPoint
@onready var y_sorted: Node2D = $"y-sorted"

## Determines how quickly the camera follows the active character.
@export var camera_smoothing: float = 5.0


## Initializes the camera, connects death events and selects the starting character.
func _ready() -> void:	
	on_level_spawn()
	camera.global_position = Game.player.global_position


## Smoothly moves the camera towards the active character.
func _process(delta: float) -> void:
	camera.global_position = camera.global_position.lerp(
		Game.player.global_position,
		1.0 - exp(-camera_smoothing * delta)
	)
	
## Called when creating level
func on_level_spawn() -> void:
	NavigationManager.trigger_player_spawned(spawn_point.global_position)
