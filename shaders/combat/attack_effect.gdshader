shader_type canvas_item;
render_mode unshaded;

// Spritesheet containing the source attack animations.
uniform sampler2D sprite_sheet : filter_nearest, repeat_disable;

// Spritesheet layout.
uniform vec2 frame_size;
uniform int columns;
uniform int frame_index;

// Original animation geometry.
uniform vec2 source_origin;
uniform float source_radius;
uniform float source_start_angle;
uniform float source_end_angle;

// Actual attack geometry.
uniform float attack_radius;
uniform float attack_half_angle;

// Visual configuration.
uniform vec4 tint : source_color = vec4(1.0);
uniform float opacity : hint_range(0.0, 1.0) = 1.0;

varying vec2 local_position;


void vertex() {
	local_position = VERTEX;
}


void fragment() {
	// Convert the local attack position to polar coordinates.
	float distance_from_origin = length(local_position);

	float angle = atan(
		local_position.y,
		local_position.x
	);

	// Normalize the angle within the actual attack sector.
	float angular_progress = clamp(
		(angle + attack_half_angle)
			/ (2.0 * attack_half_angle),
		0.0,
		1.0
	);

	// Map the attack angle to the original sprite angle.
	float source_angle = mix(
		source_start_angle,
		source_end_angle,
		angular_progress
	);

	// Adapt the source animation to the attack radius.
	float mapped_radius = (
		distance_from_origin / attack_radius
	) * source_radius;

	vec2 source_position = source_origin + vec2(
		cos(source_angle),
		sin(source_angle)
	) * mapped_radius;

	// Prevent sampling pixels from neighboring frames.
	if (
		source_position.x < 0.0
		|| source_position.y < 0.0
		|| source_position.x >= frame_size.x
		|| source_position.y >= frame_size.y
	) {
		COLOR = vec4(0.0);
	} else {
		// Locate the current frame within the spritesheet grid.
		int column = frame_index % columns;
		int row = frame_index / columns;

		vec2 frame_offset = vec2(
			float(column),
			float(row)
		) * frame_size;

		// Sample the center of the original pixel.
		vec2 pixel_position = (
			floor(source_position)
			+ vec2(0.5)
			+ frame_offset
		);

		vec2 sheet_size = vec2(
			textureSize(sprite_sheet, 0)
		);

		vec2 sheet_uv = pixel_position / sheet_size;

		vec4 sprite_color = texture(
			sprite_sheet,
			sheet_uv
		);

		COLOR = sprite_color * tint;
		COLOR.a *= opacity;
	}
}