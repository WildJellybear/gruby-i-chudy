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
## Players who can use passage (type cannot be player, wouldn't work in inspector)
@export var allowed_types: Array[Script]:
	set(array):
		_validate_array(array)
		allowed_types = array
	get():
		return allowed_types.duplicate()

## Allowed players currently in the area
var players_in: Array[Player]



## Checks if allowed_types inherit from player
func _ready() -> void:
	# handle input only when player enters area
	set_process_unhandled_input(false)


## Checks if given script array inherits from Player
func _validate_array(array: Array[Script]) -> void:
	for script in array:
		assert(Utils.inherits(script, Player),
			"Invalid player script: %s" % (script.resource_path if script else "<empty>"))
	
## Checkes if body is instance of one of allowed types
func is_allowed(body: Node) -> bool:
	for type in allowed_types:
		if is_instance_of(body, type):
			return true
	return false
	
## Tracks player if is allowed and enables input
func _on_body_entered(body: Node2D) -> void:
	if not is_allowed(body):
		return
	players_in.append(body)
	set_process_unhandled_input(true)

## Stops tracking player and disables input
func _on_body_exited(body: Node2D) -> void:
	if not is_allowed(body):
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
	
