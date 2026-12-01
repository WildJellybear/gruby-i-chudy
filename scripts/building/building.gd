extends Node2D

@export var fade_duration: float = 0.25
@export var hidden_alpha: float = 0.0

@onready var roof: CanvasItem = $Roof

#how many players are in the area
var _players_inside: int = 0

#dispisable object 
# in this case animation of apeearing/disappearing roof
var _tween: Tween 

# temporary only calculating only numbers of players
# player enters -> one more player
func _on_reveal_area_body_entered(body: Node2D) -> void:
	if _is_player(body):
		_players_inside += 1
		_set_roof_visible(false)

# player exists -> check if there is ore than one player
func _on_reveal_area_body_exited(body: Node2D) -> void:
	if _is_player(body):
		_players_inside = maxi(0, _players_inside - 1)
		if _players_inside == 0:
			_set_roof_visible(true)


func _is_player(body: Node2D) -> bool:
	return body is Player or body.is_in_group("playable_characters")


func _set_roof_visible(should_show: bool) -> void:
	#if old animation is in motion - kill old animation
	if _tween and _tween.is_running():
		_tween.kill()
	_tween = create_tween()
	var target_alpha: float = 1.0 if should_show else hidden_alpha
	
	# set in ROOF property modulate (alpha channel) to target_alpha
	# the visibility is changing smoothly in fade_duration time
	_tween.tween_property(roof, "modulate:a", target_alpha, fade_duration)
