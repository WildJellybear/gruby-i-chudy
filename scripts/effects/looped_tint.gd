extends Node2D
## applies tint effect to object
## attatch to the node (Sprite2D in most cases) for it to modulate it's tint over time

@export var tint := Color(1.0, 0.4, 0.4)
@export var half_period := 0.8

var _tint_tween: Tween

func _ready() -> void:
	start_tint()

func start_tint() -> void:
	stop_tint()
	_tint_tween = create_tween().set_loops()
	_tint_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_tint_tween.tween_property(self, "modulate", tint, half_period)
	_tint_tween.tween_property(self, "modulate", Color.WHITE, half_period)

func stop_tint() -> void:
	if _tint_tween:
		_tint_tween.kill()
	modulate = Color.WHITE
