
extends Node


const MAX_MUSIC_PLAYERS: int = 1
const MAX_GUI_SFX: int = 8
const MAX_SFX: int = 32

const BUS_MUSIC: StringName = &"Music"
const BUS_SFX: StringName = &"SFX"
const BUS_PLAYER: StringName = &"Player"
const BUS_ENEMIES: StringName = &"Enemies"
const BUS_WEAPONS: StringName = &"Weapons"
const BUS_AMBIENT: StringName = &"Ambient"

var music_pool: Array[AudioStreamPlayer] = []
var unpausable_sfx_pool: Array[AudioStreamPlayer] = []
var sfx_pool: Array[AudioStreamPlayer] = []
var sfx3d_pool: Array[AudioStreamPlayer3D] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	for i in MAX_MUSIC_PLAYERS:
		var p: AudioStreamPlayer = AudioStreamPlayer.new()
		p.bus = &"Music"
		add_child(p)
		music_pool.append(p)
	
	for i in MAX_SFX:
		var p: AudioStreamPlayer = AudioStreamPlayer.new()
		p.process_mode = Node.PROCESS_MODE_PAUSABLE
		p.bus = &"SFX"
		
		add_child(p)
		sfx_pool.append(p)
	
	for i in MAX_SFX:
		var p: AudioStreamPlayer3D = AudioStreamPlayer3D.new()
		p.process_mode = Node.PROCESS_MODE_PAUSABLE
		p.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
		p.unit_size = 5.0
		p.max_distance = 40.0
		p.bus = &"SFX"
		
		add_child(p)
		sfx3d_pool.append(p)
	
	for i in MAX_GUI_SFX:
		var p: AudioStreamPlayer = AudioStreamPlayer.new()
		p.bus = &"SFX"
		p.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
		
		add_child(p)
		unpausable_sfx_pool.append(p)


func play_audio(audio: AudioReference, position: Vector3 = Vector3.ZERO) -> void:
	if not audio:
		return
	
	var params: Dictionary = {
		"volume_db": audio.volume_db,
		"pitch_randomize": audio.pitch_randomize,
		"pitch_diff": audio.pitch_diff,
		"pitch": audio.pitch,
		"max_distance": audio.max_distance,
	}
	
	match audio.type:
		AudioReference.Type.GUI:
			play_sfx(audio.stream, audio.bus, params)
		AudioReference.Type.MUSIC:
			play_music(audio.stream)
		AudioReference.Type.SOUND:
			play_sfx(audio.stream, audio.bus, params)
		AudioReference.Type.SOUND_3D:
			play_sfx_3d(position, audio.stream, audio.bus, params)


func play_music(stream: AudioStream) -> void:
	var p: AudioStreamPlayer = _get_from_pool(music_pool)
	if not p:
		return
	
	await _fade_out(p)
	
	p.stream = stream
	p.play()
	
	_fade_in(p)


func play_sfx(stream: AudioStream, bus: StringName, params: Dictionary) -> void:
	var p: AudioStreamPlayer = _get_free(sfx_pool)
	if not p:
		return
	
	var pitch: float = _get_pitch(params)
	
	p.bus = bus
	p.stream = stream
	p.pitch_scale = pitch
	p.volume_db = params.get("volume_db", 0.0)
	p.play()


func play_sfx_3d(
		position: Vector3,
		stream: AudioStream,
		bus: StringName,
		params: Dictionary,
) -> void:
	var p: AudioStreamPlayer3D = _get_free_3d(sfx3d_pool)
	if not p:
		return
	
	var pitch: float = _get_pitch(params)
	
	p.bus = bus
	p.stream = stream
	p.global_position = position
	p.pitch_scale = pitch
	p.volume_db = params.get("volume_db", 0.0)
	p.play()


func set_bus_volume(bus: StringName, linear: float) -> void:
	AudioServer.set_bus_volume_linear(
		AudioServer.get_bus_index(bus),
		linear
	)


func _get_pitch(params: Dictionary) -> float:
	var pitch: float = params.get("pitch", 1.0)
	
	if params.get("randomize_pitch", false):
		var pitch_diff: float = params.get("pitch_diff", 0.05)
		pitch = randf_range(pitch - pitch_diff, pitch + pitch_diff)
	
	return pitch


func _get_free(pool: Array[AudioStreamPlayer]) -> Variant:
	for p in pool:
		if not p.playing:
			return p
	
	return null


func _get_free_3d(pool: Array[AudioStreamPlayer3D]) -> Variant:
	for p in pool:
		if not p.playing:
			return p
	
	return null


func _get_from_pool(pool: Array) -> Variant:
	for p: AudioStreamPlayer in pool:
		return p
	
	return null


func _fade_in(player: AudioStreamPlayer) -> void:
	await create_tween().tween_property(player, "volume_db", 0.0, 1.0).finished


func _fade_out(player: AudioStreamPlayer) -> void:
	await create_tween().tween_property(player, "volume_db", -80.0, 1.0).finished
