extends Area2D
class_name HitBox
# HurtBox detects HitBox

var damage: int = 10

@onready var collision: CollisionShape2D = $CollisionShape2D

# Calculate damage
func get_damage() -> int:
	return damage

func disabled(val: bool) -> void:
	collision.disabled = val
