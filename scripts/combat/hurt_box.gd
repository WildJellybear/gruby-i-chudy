extends Area2D
class_name HurtBox
# class for incoming damage detection
# HurtBox detects HitBox (only objects on HitBox layer)

# Object modified when taking damage
@export var health: Health = null

# Looks only for HitBoxes
# If Hitbox is overlapping, signals damage_taken
func _on_area_entered(area: Area2D) -> void:
	var hb := area as HitBox
	#assert(hb == null, "Invalid object detected") -> no idea why it stops even when area is HitBox	
	if hb:
		health.take_dmg(hb.get_damage())
	else:
		assert(true, "Invalid object detected")
