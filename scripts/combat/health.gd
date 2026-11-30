class_name Health extends Node2D

const MAX_HP: int = 100
var hp: int = MAX_HP

## Emitted when health is depleted
signal death()

func take_dmg(dmg: int) -> void:
	hp = max(0, hp - dmg)
	if hp == 0:
		death.emit()
	print("Damage taken! Current health: %d" % hp)
	
func heal(recovered: int) -> void:
	hp = min(MAX_HP, hp + recovered)
	print("Health recovered! Current health: %d" % hp)
