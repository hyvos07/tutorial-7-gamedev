extends StaticBody3D

signal destroyed(target: Node)

@export var spin_speed := 0.8
@export var bob_height := 0.15
@export var bob_speed := 1.7

var base_y := 0.0
var is_destroyed := false

func _ready() -> void:
	base_y = position.y

func _process(delta: float) -> void:
	if is_destroyed:
		return

	rotate_y(delta * spin_speed)
	position.y = base_y + sin(Time.get_ticks_msec() / 1000.0 * bob_speed) * bob_height

func on_shot() -> void:
	if is_destroyed:
		return

	is_destroyed = true
	var player := get_tree().get_first_node_in_group("player")
	if player != null and player.has_method("play_sfx_key"):
		player.play_sfx_key("target_destroy")

	var collision_shape: CollisionShape3D = $CollisionShape3D
	collision_shape.disabled = true

	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "scale", Vector3(0.05, 0.05, 0.05), 0.18)
	tween.tween_property(self, "rotation_degrees", rotation_degrees + Vector3(0, 180, 0), 0.18)
	tween.finished.connect(_on_destroy_animation_finished)

func _on_destroy_animation_finished() -> void:
	destroyed.emit(self)
	queue_free()
