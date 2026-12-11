extends Node2D
## Main prototype scene for testing touchscreen input on Linux tablet and Android.

@onready var player: Node2D = $Player
@onready var status_label: Label = $HUD/MarginContainer/VBoxContainer/TopBar/StatusLabel
@onready var reset_button: Button = $HUD/MarginContainer/VBoxContainer/TopBar/ResetButton
@onready var hint_label: Label = $HUD/MarginContainer/VBoxContainer/BottomHint

var _active_touches: Dictionary = {}
var _last_input_summary: String = "Toca o arrastra en la pantalla"


func _ready() -> void:
	reset_button.pressed.connect(_on_reset_pressed)
	get_viewport().size_changed.connect(_on_viewport_size_changed)
	_center_player()
	_update_hud()


func _process(_delta: float) -> void:
	_update_hud()


func _unhandled_input(event: InputEvent) -> void:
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

	# Subtle reference grid so movement and aspect scaling are easy to see.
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

	# Visual multitouch indicators for verifying tablet/phone touch points.
	for touch_idx in _active_touches.keys():
		var pos: Vector2 = _active_touches[touch_idx]
		draw_circle(pos, 34.0, Color(0.98, 0.75, 0.14, 0.22))
		draw_arc(pos, 34.0, 0.0, TAU, 28, Color(0.98, 0.75, 0.14, 0.9), 2.5, true)


func _center_player() -> void:
	var center: Vector2 = get_viewport_rect().size * 0.5
	player.reset_to(center)


func _on_reset_pressed() -> void:
	_active_touches.clear()
	_last_input_summary = "Posición reiniciada"
	_center_player()
	queue_redraw()


func _on_viewport_size_changed() -> void:
	queue_redraw()


func _update_hud() -> void:
	var vp_size: Vector2 = get_viewport_rect().size.round()
	status_label.text = (
		"FPS: %d | OS: %s | Viewport: %dx%d\nTouches activos: %d"
		% [Engine.get_frames_per_second(), OS.get_name(), int(vp_size.x), int(vp_size.y), _active_touches.size()]
	)
	hint_label.text = _last_input_summary
