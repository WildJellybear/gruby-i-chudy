extends Resource
class_name AttackEffectPreset
## Reusable visual configuration for sector-based attack effects.
##
## Defines a range of frames within a spritesheet and the original
## geometry of the effect. AttackEffect adapts this geometry to
## the actual collision shape.

@export_group("Animation")

## Spritesheet containing one or more attack animations.
@export var sprite_sheet: Texture2D

## Size of a single frame in pixels.
@export var frame_size: Vector2i = Vector2i(256, 145)

## Number of columns in the spritesheet.
@export_range(1, 128) var columns: int = 8

## Index of the first frame, counted from zero.
@export_range(0, 1024) var first_frame: int = 1

## Number of consecutive frames to play.
@export_range(1, 128) var frame_count: int = 15

## Animation duration relative to the attack duration.
## A value of 0.8 plays the animation in 80% of the attack time.
@export_range(0.1, 1.0, 0.05) var duration_multiplier: float = 1.0


@export_group("Source Geometry")

## Attack origin within an individual source frame.
@export var source_origin: Vector2 = Vector2(40, 100)

## Maximum radial extent of the original effect in pixels.
@export_range(1.0, 512.0) var source_radius: float = 112.0

## Starting angle of the original effect in degrees.
@export_range(-180.0, 180.0) var source_start_angle: float = -80.0

## Ending angle of the original effect in degrees.
@export_range(-180.0, 180.0) var source_end_angle: float = 45.0


@export_group("Appearance")

## Multiplies the original sprite colors.
@export var tint: Color = Color.WHITE

## Overall opacity of the visual effect.
@export_range(0.0, 1.0) var opacity: float = 1.0
