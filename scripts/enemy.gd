extends CharacterBody2D
class_name Enemy

enum Behavior {
	CHASE,
	ESCAPE
}

## Delay before enemy attacks, gives player a chance to dodge
const ATTACK_DELAY: float = 0.5

## Określa, czy przeciwnik ściga gracza, czy przed nim ucieka.
@export var behavior: Behavior = Behavior.CHASE

## Prędkość poruszania się w pikselach na sekundę.
@export var speed: float = 80.0

## Czas pomiędzy aktualizacjami celu nawigacji w sekundach.
@export_range(0.05, 1.0, 0.05) var path_update_interval: float = 0.2
var needs_path_update: bool = true

## Minimalna zmiana pozycji gracza wymagająca aktualizacji celu.
@export var path_update_distance: float = 4.0

var player_chase: bool = false
var player: Player = null
var path_update_timer: float = 0.0
## tells if hitbox is active
var is_attacking: bool = false
## tells if enemy has to wait for another attack
var is_attack_on_cd: bool = false

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var navigation_agent: NavigationAgent2D = $NavigationAgent2D
@onready var hit_box: HitBox = $HitBox
@onready var attack_range: Area2D = $AttackRange
@onready var attack_timer: Timer = $AttackTimer
@onready var attack_cd: Timer = $AttackCD


func _ready() -> void:
	attack_range.body_entered.connect(_on_attack_range_body_entered)
	attack_timer.timeout.connect(_on_attack_timer_timeout)
	attack_cd.timeout.connect(_on_attack_cd_timeout)
	
	animated_sprite_2d.play("idle")
	hit_box.collision.set_deferred("disabled", true)
	

func _process(delta: float) -> void:
	if is_instance_valid(player) and not is_attacking:
		hit_box.look_at(player.global_position)

func _physics_process(delta: float) -> void:
	velocity = Vector2.ZERO

	if not is_attacking and is_instance_valid(player):
		match behavior:
			Behavior.CHASE:
				chase_player(delta)
			Behavior.ESCAPE:
				escape_from_player()

	update_animation()
	move_and_slide()


# Podąża za graczem, omijając przeszkody
# za pomocą systemu nawigacji Godota
func chase_player(delta: float) -> void:
	if NavigationServer2D.map_get_iteration_id(
		navigation_agent.get_navigation_map()
	) == 0:
		return

	path_update_timer -= delta

	if needs_path_update or path_update_timer <= 0.0:
		var target_distance: float = (
			navigation_agent.target_position.distance_to(
				player.global_position
			)
		)

		if needs_path_update or target_distance >= path_update_distance:
			navigation_agent.target_position = player.global_position
			needs_path_update = false

		path_update_timer = path_update_interval

	if navigation_agent.is_navigation_finished():
		return

	var next_position: Vector2 = (
		navigation_agent.get_next_path_position()
	)

	velocity = global_position.direction_to(next_position) * speed


# Ucieka w kierunku przeciwnym do gracza
func escape_from_player() -> void:
	var direction: Vector2 = player.global_position.direction_to(
		global_position
	)

	velocity = direction * speed


# Aktualizuje animację oraz kierunek patrzenia
func update_animation() -> void:
	var frames: SpriteFrames = animated_sprite_2d.sprite_frames
	var animation_name: StringName = "idle"

	if velocity != Vector2.ZERO:
		if frames.has_animation("side_movement") and \
			frames.get_frame_count("side_movement") > 0:
			animation_name = "side_movement"

	animated_sprite_2d.play(animation_name)

	if velocity.x != 0:
		animated_sprite_2d.flip_h = velocity.x < 0

######### Combat #########

## Starts an attack if the character is able to act and is not already attacking.
func begin_attack() -> void:
	if is_attacking or is_attack_on_cd:
		return

	if not is_instance_valid(player):
		return

	var target := player.global_position

	# Lock the attack direction before the windup.
	if not hit_box.global_position.is_equal_approx(target):
		hit_box.look_at(target)

	is_attacking = true

	await get_tree().create_timer(ATTACK_DELAY).timeout

	hit_box.collision.set_deferred("disabled", false)
	hit_box.play_attack_effect(attack_timer.wait_time)
	#hit_box.collision.debug_color = Color.RED
	attack_timer.start()

## Ends the current attack and starts the attack cooldown.
func stop_attack() -> void:
	print("stop_attack")
	print_stack()
	attack_timer.stop()

	hit_box.collision.set_deferred("disabled", true)
	hit_box.stop_attack_effect()
	hit_box.collision.debug_color = Color(0, 0.6, 0.69, 0.41)
	is_attacking = false
	is_attack_on_cd = true
	attack_cd.start()

## Ends the current attack when the attack timer expires.
func _on_attack_timer_timeout() -> void:
	stop_attack()

## Turns off cd flag and check if player remains in attack range
func _on_attack_cd_timeout() -> void:
	is_attack_on_cd = false
	# attack player in range, has to be checked here in case player stays in range
	if not is_attacking and is_instance_valid(player) and attack_range.overlaps_body(player):
		begin_attack()

## AttackRange detects player and triggers attack when target is in range
func _on_attack_range_body_entered(body: Node2D) -> void:
	var p := body as Player
	assert(p != null, "Invalid object entered")
	if p == player:
		begin_attack()

# Wykrywa wejście gracza w obszar przeciwnika
func _on_chase_area_body_entered(body: Node2D) -> void:
	if not body is Player:
		return

	if is_instance_valid(player):
		return

	player = body as Player
	path_update_timer = 0.0
	needs_path_update = true

	if behavior == Behavior.CHASE:
		player_chase = true
		Events.start_player_chase.emit(self)


# Wykrywa opuszczenie obszaru przeciwnika
func _on_chase_area_body_exited(body: Node2D) -> void:
	if body != player:
		return

	player = null
	if player_chase:
		player_chase = false
		Events.stop_player_chase.emit(self)


## Handles death signal from Health component
## TODO: Probably move handling to game manager
func _on_death() -> void:
	print("Enemy died!")
	Events.enemy_dead.emit(self)
	self.queue_free()
