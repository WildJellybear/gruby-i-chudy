extends Resource
class_name MessagePreset

@export_group("Content")
@export var default_text: String = ""
@export var icon_texture: Texture2D
@export var icon_text: String = ""
@export var input_action: StringName = &""

@export_group("Colors")
@export var background_color: Color = Color("#292D39")
@export var border_color: Color = Color("#929AAC")
@export var text_color: Color = Color.WHITE
@export var icon_background_color: Color = Color("#D8C8A6")
@export var icon_color: Color = Color("#29261F")

@export_group("Layout")
@export_range(0, 32) var corner_radius: int = 12
@export_range(0, 8) var border_width: int = 2
@export_range(0, 32) var padding: int = 10
@export_range(0, 32) var separation: int = 10
@export_range(16, 64) var icon_size: int = 32
@export_range(8, 48) var font_size: int = 16
@export_range(80, 800) var max_width: float = 320.0

@export_group("Behavior")
#@export_range(0.0, 1.0) var opacity: float = 1.0
@export_range(0.0, 1.0) var opacity: float = 0.8
@export_range(0.0, 30.0) var duration: float = 3.0
@export_range(0.0, 2.0) var fade_duration: float = 0.15
