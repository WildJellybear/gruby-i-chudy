class_name Gruby
extends Player

## Amount of hunger consumed by a single attack.
const HUNGER_PER_ATTACK: float = 10.0

## Hunger component used as Gruby's primary vital stat.
@onready var hunger: Hunger = $Hunger
@onready var hit_box: HitBox = $HitBox


## Returns Hunger instead of Health as Gruby's primary vital stat.
func get_vital_stat() -> Node:
	return $Hunger


## Starts an attack and consumes hunger only if the attack can be performed.
func begin_attack() -> void:
	if not can_act() or is_attacking:
		return

	super.begin_attack()
	hunger.decrease_hunger(HUNGER_PER_ATTACK)


## Disables movement and combat when Gruby runs out of hunger.
func _on_attack_timer_timeout() -> void:
	super._on_attack_timer_timeout()
	end_magic_potion()

## Handles hunger reaching maximum
func _on_starving() -> void:
	if defeat_state != DefeatState.NORMAL:
		return

	set_defeat_state(DefeatState.EXHAUSTED)

	Events.gruby_starving.emit(self)
	print("Gruby is exhausted!")


## Restores Gruby's ability to act when his hunger is replenished.
func _on_vital_changed(value: float, max_value: float) -> void:
	if defeat_state == DefeatState.EXHAUSTED and value > 0.0:
		set_defeat_state(DefeatState.NORMAL)
		print("Gruby recovered from exhaustion!")

	super._on_vital_changed(value, max_value)


## Ignores death from the inherited Health component until the damage system is reworked.
func _on_death() -> void:
	# Gruby's defeat state is controlled exclusively by Hunger.
	pass

## food consumption and item use

func _ready() -> void:
	super._ready()
	Events.item_used.connect(_on_item_used)


func can_use_item(item: InventoryItemData) -> bool:
	if item == null or defeat_state == DefeatState.DEAD:
		return false
	if item.type == "Food":
		return not hunger.is_full()
	return false


func _on_item_used(item: InventoryItemData, user: Player) -> void:
	if user != self:
		return
	if item.type == "Food":
		hunger.feed(float(item.effect_value))
## overrides Player apply_magic_potion()
func apply_magic_potion() -> void:
	if is_buffed:
		return
	print("Gruby drank potion")
	super.apply_magic_potion()
	hit_box.empowered = true

func end_magic_potion() -> void:
	if not is_buffed:
		return
	print("Gruby's potion effect ended")
	hit_box.empowered = false
	super.end_magic_potion()
