extends Node2D
## Base gameplay scene scaffold with touch input, HUD, pause menu, and embedded options.

@onready var player: Node2D = $Player
@onready var status_label: Label = %StatusLabel
@onready var reset_button: Button = %ResetButton
@onready var pause_button: Button = %PauseButton
@onready var hint_label: Label = %BottomHint
@onready var pause_overlay: ColorRect = %PauseOverlay
@onready var resume_button: Button = %ResumeButton
@onready var pause_options_button: Button = %PauseOptionsButton
@onready var menu_button: Button = %MenuButton
@onready var settings_overlay: Control = %SettingsOverlay

var _active_touches: Dictionary = {}
var _last_input_summary: String = "Toca o arrastra en la pantalla"


func _ready() -> void:
	reset_button.pressed.connect(_on_reset_pressed)
	pause_button.pressed.connect(_on_pause_pressed)
	resume_button.pressed.connect(_on_resume_pressed)
	pause_options_button.pressed.connect(_on_pause_options_pressed)
	menu_button.pressed.connect(_on_menu_pressed)
	settings_overlay.closed.connect(_on_settings_closed)

	SettingsManager.settings_changed.connect(_apply_hud_settings)
	get_viewport().size_changed.connect(_on_viewport_size_changed)

	_apply_hud_settings()
	_center_player()
	_update_hud()


func _process(_delta: float) -> void:
	if not get_tree().paused:
		_update_hud()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if settings_overlay.visible:
			_on_settings_closed()
		elif pause_overlay.visible:
			_on_resume_pressed()
		else:
			_on_pause_pressed()


func _unhandled_input(event: InputEvent) -> void:
	if get_tree().paused:
		return

	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed:
			_active_touches[touch.index] = touch.position
			player.set_target(touch.position)
			_last_input_summary = "Touch #%d DOWN @ %s" % [touch.index, touch.position.round()]
		else:
			_active_touches.erase(touch.index)
			_last_input_summary = "Touch #%d UP @ %s" % [touch.index, touch.position.round()]
		queue_redraw()
	elif event is InputEventScreenDrag:
		var drag := event as InputEventScreenDrag
		_active_touches[drag.index] = drag.position
		player.set_target(drag.position)
		_last_input_summary = "Drag #%d @ %s" % [drag.index, drag.position.round()]
		queue_redraw()


func _draw() -> void:
	var vp_size: Vector2 = get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, vp_size), Color(0.06, 0.09, 0.16, 1.0), true)

	var grid_step: float = 90.0
	var grid_color := Color(0.15, 0.22, 0.34, 0.45)
	var x: float = grid_step
	while x < vp_size.x:
		draw_line(Vector2(x, 0.0), Vector2(x, vp_size.y), grid_color, 1.0)
		x += grid_step
	var y: float = grid_step
	while y < vp_size.y:
		draw_line(Vector2(0.0, y), Vector2(vp_size.x, y), grid_color, 1.0)
		y += grid_step

	for touch_idx in _active_touches.keys():
		var pos: Vector2 = _active_touches[touch_idx]
		draw_circle(pos, 34.0, Color(0.98, 0.75, 0.14, 0.22))
		draw_arc(pos, 34.0, 0.0, TAU, 28, Color(0.98, 0.75, 0.14, 0.9), 2.5, true)


func _center_player() -> void:
	var center: Vector2 = get_viewport_rect().size * 0.5
	player.reset_to(center)


func _apply_hud_settings() -> void:
	status_label.visible = SettingsManager.show_fps


func _on_reset_pressed() -> void:
	SettingsManager.vibrate(20)
	_active_touches.clear()
	_last_input_summary = "Posición reiniciada"
	_center_player()
	queue_redraw()


func _on_pause_pressed() -> void:
	SettingsManager.vibrate(15)
	_active_touches.clear()
	queue_redraw()
	get_tree().paused = true
	pause_overlay.visible = true


func _on_resume_pressed() -> void:
	SettingsManager.vibrate(15)
	pause_overlay.visible = false
	settings_overlay.visible = false
	get_tree().paused = false


func _on_pause_options_pressed() -> void:
	SettingsManager.vibrate(15)
	settings_overlay.visible = true


func _on_settings_closed() -> void:
	settings_overlay.visible = false


func _on_menu_pressed() -> void:
	SettingsManager.vibrate(20)
	SceneLoader.go_to_title(true)


func _on_viewport_size_changed() -> void:
	queue_redraw()


func _update_hud() -> void:
	if status_label.visible:
		var vp_size: Vector2 = get_viewport_rect().size.round()
		status_label.text = (
			"FPS: %d | Viewport: %dx%d\nTouches: %d"
			% [Engine.get_frames_per_second(), int(vp_size.x), int(vp_size.y), _active_touches.size()]
		)
	hint_label.text = _last_input_summary
