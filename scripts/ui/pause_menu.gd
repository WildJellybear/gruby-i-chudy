extends CanvasLayer
## Pause menu overlay. Toggled with the "pause" action (Esc / P).
## Runs with process_mode = ALWAYS, so it can unpause the game.

@onready var resume_button: Button = %ResumeButton
@onready var quit_button: Button = %QuitButton


func _ready() -> void:
	layer = UiLayers.Layer.PAUSE_MENU
	hide()
	resume_button.pressed.connect(close)
	quit_button.pressed.connect(func(): get_tree().quit())


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		if visible:
			close()
		else:
			open()


func open() -> void:
	Game.pause(Game.PauseReason.MENU)
	show()
	resume_button.grab_focus()


func close() -> void:
	hide()
	Game.resume(Game.PauseReason.MENU)
