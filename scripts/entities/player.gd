extends Node2D
## Controllable player entity supporting tap-to-move and touch-drag targets.

@export var move_speed: float = 520.0
@export var radius: float = 28.0
@export var body_color: Color = Color(0.22, 0.74, 0.97, 1.0)
@export var accent_color: Color = Color(0.97, 0.98, 0.99, 1.0)

var target_position: Vector2 = Vector2.ZERO
var has_target: bool = false
var _facing_angle: float = -PI / 2.0


func _ready() -> void:
	target_position = position


func _process(delta: float) -> void:
	if has_target:
		var to_target: Vector2 = target_position - position
		var distance: float = to_target.length()
		if distance <= 4.0:
			position = target_position
			has_target = false
		else:
			var direction: Vector2 = to_target / distance
			_facing_angle = direction.angle()
			var step: float = minf(move_speed * delta, distance)
			position += direction * step

	var viewport_size: Vector2 = get_viewport_rect().size
	position.x = clampf(position.x, radius, maxf(radius, viewport_size.x - radius))
	position.y = clampf(position.y, radius, maxf(radius, viewport_size.y - radius))
	queue_redraw()


func set_target(world_pos: Vector2) -> void:
	target_position = world_pos
	has_target = true


func reset_to(world_pos: Vector2) -> void:
	position = world_pos
	target_position = world_pos
	has_target = false
	_facing_angle = -PI / 2.0
	queue_redraw()


func _draw() -> void:
	if has_target:
		draw_line(Vector2.ZERO, target_position - position, Color(0.22, 0.74, 0.97, 0.35), 3.0)
		draw_circle(target_position - position, 8.0, Color(0.22, 0.74, 0.97, 0.45))

	draw_circle(Vector2.ZERO, radius, body_color)
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 32, accent_color, 3.0, true)

	var nose: Vector2 = Vector2.RIGHT.rotated(_facing_angle) * (radius * 0.65)
	draw_circle(nose, 6.0, accent_color)
