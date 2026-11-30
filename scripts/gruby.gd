extends Player

@onready var hunger: Hunger = $Hunger

const HUNGER_PER_ATTACK: float = 10

## For Gruby, hunger is his "health"
func get_vital_stat() -> Node:
	return $Health #TODO: replace with $Hunger

## Manages Gruby attack
## overrides Player begin_attack()
func begin_attack() -> void:
	super.begin_attack()
	hunger.increase_hunger(HUNGER_PER_ATTACK)

## Handles hunger reaching maximum
func _on_starving() -> void:
	Events.gruby_starving.emit(self)
	print("I'M HUNGRY!!!")
