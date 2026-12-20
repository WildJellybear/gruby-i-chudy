extends Node

func _ready() -> void:
	NavigationManager.go_to_level.call_deferred("test")
