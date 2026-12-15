extends Node

var player: Player = null:
	set(p):
		player = p
		Events.player_changed.emit(p)
		
func _ready() -> void:
	Events.travel_started.connect(_on_travel_started)
	Events.travel_finished.connect(_on_travel_finished)
	Events.exclusive_area_entered.connect(_on_exclusive_area_entered)
	Events.exclusive_area_exited.connect(_on_exclusive_area_exited)

func _on_travel_started(player: Player):
	print("Travel started") #TODO: Turn off player controler
	
func _on_travel_finished(player: Player):
	print("Travel finished") #TODO: Turn on player controler
	
func _on_exclusive_area_entered(player: Player):
	print("Exclusive area entered") #TODO: Disable character switching and following
	
func _on_exclusive_area_exited(player: Player):
	print("Exclusive area exited") #TODO: Enable character switching and following	
