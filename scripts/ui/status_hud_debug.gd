
extends CanvasLayer

## Quick manual test for StatusHUD. Run this scene directly (F6).
## Damage and Heal affect the active character's vital stat or the standalone gauge.

## Amount of points added or removed by the debug buttons.
@export var step: float = 10.0

## Reference to the HUD being tested.
@onready var hud: StatusHUD = $StatusHUD


## Connects debug buttons to character switching and vital stat modification.
func _ready() -> void:
	layer = UiLayers.Layer.DEBUG_HUD
	
	$Panel/Buttons/Swap.pressed.connect(_on_swap)
	$Panel/Buttons/Damage.pressed.connect(_change.bind(-step))
	$Panel/Buttons/Heal.pressed.connect(_change.bind(step))
	$Panel/Buttons/DrinkPotion.pressed.connect(_drink_potion)
	$Panel/Buttons/ChangeMap.pressed.connect(_change_map)


## Switches the active character displayed by the HUD.
func _on_swap() -> void:
	var other := StatusHUD.Character.CHUDY if hud.active_character == StatusHUD.Character.GRUBY \
			else StatusHUD.Character.GRUBY
	hud.set_active_character(other)


## Increases or decreases the active character's vital stat for debugging purposes.
func _change(amount: float) -> void:
	var p := Game.player

	# Allow testing the HUD without an actual player instance.
	if p == null:
		var gauge := hud.get_gauge(hud.active_character)
		gauge.value += amount
		return

	var stat := p.get_vital_stat()

	# Positive values restore hunger, negative values consume it.
	if stat is Hunger:
		if amount > 0.0:
			stat.feed(amount)
		else:
			stat.decrease_hunger(-amount)

	# Positive values restore health, negative values deal damage.
	elif stat is Health:
		if amount > 0.0:
			stat.heal(int(amount))
		else:
			stat.take_dmg(int(-amount))

func _drink_potion() -> void:
	if not is_instance_valid(Game.player):
		return

	Game.player.apply_magic_potion()
	
func _change_map() -> void:
	NavigationManager.go_to_level("tutorial")
