extends Node
## Responsible for moving ui between levels

@export var ui_scene_list: Array[PackedScene] = [
	preload("res://scenes/ui/pause_menu.tscn"),
	preload("res://scenes/ui/status_hud.tscn"),
	#preload("res://scenes/ui/status_hud_debug.tscn")
]
const DIALOGUE_BOX_SCENE: PackedScene = preload("res://scenes/ui/dialogue_box.tscn")


var ui_list: Array[CanvasLayer]
## Instance needed for npc interaction
var dialogue_box: CanvasLayer

## Instanciates ui
## UI that has to be accessed directly has to be added to list
func _ready() -> void:
	Events.level_changing.connect(_detatch_ui)
	Events.level_changed.connect(_attatch_ui)
	
	for scene in ui_scene_list:
		ui_list.append(scene.instantiate())
	
	# ui that needs direct access
	dialogue_box = DIALOGUE_BOX_SCENE.instantiate()
	ui_list.append(dialogue_box)

## Detetch ui from current level
func _detatch_ui() -> void:
	for ui in ui_list:
		if ui.get_parent():
			ui.get_parent().remove_child(ui)
			
## Attatch ui to current scene
func _attatch_ui() -> void:
	for ui in ui_list:
		get_tree().current_scene.add_child(ui)
