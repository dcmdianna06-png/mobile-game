extends Control
## Async screen loader using Godot's threaded ResourceLoader.

const MIN_DISPLAY_SECONDS := 0.45
const TIPS := [
	"Consejo: Toca o arrastra en cualquier parte del área de juego.",
	"Puedes ajustar volumen, vibración y HUD de FPS en Opciones.",
	"Diseño portrait escalable pensado para tablet Linux y APK Android.",
]

@onready var progress_bar: ProgressBar = %ProgressBar
@onready var percent_label: Label = %PercentLabel
@onready var tip_label: Label = %TipLabel

var _target_path: String = ""
var _elapsed: float = 0.0
var _progress: Array = [0.0]
var _finished: bool = false


func _ready() -> void:
	_target_path = SceneLoader.pending_scene_path
	tip_label.text = TIPS[randi() % TIPS.size()]

	if _target_path.is_empty():
		_abort_to_title("No hay escena pendiente para cargar.")
		return

	var err := ResourceLoader.load_threaded_request(_target_path)
	if err != OK:
		_abort_to_title("Error iniciando carga (%s)." % error_string(err))


func _process(delta: float) -> void:
	if _finished or _target_path.is_empty():
		return

	_elapsed += delta
	var status := ResourceLoader.load_threaded_get_status(_target_path, _progress)

	var raw_progress := 0.0
	if _progress.size() > 0:
		raw_progress = float(_progress[0])

	var time_ratio := clampf(_elapsed / MIN_DISPLAY_SECONDS, 0.0, 1.0)
	var visual_ratio := minf(raw_progress, time_ratio) if status == ResourceLoader.THREAD_LOAD_LOADED else minf(raw_progress, 0.95)

	if status == ResourceLoader.THREAD_LOAD_LOADED:
		visual_ratio = time_ratio
		_update_progress_ui(visual_ratio)
		if _elapsed >= MIN_DISPLAY_SECONDS:
			_finished = true
			var packed := ResourceLoader.load_threaded_get(_target_path) as PackedScene
			if packed != null:
				SceneLoader.finish_threaded_transition(packed)
			else:
				_abort_to_title("El recurso cargado no es una escena válida.")
		return

	if status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		_update_progress_ui(visual_ratio)
		return

	_abort_to_title("Falló la carga de la escena.")


func _update_progress_ui(ratio: float) -> void:
	var pct := clampf(ratio * 100.0, 0.0, 100.0)
	progress_bar.value = pct
	percent_label.text = "%d%%" % int(round(pct))


func _abort_to_title(reason: String) -> void:
	_finished = true
	push_error("LoadingScreen: %s" % reason)
	SceneLoader.cancel_transition()
	SceneLoader.go_to_title(false)
