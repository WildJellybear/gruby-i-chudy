extends Node

const CHARACTER_SWITCH_CD: float = 3
var is_switch_on_cd: bool = false
var character_switch_timer: Timer = Timer.new()

var player: Player = null:
	set(p):
		if player == p:
			return
		# Dead characters cannot become active.
		if not is_instance_valid(p):
			return
		
		if not p.can_be_selected():
			return
		player = p
		Events.player_changed.emit(p)

const GRUBY_SCENE: PackedScene = preload("res://scenes/gruby.tscn")
const CHUDY_SCENE: PackedScene = preload("res://scenes/chudy.tscn")

var gruby: Gruby = GRUBY_SCENE.instantiate()
var chudy: Chudy = CHUDY_SCENE.instantiate()

func _ready():
	Events.player_changed.connect(_on_player_changed)
	Events.player_dead.connect(_on_player_dead)
	Events.travel_started.connect(_on_travel_started)
	Events.travel_finished.connect(_on_travel_finished)
	Events.exclusive_area_entered.connect(_on_exclusive_area_entered)
	Events.exclusive_area_exited.connect(_on_exclusive_area_exited)
	Events.player_spawned.connect(_on_player_spawned)
	
	player = chudy
	
	# Prevent companions from physically blocking each other.
	gruby.add_collision_exception_with(chudy)
	chudy.add_collision_exception_with(gruby)
	
	character_switch_timer.wait_time = CHARACTER_SWITCH_CD
	character_switch_timer.one_shot = true
	character_switch_timer.timeout.connect(_on_character_switch_timeout)
	add_child(character_switch_timer)

## Handles input responsible for switching between characters.
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("switch_character"):
		switch_character()

######### Player #########

## Return current secondary player character
func get_second_player() -> Player:
	if player == chudy:
		return gruby
	else:
		return chudy

## Attempts to switch control to the other character.
func switch_character() -> void:
	if is_switch_on_cd:
		return
	is_switch_on_cd = true
	character_switch_timer.start()
	if player == gruby:
		player = chudy
	else:
		player = gruby

## Updates control, follow targets and the global player.
func _on_player_changed(character: Player) -> void:
	gruby.is_active = (character == gruby)
	chudy.is_active = (character == chudy)

	# The inactive character follows the active one.
	gruby.follow_target = character if gruby != character else null
	chudy.follow_target = character if chudy != character else null

## Transfers control to the surviving character when the active character dies.
func _on_player_dead(character: Player) -> void:
	if character != player:
		return

	switch_character()

func _on_player_spawned(position: Vector2) -> void:
	print(player)
	player.global_position = position + Vector2(10., 0.)
	get_second_player().global_position = position + Vector2(-10., 0.)
	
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


func _on_travel_started(_player: Player) -> void:
	print("Travel started") # TODO: Turn off player controller


func _on_travel_finished(_player: Player) -> void:
	print("Travel finished") # TODO: Turn on player controller


func _on_exclusive_area_entered(_player: Player) -> void:
	print("Exclusive area entered") # TODO: Disable character switching and following


func _on_exclusive_area_exited(_player: Player) -> void:
	print("Exclusive area exited") # TODO: Enable character switching and following

func _on_character_switch_timeout() -> void:
		is_switch_on_cd = false
