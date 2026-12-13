
extends Node2D

## Reference to Gruby's player instance.
@onready var gruby: Player = $"y-sorted/gruby"

## Reference to Chudy's player instance.
@onready var chudy: Player = $"y-sorted/chudy"

## Camera responsible for following the active character.
@onready var camera: Camera2D = $"y-sorted/Camera2D"

## Character currently controlled by the player.
var active_character: Player

## Determines how quickly the camera follows the active character.
@export var camera_smoothing: float = 5.0


## Initializes the camera and selects Gruby as the starting character.
func _ready() -> void:
	camera.global_position = gruby.global_position
	set_active_character(gruby)


## Smoothly moves the camera towards the active character.
func _process(delta: float) -> void:
	camera.global_position = camera.global_position.lerp(
		active_character.global_position,
		1.0 - exp(-camera_smoothing * delta)
	)


## Handles input responsible for switching between characters.
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("switch_character"):
		switch_character()


## Switches control between Gruby and Chudy.
func switch_character() -> void:
	if active_character == gruby:
		set_active_character(chudy)
	else:
		set_active_character(gruby)


## Updates character control, follow targets and the global active player reference.
func set_active_character(character: Player) -> void:
	active_character = character

	# Enable direct player control only for the selected character.
	gruby.is_active = (active_character == gruby)
	chudy.is_active = (active_character == chudy)

	# Make the inactive character follow the active one.
	gruby.follow_target = active_character if gruby != active_character else null
	chudy.follow_target = active_character if chudy != active_character else null

	# Synchronize the global player reference with the selected character.
	Game.player = active_character
