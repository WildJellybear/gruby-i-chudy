extends Polygon2D
class_name AttackEffect
## Displays a sprite-based animation adapted to an attack sector.
##
## Uses collision geometry supplied by HitBox and a configurable
## AttackEffectPreset describing the original animation.
##
## Handles visuals only. Does not enable collisions or deal damage.
## Processing is enabled only while an animation is playing.

const EFFECT_SHADER: Shader = preload(
	"res://shaders/combat/attack_effect.gdshader"
)

## Visual configuration used by this effect.
@export var preset: AttackEffectPreset

var _shader_material: ShaderMaterial
var _duration: float = 0.0
var _elapsed: float = 0.0
var _current_frame: int = -1


func _ready() -> void:
	# Each effect owns its material to support simultaneous attacks.
	_shader_material = ShaderMaterial.new()
	_shader_material.shader = EFFECT_SHADER
	material = _shader_material

	stop()


## Starts playback using the actual collision geometry.
## Currently supports SectorShape2D attacks.
func play(shape: Shape2D, duration: float) -> void:
	stop()

	if not shape is SectorShape2D:
		push_warning("AttackEffect: Unsupported collision shape.")
		return

	if duration <= 0.0:
		push_warning("AttackEffect: Invalid animation duration.")
		return

	if not _is_preset_valid():
		push_warning("AttackEffect: Invalid attack effect preset.")
		return

	var sector := shape as SectorShape2D

	# Use the actual collision polygon as the rendering boundary.
	polygon = sector.points

	_apply_preset()
	_apply_geometry(sector)

	_duration = duration * preset.duration_multiplier
	_elapsed = 0.0

	_set_frame(preset.first_frame)

	show()
	set_process(true)


## Stops playback without modifying attack collisions.
func stop() -> void:
	hide()
	set_process(false)

	_elapsed = 0.0
	_current_frame = -1


## Validates the selected animation and source geometry.
func _is_preset_valid() -> bool:
	if preset == null or preset.sprite_sheet == null:
		return false

	if preset.frame_size.x <= 0 or preset.frame_size.y <= 0:
		return false

	if preset.columns <= 0 or preset.frame_count <= 0:
		return false

	if preset.first_frame < 0:
		return false

	if preset.duration_multiplier <= 0.0:
		return false

	if preset.source_radius <= 0.0:
		return false

	if preset.source_start_angle >= preset.source_end_angle:
		return false

	var sheet_width := preset.sprite_sheet.get_width()
	var sheet_height := preset.sprite_sheet.get_height()

	if preset.columns * preset.frame_size.x > sheet_width:
		return false

	var available_rows := floori(
		float(sheet_height) / preset.frame_size.y
	)

	var available_frames := available_rows * preset.columns

	return (
		preset.first_frame + preset.frame_count
		<= available_frames
	)


## Passes the animation configuration to the shader.
func _apply_preset() -> void:
	_shader_material.set_shader_parameter(
		"sprite_sheet", preset.sprite_sheet
	)

	_shader_material.set_shader_parameter(
		"frame_size", Vector2(preset.frame_size)
	)

	_shader_material.set_shader_parameter(
		"columns", preset.columns
	)

	_shader_material.set_shader_parameter(
		"source_origin", preset.source_origin
	)

	_shader_material.set_shader_parameter(
		"source_radius", preset.source_radius
	)

	_shader_material.set_shader_parameter(
		"source_start_angle",
		deg_to_rad(preset.source_start_angle)
	)

	_shader_material.set_shader_parameter(
		"source_end_angle",
		deg_to_rad(preset.source_end_angle)
	)

	_shader_material.set_shader_parameter(
		"tint", preset.tint
	)

	_shader_material.set_shader_parameter(
		"opacity", preset.opacity
	)


## Adapts the shader to the actual attack sector dimensions.
func _apply_geometry(sector: SectorShape2D) -> void:
	_shader_material.set_shader_parameter(
		"attack_radius", sector.radius
	)

	_shader_material.set_shader_parameter(
		"attack_half_angle",
		deg_to_rad(sector.angle) / 2.0
	)


## Advances animation frames based on the playback duration.
func _process(delta: float) -> void:
	_elapsed += delta

	if _elapsed >= _duration:
		stop()
		return

	var progress := _elapsed / _duration

	var local_frame := mini(
		floori(progress * preset.frame_count),
		preset.frame_count - 1
	)

	_set_frame(preset.first_frame + local_frame)


## Updates the shader only when the selected frame changes.
func _set_frame(value: int) -> void:
	if value == _current_frame:
		return

	_current_frame = value

	_shader_material.set_shader_parameter(
		"frame_index", _current_frame
	)
