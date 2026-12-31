class_name StatusHUD
extends CanvasLayer

enum Character { GRUBY, CHUDY }
enum SecondaryPlacement { BELOW, RIGHT }

@export var active_character: Character = Character.GRUBY:
	set(c):
		active_character = c
		if is_node_ready():
			_layout(true)

@export var secondary_placement: SecondaryPlacement = SecondaryPlacement.BELOW:
	set(p):
		secondary_placement = p
		if is_node_ready():
			_layout(false)

@export var active_diameter: float = 72.0
@export var inactive_diameter: float = 52.0
@export var margin: Vector2 = Vector2(16, 16)
@export var spacing: float = 6.0
@export var swap_duration: float = 0.25
## Tint of the inactive gauge, to push it into the background.
@export var inactive_modulate: Color = Color(1, 1, 1, 0.75)

# Looked up lazily so setters work even before the HUD enters the tree.
var health_gauge: StatGauge:
	get: return get_node("%HealthGauge")
var hunger_gauge: StatGauge:
	get: return get_node("%HungerGauge")

var _layout_tween: Tween


func _ready() -> void:
	layer = UiLayers.Layer.STATUS_HUD
	
	_layout(false)
	Events.player_changed.connect(_on_player_changed)
	Events.player_health_changed.connect(_on_player_health_changed)
	if Game.player != null:
		_on_player_changed(Game.player)


func set_active_character(c: Character, animate: bool = true) -> void:
	active_character = c # setter animates
	if not animate:
		_layout(false)


func get_gauge(c: Character) -> StatGauge:
	return health_gauge if c == Character.CHUDY else hunger_gauge


## Which HUD slot a player character belongs to. Gruby is the one whose "health" is hunger.
func character_of(p: Player) -> Character:
	return Character.GRUBY if p.get_vital_stat() is Hunger else Character.CHUDY


func _on_player_changed(p: Player) -> void:
	if p != null:
		set_active_character(character_of(p))


func _on_player_health_changed(p: Player, value: float, max_value: float) -> void:
	var gauge := get_gauge(character_of(p))
	if max_value > 0.0:
		gauge.max_value = max_value
	gauge.value = value


func _layout(animate: bool) -> void:
	var active := get_gauge(active_character)
	var inactive := get_gauge(Character.CHUDY if active_character == Character.GRUBY else Character.GRUBY)

	# Draw the active gauge on top in case they overlap mid-animation.
	active.move_to_front()

	var active_size := active.get_size_for_diameter(active_diameter)
	var inactive_size := inactive.get_size_for_diameter(inactive_diameter)

	var active_pos := margin
	var inactive_pos: Vector2
	match secondary_placement:
		SecondaryPlacement.BELOW:
			inactive_pos = margin + Vector2((active_size.x - inactive_size.x) * 0.5, active_size.y + spacing)
		SecondaryPlacement.RIGHT:
			inactive_pos = margin + Vector2(active_size.x + spacing, (active_diameter - inactive_diameter) * 0.5)

	if _layout_tween:
		_layout_tween.kill()

	if not animate or swap_duration <= 0.0:
		_apply(active, active_pos, active_diameter, Color.WHITE)
		_apply(inactive, inactive_pos, inactive_diameter, inactive_modulate)
		return

	_layout_tween = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tween_to(active, active_pos, active_diameter, Color.WHITE)
	_tween_to(inactive, inactive_pos, inactive_diameter, inactive_modulate)


func _apply(g: StatGauge, pos: Vector2, d: float, tint: Color) -> void:
	g.diameter = d
	g.position = pos
	g.modulate = tint


func _tween_to(g: StatGauge, pos: Vector2, d: float, tint: Color) -> void:
	_layout_tween.tween_property(g, "diameter", d, swap_duration)
	_layout_tween.tween_property(g, "position", pos, swap_duration)
	_layout_tween.tween_property(g, "modulate", tint, swap_duration)
