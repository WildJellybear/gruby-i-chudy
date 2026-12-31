extends Node
## Responsible for loading ui

@export var ui_scene_list: Array[PackedScene] = [
	preload("res://scenes/ui/pause_menu.tscn"),
	#preload("res://scenes/ui/status_hud.tscn"),
	preload("res://scenes/ui/status_hud_debug.tscn")
]
const DIALOGUE_BOX_SCENE: PackedScene = preload("res://scenes/ui/dialogue_box.tscn")


var ui_list: Array[CanvasLayer]
## Instance needed for npc interaction
var dialogue_box: DialogueBox

## Instanciates ui
## UI that has to be accessed directly has to be added to list
func _ready() -> void:	
	for scene in ui_scene_list:
		ui_list.append(scene.instantiate())
	
	# ui that needs direct access
	dialogue_box = DIALOGUE_BOX_SCENE.instantiate() as DialogueBox
	ui_list.append(dialogue_box)
	for ui in ui_list:
		add_child(ui)
