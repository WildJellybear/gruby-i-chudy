extends Area2D
class_name HurtBox
# class for incoming damage detection
# CollisionShape should be set in owner to match it's expected damageable area
# HurtBox detects HitBox (only objects on PlayerHitBox layer by default, 
# 	in player hurt box mask should be changed to HitBox) 

# Object modified when taking damage
@export var health: Health = null
## Indicator if hurtbox is empowered. Empowered hurtboxes are resistant to non-empowered attacks
@export var empowered: bool = false

func _ready() -> void:
	assert(health != null, "Missing Health component")

# Looks only for HitBoxes
# If Hitbox is overlapping, signals damage_taken
func _on_area_entered(area: Area2D) -> void:
	var hb := area as HitBox
	assert(hb != null, "Invalid object detected")
	
	take_hit(hb)

func take_hit(hb: HitBox) -> void:
	if empowered and not hb.empowered:
		return
	health.take_dmg(hb.get_damage())
