class_name Obstacle
extends StaticBody2D

func _on_destroyed() -> void:
	self.queue_free()
