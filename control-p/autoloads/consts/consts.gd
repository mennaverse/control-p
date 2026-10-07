extends Node


# Physics layers
const ENEMY_LAYER: int = 1
const PLAYER_LAYER: int = 1 << 1
const NAVIGATION_IGNORE_LAYER: int = 1 << 3

# Collision mask layers
const ENEMY_MASK: int = 2
const PLAYER_MASK: int = 3

# Render layers
const LIGHT_LAYER: int = 1 << 1
const GUN_LAYER: int = 1 << 19

const AUTOSAVE_SLOT: String = "autosave"
