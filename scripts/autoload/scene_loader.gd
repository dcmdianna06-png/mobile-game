extends Node
## Centralized scene transition and threaded loading coordinator.

const TITLE_SCENE := "res://scenes/screens/title_screen.tscn"
const LOADING_SCENE := "res://scenes/screens/loading_screen.tscn"
const SETTINGS_SCENE := "res://scenes/screens/settings_screen.tscn"
const GAME_SCENE := "res://scenes/game/game.tscn"

var pending_scene_path: String = ""
var _is_transitioning: bool = false


func load_scene(scene_path: String, use_loading_screen: bool = true) -> void:
	if _is_transitioning or scene_path.is_empty():
		return

	_is_transitioning = true
	get_tree().paused = false

	if use_loading_screen:
		pending_scene_path = scene_path
		call_deferred("_perform_change_scene_file", LOADING_SCENE, true)
		return

	pending_scene_path = ""
	call_deferred("_perform_change_scene_file", scene_path, false)


func finish_threaded_transition(packed_scene: PackedScene) -> void:
	pending_scene_path = ""
	get_tree().paused = false
	call_deferred("_perform_change_scene_packed", packed_scene)


func _perform_change_scene_file(scene_path: String, keep_transitioning: bool) -> void:
	var err := get_tree().change_scene_to_file(scene_path)
	if err != OK:
		push_error("SceneLoader: failed to load scene '%s' (%s)" % [scene_path, error_string(err)])
		_is_transitioning = false
		return
	if not keep_transitioning:
		_is_transitioning = false


func _perform_change_scene_packed(packed_scene: PackedScene) -> void:
	var err := get_tree().change_scene_to_packed(packed_scene)
	if err != OK:
		push_error("SceneLoader: failed to switch to packed scene (%s)" % error_string(err))
	_is_transitioning = false


func cancel_transition() -> void:
	pending_scene_path = ""
	_is_transitioning = false


func go_to_title(use_loading_screen: bool = false) -> void:
	load_scene(TITLE_SCENE, use_loading_screen)


func go_to_game() -> void:
	load_scene(GAME_SCENE, true)


func go_to_settings() -> void:
	load_scene(SETTINGS_SCENE, false)
