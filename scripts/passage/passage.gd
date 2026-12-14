class_name Passage
extends Node2D
# Creates two-way passage between two locations
# Emits signals on tavel begin and end
# Allows for adding travel events (like animations) via PassageTransition
# Only players given in allowed_players can use passage

signal travel_started(player: Player)
signal travel_finished(player: Player)

## Actions called when using passage
## Use for e.g. calling proper animations
@export var transition: PassageTransition
## Players who can use passage
@export var allowed_players: Array[Player]

@onready var entrance: PassageEnd = $Entrance
@onready var exit: PassageEnd = $Exit
var busy := false

func _ready() -> void:
	entrance.allowed_players = allowed_players
	exit.allowed_players = allowed_players

## Calls transition events before and after travel
## Travel is done as teleportation
## TODO: Probably we'll have to change teleportation to movement to make animation easier
func _travel(from: PassageEnd, player: Player) -> void:
	if busy:
		return
	busy = true
	var to := exit if from == entrance else entrance

	print("Travel triggered")
	travel_started.emit(player)

	if transition:
		await transition.depart(player, from.arrival.global_position)
	player.global_position = from.arrival.global_position
	if transition:
		await transition.arrive(player, to.arrival.global_position)

	travel_finished.emit(player)
	busy = false
