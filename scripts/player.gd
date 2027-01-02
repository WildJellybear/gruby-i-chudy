
class_name Player
extends CharacterBody2D
# class_name Player

## Possible character states affecting movement, combat and character selection.
enum DefeatState {
	NORMAL,
	EXHAUSTED,
	DEAD
}

## Current defeat state of the character.
var defeat_state: DefeatState = DefeatState.NORMAL

# Czy dana postac jest aktywna?
var is_active: bool = false
## True if is buffed by magic potion
var is_buffed: bool = false

# Character following
var follow_target: Player = null

@export var follow_distance: float = 80.0

# Prędkość postaci ustawiana osobno w Inspektorze
@export var speed: float = 100.0
## If set, this character becomes the active one (Game.player) on start.
@export var start_active: bool = false

# Ostatni kierunek patrzenia (przydatny do idle i ataków)
var facing_direction: Vector2 = Vector2.DOWN
## Attack indicator
var is_attacking: bool = false

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
## Player hitbox. It's collision box has to be aligned with +X axis by default
## for attack in coursor dir do work
@onready var hitbox: HitBox = $HitBox
@onready var attack_timer: Timer = $AttackTimer

# Inicjalizacja postaci
func _ready() -> void:
	add_to_group("playable_characters")
	update_animation()
	var vital = get_vital_stat()
	vital.changed.connect(_on_vital_changed)
	vital.emit_current.call_deferred() # let listeners that are ready later get the initial value
	if start_active:
		Game.player = self
		

## Returns whether the character is able to move and attack.
func can_act() -> bool:
	return defeat_state == DefeatState.NORMAL


## Returns whether the character can be selected as the active character.
func can_be_selected() -> bool:
	return defeat_state != DefeatState.DEAD

## Handles attack input when the active character is able to act.
func _process(_delta: float) -> void:
	if not can_act():
		return

	if is_active and Input.is_action_just_pressed("Attack"):
		begin_attack()


## Handles player movement and following unless the character is defeated.
func _physics_process(_delta: float) -> void:
	if not can_act():
		velocity = Vector2.ZERO
		return

	if is_active:
		player_movement()
	else:
		follow_active_character()


# Obsługa ruchu i zapamiętywanie kierunku
func player_movement() -> void:
	var direction: Vector2 = Input.get_vector(
		"move_left",
		"move_right",
		"move_up",
		"move_down"
	)

	velocity = direction * speed

	if direction != Vector2.ZERO:
		facing_direction = direction

	update_animation()
	move_and_slide()

############## Animation #############################

## Selects an animation based on the defeat state, movement and direction.
func update_animation() -> void:
	if not can_act():
		animated_sprite_2d.flip_h = false
		play_animation("defeated")
		return

	var is_moving: bool = velocity != Vector2.ZERO

	animated_sprite_2d.flip_h = facing_direction.x > 0

	var action: String = "walk" if is_moving else "idle"
	var direction_name: String = "side"

	if facing_direction.x != 0:
		direction_name = "side"
	elif facing_direction.y > 0:
		direction_name = "down"
	elif facing_direction.y < 0:
		direction_name = "up"

	play_animation(action + "_" + direction_name)



# Odtwarza animację lub zastępcze idle, jeśli jej brakuje

func play_animation(animation_name: StringName) -> void:
	var frames: SpriteFrames = animated_sprite_2d.sprite_frames

	assert(frames != null, "Brak SpriteFrames dla postaci")
	if frames == null:
		return
	assert(
		frames.has_animation(animation_name),
		"Brak animacji: " + str(animation_name)
	)
	if not frames.has_animation(animation_name):
		return
	assert(
		frames.get_frame_count(animation_name) > 0,
		"Animacja nie ma klatek: " + str(animation_name)
	)
	if frames.get_frame_count(animation_name) > 0:
		animated_sprite_2d.play(animation_name)


######### Combat #########

## Starts an attack towards the cursor and plays its visual effect.
func begin_attack() -> void:
	if not can_act() or is_attacking:
		return

	is_attacking = true

	var target := get_global_mouse_position()

	if not hitbox.global_position.is_equal_approx(target):
		hitbox.look_at(target)

	hitbox.disabled(false)
	#hitbox.collision.debug_color = Color.RED
	hitbox.play_attack_effect(attack_timer.wait_time)

	attack_timer.start()

## Cancels the current attack, collision and visual effect.
func stop_attack() -> void:
	attack_timer.stop()
	hitbox.collision.set_deferred("disabled", true)
	hitbox.collision.debug_color = Color(0, 0.6, 0.69, 0.41)
	hitbox.stop_attack_effect()
	is_attacking = false

## Ends the current attack when the attack timer expires.
func _on_attack_timer_timeout() -> void:
	stop_attack()


## Stat shown as this character's "health" (Health or Hunger). Override in subclasses.
func get_vital_stat() -> Node:
	return $Health

func _on_vital_changed(value: float, max_value: float) -> void:
	Events.player_health_changed.emit(self, value, max_value)

## Permanently disables the character and notifies other systems about its death.
func _on_death() -> void:
	if defeat_state == DefeatState.DEAD:
		return

	set_defeat_state(DefeatState.DEAD)

	# Prevent further damage.
	$HurtBox.set_deferred("monitoring", false)

	# Remove the dead character from player-related groups.
	if is_in_group("player"):
		remove_from_group("player")

	if is_in_group("playable_characters"):
		remove_from_group("playable_characters")

	print("Player died!")
	Events.player_dead.emit(self)

func follow_active_character() -> void:
	if follow_target == null:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	var distance = global_position.distance_to(
		follow_target.global_position
	)

	if distance > follow_distance:
		var direction = global_position.direction_to(
			follow_target.global_position
		)

		velocity = direction * speed
		facing_direction = direction
	else:
		velocity = Vector2.ZERO

	update_animation()
	move_and_slide()
	
	
####### DEFEAT STATE #########
## Changes the defeat state and stops ongoing actions when necessary.
func set_defeat_state(new_state: DefeatState) -> void:
	# Death is permanent and repeated state changes are ignored.
	if defeat_state == DefeatState.DEAD:
		return

	if defeat_state == new_state:
		return

	defeat_state = new_state

	if not can_act():
		velocity = Vector2.ZERO
		stop_attack()

	update_animation()



## Returns whether this character can currently use the given inventory item.
## Override in subclasses (e.g. Gruby for Food, Chudy for healing Mixtures).
func can_use_item(_item: InventoryItemData) -> bool:
	return false
########## Magic potion ###########

## Empowers character, implemented by gruby and chudy accordingly
func apply_magic_potion() -> void:
	is_buffed = true

## Ends buff from magic potion, implemented by gruby and chudy accordingly
func end_magic_potion() -> void:
	is_buffed = false

func _notification(what: int) -> void:
	match what:
		NOTIFICATION_PREDELETE:
			print("Player PREDELETE (being freed)")
			print_stack()
		NOTIFICATION_PARENTED:
			print("Player parented to: ", get_parent())
		NOTIFICATION_UNPARENTED:
			print("Player unparented")
			print_stack()
