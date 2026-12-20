extends Node
## Manages moving between levels

# List of maps
const test_map: PackedScene = preload("res://scenes/levels/world.tscn")
const tutorial_map: PackedScene = preload("res://scenes/levels/tutorial_world.tscn")

var level_change_in_progress: bool = false

## Changes level to one with given tag
func go_to_level(level_tag: String) -> void:
	var scene_to_load: PackedScene
	
	match level_tag:
		"test":
			scene_to_load = test_map
		"tutorial":
			scene_to_load = tutorial_map
	
	if scene_to_load == null:
		push_error("Unknown level tag: %s" % level_tag)
		return
			
	switch_level(scene_to_load)
		
func trigger_player_spawned(position: Vector2) -> void:
	Events.player_spawned.emit(position)
	
## Changes current level to new one without deleting player - it is moved
func switch_level(new_level: PackedScene) -> void:
	if level_change_in_progress:
		push_error("Attempted two level changes at once")
		print_stack()
		return
	
	if new_level == null:
		push_error("Cannot load an empty level scene")
		return

	var inst: Node = new_level.instantiate()
	var level := inst as Level
	if level == null:
		push_error("Scene root is not a Level")
		if is_instance_valid(inst):
			inst.free()
		return
	
	level_change_in_progress = true
	Events.level_changing.emit()
	detach_players()
	
	var err: Error = get_tree().change_scene_to_node(level)
	
	if err != Error.OK:
		push_error("Changing level failed: ", err)
		attatch_players()
		level_change_in_progress = false
		Events.level_changing_cancelled.emit()
		return
		
	await get_tree().scene_changed
	attatch_players()
	Events.level_changed.emit()
	level_change_in_progress = false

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
	var curr_level: Level = get_tree().current_scene as Level
	if not curr_level:
		push_error("Current scene is not a Level")
		return
	
	curr_level.y_sorted.add_child(Game.chudy)
	curr_level.y_sorted.add_child(Game.gruby)
