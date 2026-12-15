class_name PassageEnd
extends Area2D
# Entrance point of passage
# Managas passage usage detection from one side
# DetectionArea is a CollisionShape, is area within passage usage is possible
# Arrival is passage target

## Signaled when allowed player uses the passage.
## Sent for each player within area that is allowed
signal used(end: PassageEnd, player: Player)

## Destination point of passage
@onready var arrival: Marker2D = $Arrival
## Players who can use passage
@export var allowed_players: Array[Player]

## Allowed players
var players_in: Array[Player]

func _ready() -> void:
	set_process_unhandled_input(false)

## Tracks player if is allowed and enables input
func _on_body_entered(body: Node2D) -> void:
	if not allowed_players.has(body):
		return
	players_in.append(body)
	set_process_unhandled_input(true)

## Stops tracking player and disables input
func _on_body_exited(body: Node2D) -> void:
	if not allowed_players.has(body):
		return

	players_in.erase(body)
	set_process_unhandled_input(not players_in.is_empty())

## On "Interact" input emits "used" signal for all allowed players within area
func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("interact"):
		return
		
	get_viewport().set_input_as_handled()
	for player in players_in:
		used.emit(self, player)
