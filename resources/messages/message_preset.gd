extends Resource
class_name MessagePreset
## Shared configuration for global messages and interaction hints.
## Duplicate a shared preset before customizing it at runtime.

@export_group("Content")
## Fallback text when no custom message is supplied.
@export var default_text: String = ""
## Optional graphic displayed in the icon container.
@export var icon_texture: Texture2D
## Fallback text symbol when no keyboard key or texture is available.
@export var icon_text: String = ""
## Optional Input Map action; its first keyboard binding takes precedence.
@export var input_action: StringName = &""

@export_group("Colors")
## Panel fill color.
@export var background_color: Color = Color("#292D39")
## Panel border color.
@export var border_color: Color = Color("#929AAC")
## Message text color.
@export var text_color: Color = Color.WHITE
## Icon container fill color.
@export var icon_background_color: Color = Color("#D8C8A6")
## Icon texture tint or symbol color.
@export var icon_color: Color = Color("#29261F")

@export_group("Layout")
## Panel corner radius in UI units.
@export_range(0, 32) var corner_radius: int = 12
## Panel border thickness in UI units.
@export_range(0, 8) var border_width: int = 2
## Internal panel spacing in UI units.
@export_range(0, 32) var padding: int = 10
## Horizontal gap between the icon and text.
@export_range(0, 32) var separation: int = 10
## Minimum icon container width and height.
@export_range(16, 64) var icon_size: int = 32
## Font size for both message text and icon labels.
@export_range(8, 48) var font_size: int = 16
## Target maximum width before wrapping text.
@export_range(80, 800) var max_width: float = 320.0

@export_group("Behavior")
## Base opacity multiplied by fade and priority opacity.
@export_range(0.0, 1.0) var opacity: float = 0.8
## Lifetime in seconds; zero disables automatic dismissal.
@export_range(0.0, 30.0) var duration: float = 3.0
## Duration of fade-in and fade-out in seconds.
@export_range(0.0, 2.0) var fade_duration: float = 0.15
