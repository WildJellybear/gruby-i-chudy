
extends Player

## Hunger component used as Gruby's primary vital stat.
@onready var hunger: Hunger = $Hunger

## Amount of hunger consumed by a single attack.
const HUNGER_PER_ATTACK: float = 10.0


## Returns Hunger instead of Health as Gruby's primary vital stat.
func get_vital_stat() -> Node:
	return $Hunger


## Executes the inherited attack logic and consumes hunger.
func begin_attack() -> void:
	super.begin_attack()
	hunger.decrease_hunger(HUNGER_PER_ATTACK)


## Notifies other systems when Gruby's hunger reaches zero.
func _on_starving() -> void:
	Events.gruby_starving.emit(self)
	print("I'M HUNGRY!!!")
