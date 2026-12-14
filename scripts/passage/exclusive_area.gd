extends Node2D

@export var exclusive_character: Player

signal exclusive_area_entered(player: Player)

var player_in_area: bool = false

func _ready() -> void:
	set_process_unhandled_input(false)
	


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("interact"):
		return
	
	

func _on_entrance_body_entered(body: Node2D) -> void:
	if body != exclusive_character:
		return
	
	set_process_unhandled_input(true)


func _on_entrance_body_exited(body: Node2D) -> void:
	if body != exclusive_character:
		return
	
	set_process_unhandled_input(false)
