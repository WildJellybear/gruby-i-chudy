class_name Hunger extends Node2D
# Class representing hunger mechanic
# Full hunger means character is starving, 0 - is fed

const MAX_HUNGER: float = 100

var hunger: float = 0
## If set to true, hunger will increase over time even without taking action
@export var idle_starving: bool = true
## Starving speed per second
## tells how fast hunger increases over time
@export var starving_speed: float = 1
## Starving indicator, to avoid doing actions while hunger is at maximum
var is_starving: bool = false

## Emitted when hunger reaches max value
signal starving()
## Emitted whenever hunger changes. Same shape as Health.changed, so hunger is
## reported as "remaining" (MAX_HUNGER - hunger): lower = worse, 0 = starving.
signal changed(value: float, max_value: float)

## Responsible for hunger increment over time
func _process(delta: float) -> void:
	if idle_starving:
		increase_hunger(delta * starving_speed)

## Increases hunger by value. Cannot exceed MAX_HUMGER
func increase_hunger(value: float) -> void:
	if is_starving:
		return
	var prev: float = hunger
	hunger = min(MAX_HUNGER, hunger + value)
	if hunger != prev:
		emit_current()
	if hunger == MAX_HUNGER:
		starving.emit()
		is_starving = true
	
	if int(hunger / 10.) > int(prev / 10.): # to avoid spam in output, logs when tens change
		print("Hunger increased! Current hunger: %f" % hunger)

## Decreases hunger by value. Cannot fall below 0
func feed(value: float) -> void:
	hunger = max(0, hunger - value)
	emit_current()
	print("Yum! Current hunger: %f" % hunger)
	if hunger < MAX_HUNGER:
		is_starving = false

## Re-emits the current value, e.g. so listeners can pick up the initial state.
func emit_current() -> void:
	changed.emit(MAX_HUNGER - hunger, MAX_HUNGER)
