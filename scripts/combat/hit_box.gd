extends Area2D
class_name HitBox
## Represents an area capable of dealing damage to HurtBox instances.
##
## The collision shape is configured by the owning character.
## AttackEffect visualizes the attack without affecting damage detection.

## Damage dealt when a HurtBox detects this HitBox.
var damage: int = 10

## Indicates if attack is empowered. Empowered attack can deal damage to empowered hurtboxes
@export var empowered: bool = false

@onready var collision: CollisionShape2D = $CollisionShape2D
@onready var attack_effect: AttackEffect = $CollisionShape2D/AttackEffect


# Calculate damage
func get_damage() -> int:
	return damage


## Enables or disables the collision shape.
func disabled(val: bool) -> void:
	collision.disabled = val


## Starts the visual effect using the current collision shape.
func play_attack_effect(duration: float) -> void:
	attack_effect.play(collision.shape, duration)


## Stops the visual effect without modifying collisions.
func stop_attack_effect() -> void:
	attack_effect.stop()
