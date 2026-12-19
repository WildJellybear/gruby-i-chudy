extends Node
## Manages moving between levels

# List of maps
const test_map: PackedScene = preload("res://scenes/levels/world.tscn")
const tutorial_map: PackedScene = preload("res://scenes/levels/tutorial_world.tscn")

## Changes level to one with given tag
func go_to_level(level_tag: String) -> void:
	var scene_to_load: PackedScene
	
	match level_tag:
		"test":
			scene_to_load = test_map
		"tutorial":
			scene_to_load = tutorial_map
			
	if scene_to_load:
		switch_level(scene_to_load)
		
func trigger_player_spawned(position: Vector2) -> void:
	Events.player_spawned.emit(position)
	
## Changes current level to new one without deleting player - it is moved
func switch_level(new_level: PackedScene) -> void:
	Events.level_changing.emit()
	detach_players()
	get_tree().change_scene_to_packed(new_level)
	await get_tree().scene_changed
	Events.level_changed.emit()
	attatch_players()

## Detatches player from current scene if it belongs to one
func detach_players() -> void:
	var gruby: Gruby = Game.gruby
	var chudy: Chudy = Game.chudy
	if gruby.get_parent():
		gruby.get_parent().remove_child(gruby)
	if chudy.get_parent():
		chudy.get_parent().remove_child(chudy)
		
## Attatches player to current scene
func attatch_players() -> void:
	get_tree().current_scene.add_child(Game.gruby)
	get_tree().current_scene.add_child(Game.chudy)
