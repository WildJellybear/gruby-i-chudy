@warning_ignore_start("unused_signal")
extends Node
# Event manager is a node that provides just a list of signals.
# Each signal, ideally, SHOULD follow the one emitter, many listeners principle.
# For each signal, the writer or writers MUST be documented in the comments.
# Readers MAY be documented, but are not required.

## Emitted by the Game autoload when a new/different player instance is assigned.
##
## Should be listened to by each object which directly uses the player instance,
## in order to keep the referenced instance up-to-date.
signal player_changed(player: Player)

## Emitted by the Flag autoload when a Flag is raised/lowered, 
## except for the initial load.
##
## Should be listened to only by objects which need access to updates on EVERY flag.
## For objects which only need to listen to updates on Flag resource F, use
## F.flag_changed signal instead.
signal flag_changed(flag: Flag, value: bool)

## Emitted by the Enemy instance 
## when the instance spots the player,
##
## May be listened to by objects which use the information
## on currently chasing enemies
signal start_player_chase(enemy: Enemy)

## Emitted by the Enemy instance 
## when the instance loses focus on the player,
##
## May be listened to by objects which use the information
## on currently chasing enemies
signal stop_player_chase(enemy: Enemy)

############ Items ###########
## Emitted by the Inventory autoload when the full inventory UI is opened or closed.
signal inventory_toggled(is_open: bool)

## Emitted by the Inventory autoload when the player uses an item from the hotbar.
## Listeners (e.g. Gruby, Chudy) should apply item effects based on item.type and item.effect_value.
signal item_used(item: InventoryItemData, user: Player)

## Emitted by the Inventory autoload when an item is added to the inventory.
signal item_picked_up(item: InventoryItemData)

## Emitted by the Inventory autoload when an item is dropped into the world.
signal item_dropped(item: InventoryItemData)

########## Character state ###########

## Emitted by the Enemy instance
## when it's health drops to 0.
##
## May be listened by game manager to determine e.g. loot drop
signal enemy_dead(enemy: Enemy)

## Emitted by Player instance
## when it's health drops to 0.
##
## Listened by game manager (not yet though)
signal player_dead(player: Player)

## Emitted by Gruby
## when his hunger reaches maximum level.
##
## Lisntened by game manager (not yet though)
signal gruby_starving(gruby: Player)

## Emitted by Player instance
## when its vital stat changes (Health for Chudy, Hunger for Gruby).
## Value is "health-like": lower is worse, 0 means depleted.
##
## Listened by StatusHUD
signal player_health_changed(player: Player, value: float, max_value: float)

########### Pause/Start #########

## Emitted by the Game autoload
## when the SceneTree becomes paused or unpaused.
##
## May be listened to by objects which react to the game being paused
## (e.g. music, animations).
signal pause_changed(is_paused: bool)

######## Passage ##########

## Emitted by Passage instance
## when player enters exclusive area (uses exclusive passage)
## 
## Listened by game manager
signal exclusive_area_entered(player: Player)

## Emitted by Passage instance
## when player exits exclusive area (uses exclusive passage)
## 
## Listened by game manager
signal exclusive_area_exited(player: Player)

## Emitted by Passage instance
## when player starts travel
## 
## Listened by game manager
signal travel_started(player: Player)

## Emitted by Passage instance
## when player finishes travel
## 
## Listened by game manager
signal travel_finished(player: Player)

########## Navigation #########

## Emitted by NavigationManager
## When player is spawned in another level
##
## Lisntened by GameManager
signal player_spawned(position: Vector2)

## Emitted by NavigationManager
## before changing level
##
## Listened by nothing at the moment
signal level_changing()

## Emitted by NavigationManager
## after changing level
##
## Listened by nothing at the moment
signal level_changed()

## Emitted by NavigationManager
## When error occurs after level_changing was called
##
## Needs to be listened by everything that listens to level_changing
signal level_changing_cancelled()
