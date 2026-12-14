extends Node

var player: Player = null:
	set(p):
		player = p
		Events.player_changed.emit(p)

######### Pause #########

## Possible reasons for the pause. 
## The SceneTree stays paused 
## as long as at least one reason is active, 
## so overlapping pauses don't cancel each other 
## (e.g. unpausing from menu won't resume the parts stopped by the dialogue)
enum PauseReason { MENU, DIALOGUE }

var _pause_reasons: Dictionary[PauseReason, bool] = {}

## Adds a pause reason and pauses the SceneTree.
func pause(reason: PauseReason) -> void:
	_pause_reasons[reason] = true
	_apply_pause()

## Removes a pause reason. The SceneTree resumes once no reasons remain.
func resume(reason: PauseReason) -> void:
	_pause_reasons.erase(reason)
	_apply_pause()

func is_paused_by(reason: PauseReason) -> bool:
	return _pause_reasons.has(reason)

func is_paused() -> bool:
	return not _pause_reasons.is_empty()

func _apply_pause() -> void:
	var p := is_paused()
	if get_tree().paused != p:
		get_tree().paused = p
		Events.pause_changed.emit(p)
