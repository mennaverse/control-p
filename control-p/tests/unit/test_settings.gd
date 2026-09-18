extends GutTest

func _make_settings() -> Settings:
	var settings: Settings = Settings.new()
	settings.render_scaling = 0.75
	settings.master_volume = 0.5
	settings.music_volume = 0.4
	settings.sound_volume = 0.3
	return settings


func test_to_config_writes_values_in_sections() -> void:
	var settings: Settings = _make_settings()
	var config: ConfigFile = ConfigFile.new()
	settings.to_config(config)
	assert_eq(config.get_value("graphics", "render_scaling"), 0.75)
	assert_eq(config.get_value("audio", "master_volume"), 0.5)
	assert_eq(config.get_value("audio", "music_volume"), 0.4)
	assert_eq(config.get_value("audio", "sound_volume"), 0.3)


func test_from_config_reads_values() -> void:
	var config: ConfigFile = ConfigFile.new()
	config.set_value("graphics", "render_scaling", 0.6)
	config.set_value("audio", "master_volume", 0.2)
	config.set_value("audio", "music_volume", 0.8)
	config.set_value("audio", "sound_volume", 0.9)
	var settings: Settings = Settings.from_config(config)
	assert_eq(settings.render_scaling, 0.6)
	assert_eq(settings.master_volume, 0.2)
	assert_eq(settings.music_volume, 0.8)
	assert_eq(settings.sound_volume, 0.9)


func test_from_config_uses_defaults_when_keys_missing() -> void:
	var config: ConfigFile = ConfigFile.new()
	var settings: Settings = Settings.from_config(config)
	assert_eq(settings.render_scaling, 1.0)
	assert_eq(settings.master_volume, 1.0)
	assert_eq(settings.music_volume, 1.0)
	assert_eq(settings.sound_volume, 1.0)


func test_roundtrip_preserves_values() -> void:
	var original: Settings = _make_settings()
	var config: ConfigFile = ConfigFile.new()
	original.to_config(config)
	var loaded: Settings = Settings.from_config(config)
	assert_eq(loaded.render_scaling, original.render_scaling)
	assert_eq(loaded.master_volume, original.master_volume)
	assert_eq(loaded.music_volume, original.music_volume)
	assert_eq(loaded.sound_volume, original.sound_volume)