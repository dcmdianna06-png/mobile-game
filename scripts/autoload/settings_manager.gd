extends Node
## Persistent game settings manager backed by user://settings.cfg.

signal settings_changed

const SETTINGS_PATH := "user://settings.cfg"
const SECTION_AUDIO := "audio"
const SECTION_GAMEPLAY := "gameplay"
const SECTION_DISPLAY := "display"

const DEFAULTS := {
	"master_volume": 0.85,
	"music_volume": 0.80,
	"sfx_volume": 0.90,
	"muted": false,
	"vibration_enabled": true,
	"show_fps": true,
	"fullscreen": false,
}

var master_volume: float = DEFAULTS["master_volume"]
var music_volume: float = DEFAULTS["music_volume"]
var sfx_volume: float = DEFAULTS["sfx_volume"]
var muted: bool = DEFAULTS["muted"]
var vibration_enabled: bool = DEFAULTS["vibration_enabled"]
var show_fps: bool = DEFAULTS["show_fps"]
var fullscreen: bool = DEFAULTS["fullscreen"]


func _ready() -> void:
	# Handle Android hardware/gesture back button per screen instead of quitting immediately.
	get_tree().set_quit_on_go_back(false)
	load_settings()
	apply_settings()


func load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) != OK:
		return

	master_volume = clampf(float(config.get_value(SECTION_AUDIO, "master_volume", DEFAULTS["master_volume"])), 0.0, 1.0)
	music_volume = clampf(float(config.get_value(SECTION_AUDIO, "music_volume", DEFAULTS["music_volume"])), 0.0, 1.0)
	sfx_volume = clampf(float(config.get_value(SECTION_AUDIO, "sfx_volume", DEFAULTS["sfx_volume"])), 0.0, 1.0)
	muted = bool(config.get_value(SECTION_AUDIO, "muted", DEFAULTS["muted"]))
	vibration_enabled = bool(config.get_value(SECTION_GAMEPLAY, "vibration_enabled", DEFAULTS["vibration_enabled"]))
	show_fps = bool(config.get_value(SECTION_GAMEPLAY, "show_fps", DEFAULTS["show_fps"]))
	fullscreen = bool(config.get_value(SECTION_DISPLAY, "fullscreen", DEFAULTS["fullscreen"]))


func save_settings() -> void:
	var config := ConfigFile.new()
	config.set_value(SECTION_AUDIO, "master_volume", master_volume)
	config.set_value(SECTION_AUDIO, "music_volume", music_volume)
	config.set_value(SECTION_AUDIO, "sfx_volume", sfx_volume)
	config.set_value(SECTION_AUDIO, "muted", muted)
	config.set_value(SECTION_GAMEPLAY, "vibration_enabled", vibration_enabled)
	config.set_value(SECTION_GAMEPLAY, "show_fps", show_fps)
	config.set_value(SECTION_DISPLAY, "fullscreen", fullscreen)
	config.save(SETTINGS_PATH)


func apply_settings() -> void:
	_apply_bus_volume(&"Master", master_volume, muted)
	_apply_bus_volume(&"Music", music_volume, false)
	_apply_bus_volume(&"SFX", sfx_volume, false)

	if not is_mobile_platform():
		var target_mode := (
			DisplayServer.WINDOW_MODE_FULLSCREEN
			if fullscreen
			else DisplayServer.WINDOW_MODE_WINDOWED
		)
		if DisplayServer.window_get_mode() != target_mode:
			DisplayServer.window_set_mode(target_mode)

	settings_changed.emit()


func reset_to_defaults() -> void:
	master_volume = DEFAULTS["master_volume"]
	music_volume = DEFAULTS["music_volume"]
	sfx_volume = DEFAULTS["sfx_volume"]
	muted = DEFAULTS["muted"]
	vibration_enabled = DEFAULTS["vibration_enabled"]
	show_fps = DEFAULTS["show_fps"]
	fullscreen = DEFAULTS["fullscreen"]
	save_settings()
	apply_settings()


func vibrate(duration_ms: int = 25) -> void:
	if vibration_enabled:
		Input.vibrate_handheld(duration_ms)


func is_mobile_platform() -> bool:
	return OS.has_feature("mobile") or OS.get_name() in ["Android", "iOS"]


func _apply_bus_volume(bus_name: StringName, linear_value: float, force_mute: bool) -> void:
	var bus_idx := AudioServer.get_bus_index(bus_name)
	if bus_idx == -1:
		return
	var clamped := clampf(linear_value, 0.0, 1.0)
	AudioServer.set_bus_mute(bus_idx, force_mute or clamped <= 0.001)
	AudioServer.set_bus_volume_db(bus_idx, linear_to_db(maxf(clamped, 0.001)))
