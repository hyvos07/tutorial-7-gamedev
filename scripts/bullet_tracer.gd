extends Node3D

@export var speed := 42.0
@export var wander_amplitude := 0.28
@export var wander_frequency := 5.0

var direction := Vector3.FORWARD
var start_position := Vector3.ZERO
var destination := Vector3.ZERO
var total_distance := 0.0
var traveled_distance := 0.0
var perpendicular_a := Vector3.RIGHT
var perpendicular_b := Vector3.UP
var phase := 0.0

func setup(from: Vector3, to: Vector3) -> void:
	start_position = from
	global_position = from
	destination = to
	direction = (to - from).normalized()
	total_distance = from.distance_to(to)
	traveled_distance = 0.0
	phase = randf() * TAU

	perpendicular_a = direction.cross(Vector3.UP).normalized()
	if perpendicular_a.length() <= 0.01:
		perpendicular_a = direction.cross(Vector3.RIGHT).normalized()
	perpendicular_b = direction.cross(perpendicular_a).normalized()

	if direction.length() > 0.0:
		look_at(to, Vector3.UP, true)

func _process(delta: float) -> void:
	if total_distance <= 0.001:
		queue_free()
		return

	var step: float = speed * delta
	traveled_distance += step
	if traveled_distance >= total_distance:
		global_position = destination
		queue_free()
		return

	var ratio: float = clampf(traveled_distance / total_distance, 0.0, 1.0)
	var base_position: Vector3 = start_position.lerp(destination, ratio)

	var offset_scale: float = 1.0 - ratio
	var wobble: Vector3 = (
		perpendicular_a * sin((ratio * TAU * wander_frequency) + phase)
		+ perpendicular_b * cos((ratio * TAU * wander_frequency * 0.8) + phase * 0.71)
	) * wander_amplitude * offset_scale

	global_position = base_position + wobble
