extends RefCounted
class_name UiLayers
## Defines shared CanvasLayer priorities for the game UI.
## Higher layers are rendered above lower layers.

enum Layer {
	WORLD = 0,
	INVENTORY = 1,
	STATUS_HUD = 1,
	DEBUG_HUD = 10,
	MESSAGES = 15,
	DIALOGUE = 16,
	PAUSE_MENU = 20
}

## Drawing priorities within the message CanvasLayer.
const DISMISSING_HINT_Z_INDEX: int = -1
const MAX_HINT_DISTANCE_PRIORITY: int = 2047
const PRIMARY_HINT_Z_INDEX_OFFSET: int = 2048
const GLOBAL_MESSAGE_Z_INDEX: int = 4096
