class_name PassageEnd
extends Area2D
# Entrance point of passage
# Managas passage usage detection from one side
# DetectionArea is a CollisionShape, is area within passage usage is possible
# Arrival is passage target


@export var interaction_text: String = "Enter"
@export var hint_offset: Vector2 = Vector2(0, -8)

var interaction: InteractionComponent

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
	interaction = InteractionComponent.new()

	interaction.configure(
		&"interact",
		interaction_text,
		_use_passage,
		_can_use_passage
	)

	interaction.hint_offset = hint_offset

	add_child(interaction)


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
	interaction.player_entered(body)


func _on_body_exited(body: Node2D) -> void:
	if not is_allowed(body):
		return

	players_in.erase(body)
	interaction.player_exited(body)

### On "Interact" input emits "used" signal for all allowed players within area
#func _unhandled_input(event: InputEvent) -> void:
	#if not event.is_action_pressed("interact"):
		#return
		#
	#get_viewport().set_input_as_handled()
	#for player in players_in:
		#used.emit(self, player)
	#

## Checks whether the player can use this passage.
func _can_use_passage(player: Player) -> bool:
	return is_allowed(player)


## Emits the used signal for allowed players within the area.
func _use_passage(_player: Player) -> void:
	for player in players_in.duplicate():
		if is_instance_valid(player):
			used.emit(self, player)
