
extends Node2D

@onready var gruby: Player = $"y-sorted/gruby"
@onready var chudy: Player = $"y-sorted/chudy"
@onready var camera: Camera2D = $"y-sorted/Camera2D"

var active_character: Player

@export var camera_smoothing: float = 5.0

func _ready() -> void:
	print("Gruby: ", gruby)
	print("Chudy: ", chudy)
	print("Camera: ", camera)
	
	camera.global_position = gruby.global_position
	set_active_character(gruby)
	
func _process(delta: float) -> void:
	# Smoothly move camera towards active character
	camera.global_position = camera.global_position.lerp(
		active_character.global_position,
		1.0 - exp(-camera_smoothing * delta)
	)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("switch_character"):
		switch_character()

func switch_character() -> void:
	if active_character == gruby:
		set_active_character(chudy)
	else:
		set_active_character(gruby)

func set_active_character(character: Player) -> void:
	active_character = character

	gruby.is_active = (active_character == gruby)
	chudy.is_active = (active_character == chudy)

	# The inactive character follows the active one
	gruby.follow_target = active_character if gruby != active_character else null
	chudy.follow_target = active_character if chudy != active_character else null

	gruby.is_active = (active_character == gruby)
	chudy.is_active = (active_character == chudy)
