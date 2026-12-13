
class_name Player
extends CharacterBody2D
# class_name Player

# Czy dana postac jest aktywna?
var is_active: bool = false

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

func _process(_delta: float) -> void:
	if is_active and Input.is_action_just_pressed("Attack"):
		begin_attack()


func _physics_process(_delta: float) -> void:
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

# Dobiera animację ruchu lub stania według kierunku
func update_animation() -> void:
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

func begin_attack():
	if is_attacking:
		return
	is_attacking = true
	
	# attack in coursor direction
	hitbox.look_at(get_global_mouse_position())
	hitbox.disabled(false)
	hitbox.collision.debug_color = Color.RED
	attack_timer.start()

func _on_attack_timer_timeout() -> void:
	hitbox.disabled(true)
	hitbox.collision.debug_color = Color(0, 0.6, 0.69, 0.41)
	is_attacking = false


## Stat shown as this character's "health" (Health or Hunger). Override in subclasses.
func get_vital_stat() -> Node:
	return $Health

func _on_vital_changed(value: float, max_value: float) -> void:
	Events.player_health_changed.emit(self, value, max_value)

func _on_death() -> void:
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
