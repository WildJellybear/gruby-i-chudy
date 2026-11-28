extends Control

@onready var backpack_grid: GridContainer = $VBoxContainer/BackpackGrid
@onready var hotbar_grid: GridContainer = $VBoxContainer/HotbarGrid
@onready var use_progress_bar: ProgressBar = $VBoxContainer/UseProgressBar


func _ready() -> void:
	Inventory.attach_to_ui.call_deferred(hotbar_grid, backpack_grid, use_progress_bar)
