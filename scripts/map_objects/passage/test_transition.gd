class_name FadeTransition
extends PassageTransition

@export var duration := 1

func depart(player: Player, _from: Vector2) -> void:
	await _fade(player, 0.)

func arrive(player: Player, _to: Vector2) -> void:
	await _fade(player, 1.)

func _fade(player: Player, alpha: float) -> void:
	var tween := create_tween()
	tween.tween_property(player, "modulate:a", alpha, duration)
	await tween.finished
