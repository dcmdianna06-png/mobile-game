extends Control
## Generic mobile title / home screen.

@onready var play_button: Button = %PlayButton
@onready var options_button: Button = %OptionsButton
@onready var quit_button: Button = %QuitButton
@onready var version_label: Label = %VersionLabel


func _ready() -> void:
	play_button.pressed.connect(_on_play_pressed)
	options_button.pressed.connect(_on_options_pressed)
	quit_button.pressed.connect(_on_quit_pressed)

	if OS.has_feature("web"):
		quit_button.visible = false

	var app_version := str(ProjectSettings.get_setting("application/config/version", "0.1.0"))
	version_label.text = "v%s • %s" % [app_version, OS.get_name()]


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		get_tree().quit()


func _on_play_pressed() -> void:
	SettingsManager.vibrate()
	SceneLoader.go_to_game()


func _on_options_pressed() -> void:
	SettingsManager.vibrate()
	SceneLoader.go_to_settings()


func _on_quit_pressed() -> void:
	SettingsManager.vibrate()
	get_tree().quit()
