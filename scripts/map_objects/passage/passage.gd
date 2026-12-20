class_name Passage
extends Node2D
# Creates two-way passage between two locations
# Emits signals on tavel begin and end, 
# and whether exclusive area was entered or exited (if applicable)
# Allows for adding travel events (like animations) via PassageTransition
# Only players given in allowed_players can use passage

## Actions called when using passage
## Use for e.g. calling proper animations
@export var transition: PassageTransition
## Players who can use passage (type cannot be player, wouldn't work in inspector)
@export var allowed_types: Array[Script]
## Information if this is entrance/exit to exclusive area
@export var exclusive_area_entrance: bool = true

@onready var entrance: PassageEnd = $Entrance
@onready var exit: PassageEnd = $Exit
var busy := false

func _ready() -> void:
	# input array is validated in passage_end setter
	entrance.allowed_types = allowed_types
	exit.allowed_types = allowed_types

## Calls transition events before and after travel
## Travel is done as teleportation
## TODO: Probably we'll have to change teleportation to movement to make animation easier
func _travel(from: PassageEnd, player: Player) -> void:
	if busy:
		return
	busy = true
	var to := exit if from == entrance else entrance

	Events.travel_started.emit(player)

	if transition:
		await transition.depart(player, from.arrival.global_position)
	player.global_position = to.arrival.global_position
	if transition:
		await transition.arrive(player, to.arrival.global_position)

	Events.travel_finished.emit(player)
	
	# Signal exclusive area entrance/exit
	if exclusive_area_entrance and from == entrance:
		Events.exclusive_area_entered.emit(player)
	if exclusive_area_entrance and from == exit:
		Events.exclusive_area_exited.emit(player)
	busy = false
