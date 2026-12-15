@tool
class_name SectorShape2D
extends ConvexPolygonShape2D

@export_range(1.0, 100.0, 0.5, "or_greater", "suffix:px")
var radius: float = 20.0:
	set(value):
		radius = maxf(value, 1.0)
		_rebuild()

@export_range(1.0, 180.0, 0.5, "suffix:°")
var angle: float = 90.0:
	set(value):
		angle = clampf(value, 1.0, 180.0)
		_rebuild()

## Segments of full circle
@export_range(3, 128)
var segments: int = 24:
	set(value):
		segments = maxi(value, 3)
		_rebuild()


func _init() -> void:
	_rebuild()


func _rebuild() -> void:
	var arc := deg_to_rad(angle)
	var steps := maxi(2, ceili(segments * angle / 360.0))
	var new_points := PackedVector2Array([Vector2.ZERO])  # tip of the slice

	for i in steps + 1:
		var a := -arc / 2.0 + arc * i / steps
		new_points.append(Vector2.from_angle(a) * radius)

	points = new_points
