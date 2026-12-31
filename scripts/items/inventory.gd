extends Control

@onready var backpack_grid: GridContainer = $VBoxContainer/BackpackGrid
@onready var hotbar_grid: GridContainer = $VBoxContainer/HotbarGrid
@onready var use_progress_bar: ProgressBar = $VBoxContainer/UseProgressBar


func _ready() -> void:
	var canvas_layer := get_parent() as CanvasLayer
	canvas_layer.layer = UiLayers.Layer.INVENTORY
	
	Inventory.attach_to_ui.call_deferred(hotbar_grid, backpack_grid, use_progress_bar)
