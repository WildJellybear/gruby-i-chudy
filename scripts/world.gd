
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


## Initializes the camera, connects death events and selects the starting character.
func _ready() -> void:
	Events.player_dead.connect(_on_player_dead)
	
	# Prevent companions from physically blocking each other.
	gruby.add_collision_exception_with(chudy)
	chudy.add_collision_exception_with(gruby)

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


## Attempts to switch control to the other character.
func switch_character() -> void:
	if active_character == gruby:
		set_active_character(chudy)
	else:
		set_active_character(gruby)


## Selects a living character and updates control, follow targets and the global player.
func set_active_character(character: Player) -> void:
	# Dead characters cannot become active.
	if not is_instance_valid(character):
		return

	if not character.can_be_selected():
		return

	active_character = character

	gruby.is_active = (active_character == gruby)
	chudy.is_active = (active_character == chudy)

	# The inactive character follows the active one.
	gruby.follow_target = active_character if gruby != active_character else null
	chudy.follow_target = active_character if chudy != active_character else null

	Game.player = active_character


## Transfers control to the surviving character when the active character dies.
func _on_player_dead(character: Player) -> void:
	if character != active_character:
		return

	switch_character()
