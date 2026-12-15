class_name Hunger
extends Node2D

## Maximum amount of the hunger resource.
const MAX_HUNGER: float = 100.0

## Current hunger resource (100 = fully fed, 0 = starving).
var hunger: float = MAX_HUNGER

## Determines whether hunger decreases passively over time.
@export var idle_starving: bool = true

## Amount of hunger lost per second.
@export var starving_speed: float = 1.0

## Indicates whether the character has depleted its hunger resource.
var is_starving: bool = false

## Emitted when hunger reaches zero.
signal starving()

## Emitted when the current hunger value changes.
signal changed(value: float, max_value: float)


func is_full() -> bool:
	return hunger >= MAX_HUNGER


## Gradually decreases hunger when passive hunger depletion is enabled.
func _process(delta: float) -> void:
	if idle_starving:
		decrease_hunger(delta * starving_speed)


## Decreases the hunger resource and triggers starvation when it reaches zero.
func decrease_hunger(value: float) -> void:
	# Ignore invalid values and prevent further depletion during starvation.
	if value <= 0.0 or is_starving:
		return

	var previous: float = hunger

	# Prevent hunger from dropping below zero.
	hunger = maxf(0.0, hunger - value)

	# Avoid emitting a signal if the value has not changed.
	if hunger == previous:
		return

	changed.emit(hunger, MAX_HUNGER)

	# Trigger starvation only once when hunger reaches zero.
	if hunger <= 0.0:
		is_starving = true
		starving.emit()


## Restores the hunger resource and allows recovery from starvation.
func feed(value: float) -> void:
	# Feeding must restore a positive amount of hunger.
	if value <= 0.0:
		return

	var previous: float = hunger

	# Prevent hunger from exceeding its maximum value.
	hunger = minf(MAX_HUNGER, hunger + value)

	if hunger == previous:
		return

	# Restoring hunger removes the starvation state.
	is_starving = false
	changed.emit(hunger, MAX_HUNGER)


## Emits the current hunger value to synchronize connected systems, such as the HUD.
func emit_current() -> void:
	changed.emit(hunger, MAX_HUNGER)
