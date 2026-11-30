class_name Health extends Node2D

const MAX_HP: int = 100
var hp: int = MAX_HP

## Emitted when health is depleted
signal death()
## Emitted whenever hp changes. Shared shape with Hunger, so both can be treated as "health".
signal changed(value: float, max_value: float)

func take_dmg(dmg: int) -> void:
	hp = max(0, hp - dmg)
	changed.emit(hp, MAX_HP)
	if hp == 0:
		death.emit()
	print("Damage taken! Current health: %d" % hp)
	
func heal(recovered: int) -> void:
	hp = min(MAX_HP, hp + recovered)
	changed.emit(hp, MAX_HP)
	print("Health recovered! Current health: %d" % hp)

## Re-emits the current value, e.g. so listeners can pick up the initial state.
func emit_current() -> void:
	changed.emit(hp, MAX_HP)
