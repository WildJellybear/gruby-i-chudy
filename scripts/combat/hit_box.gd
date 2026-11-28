extends Area2D
class_name HitBox
# CollisionShape should be set in owner to match it's expected attack area
# HurtBox detects HitBox
# Default layer is HitBox, in player it should be chenged to PlayerHitBox

var damage: int = 10

@onready var collision: CollisionShape2D = $CollisionShape2D

# Calculate damage
func get_damage() -> int:
	return damage

func disabled(val: bool) -> void:
	collision.disabled = val
