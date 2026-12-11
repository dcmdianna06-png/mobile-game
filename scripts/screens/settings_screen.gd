extends Control
## Reusable game settings/options screen (standalone or embedded overlay).

signal closed

@export var embedded_mode: bool = false

@onready var background: ColorRect = $Background
@onready var master_slider: HSlider = %MasterSlider
@onready var master_value_label: Label = %MasterValueLabel
@onready var music_slider: HSlider = %MusicSlider
@onready var music_value_label: Label = %MusicValueLabel
@onready var sfx_slider: HSlider = %SfxSlider
@onready var sfx_value_label: Label = %SfxValueLabel
@onready var mute_toggle: CheckButton = %MuteToggle
@onready var vibration_toggle: CheckButton = %VibrationToggle
@onready var fps_toggle: CheckButton = %FpsToggle
@onready var fullscreen_toggle: CheckButton = %FullscreenToggle
@onready var reset_button: Button = %ResetButton
@onready var back_button: Button = %BackButton

var _syncing_ui: bool = false


func _ready() -> void:
	if embedded_mode:
		background.color = Color(0.03, 0.05, 0.1, 0.78)

	if SettingsManager.is_mobile_platform():
		fullscreen_toggle.visible = false

	_bind_slider(master_slider, master_value_label, &"master_volume")
	_bind_slider(music_slider, music_value_label, &"music_volume")
	_bind_slider(sfx_slider, sfx_value_label, &"sfx_volume")

	mute_toggle.toggled.connect(func(pressed: bool) -> void: _on_toggle_changed(&"muted", pressed))
	vibration_toggle.toggled.connect(func(pressed: bool) -> void: _on_toggle_changed(&"vibration_enabled", pressed))
	fps_toggle.toggled.connect(func(pressed: bool) -> void: _on_toggle_changed(&"show_fps", pressed))
	fullscreen_toggle.toggled.connect(func(pressed: bool) -> void: _on_toggle_changed(&"fullscreen", pressed))

	reset_button.pressed.connect(_on_reset_pressed)
	back_button.pressed.connect(_on_back_pressed)

	_sync_from_manager()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and visible:
		_on_back_pressed()


func _bind_slider(slider: HSlider, value_label: Label, property_name: StringName) -> void:
	slider.value_changed.connect(
		func(new_value: float) -> void:
			value_label.text = "%d%%" % int(round(new_value * 100.0))
			if _syncing_ui:
				return
			SettingsManager.set(property_name, new_value)
			SettingsManager.apply_settings()
			SettingsManager.save_settings()
	)


func _on_toggle_changed(property_name: StringName, pressed: bool) -> void:
	if _syncing_ui:
		return
	SettingsManager.set(property_name, pressed)
	SettingsManager.apply_settings()
	SettingsManager.save_settings()
	SettingsManager.vibrate(15)


func _sync_from_manager() -> void:
	_syncing_ui = true
	master_slider.value = SettingsManager.master_volume
	master_value_label.text = "%d%%" % int(round(SettingsManager.master_volume * 100.0))
	music_slider.value = SettingsManager.music_volume
	music_value_label.text = "%d%%" % int(round(SettingsManager.music_volume * 100.0))
	sfx_slider.value = SettingsManager.sfx_volume
	sfx_value_label.text = "%d%%" % int(round(SettingsManager.sfx_volume * 100.0))
	mute_toggle.button_pressed = SettingsManager.muted
	vibration_toggle.button_pressed = SettingsManager.vibration_enabled
	fps_toggle.button_pressed = SettingsManager.show_fps
	fullscreen_toggle.button_pressed = SettingsManager.fullscreen
	_syncing_ui = false


func _on_reset_pressed() -> void:
	SettingsManager.reset_to_defaults()
	_sync_from_manager()
	SettingsManager.vibrate(25)


func _on_back_pressed() -> void:
	SettingsManager.vibrate(15)
	if embedded_mode:
		closed.emit()
	else:
		SceneLoader.go_to_title(false)
