class_name AudioReference
extends Node


const PLAYER: NodePath = "Player"
const GRENADE_LAUNCHER: NodePath = "GrenadeLauncher"
const EXPLOSION: NodePath = "Explosion"
const SHOOT: NodePath = "Shoot"


enum Type {
	SOUND,
	SOUND_3D,
	MUSIC,
	GUI,
}


@export_category("Stream")
@export var type: Type = Type.SOUND
@export var stream: AudioStream

@export_category("Mix")
@export var bus: StringName = &"SFX"
@export var volume_db: float = 0.0
@export var pitch_randomize: bool = false
@export var pitch_diff: float = 0.05
@export var pitch: float = 1.0

@export_category("3D")
@export var max_distance: float = 30.0
