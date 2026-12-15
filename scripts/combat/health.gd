class_name Health extends Node2D

## Allows to be set while instanciating (including from Inspector),
##	 but not editable when ready
@export var MAX_HP: int = 100:
	set(value):
		if is_node_ready():
			push_error("MAX_HEALTH is read-only")
			return
		MAX_HP= value
var hp: int = MAX_HP

func _ready() -> void:
	hp = MAX_HP # needs to be done because setting in inspector works after instanciating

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
