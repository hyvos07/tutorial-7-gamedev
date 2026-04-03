extends Node3D

@export var target_scene: PackedScene = preload("res://scenes/TargetBox.tscn")
@export var win_scene_path := "res://scenes/Win Screen.tscn"
@export var target_spawn_parent: NodePath = NodePath("TargetSpawns")
@export var level2_gate_path: NodePath = NodePath("Level2Gate")

var fps_mode_active := false
var remaining_targets := 0

func _ready() -> void:
	_set_level2_gate(false)

func start_fps_mode() -> void:
	if fps_mode_active:
		return

	var player := get_node_or_null("Player")
	if player == null:
		return

	if player.has_method("has_item") and not player.has_item("blaster"):
		if player.has_method("push_hint"):
			player.push_hint("Pick up the blaster first (press E).")
		return

	fps_mode_active = true
	_set_level2_gate(true)
	_spawn_targets()

	if player.has_method("start_fps_mode"):
		player.start_fps_mode(remaining_targets)

func _spawn_targets() -> void:
	var spawn_parent := get_node_or_null(target_spawn_parent)
	if spawn_parent == null:
		remaining_targets = 0
		return

	remaining_targets = 0
	for marker in spawn_parent.get_children():
		if marker is not Node3D:
			continue

		var target := target_scene.instantiate()
		add_child(target)
		target.global_transform = marker.global_transform

		if target.has_signal("destroyed"):
			target.destroyed.connect(_on_target_destroyed)

		remaining_targets += 1

func _on_target_destroyed(_target: Node) -> void:
	remaining_targets = max(remaining_targets - 1, 0)

	var player := get_node_or_null("Player")
	if player != null and player.has_method("on_target_box_destroyed"):
		player.on_target_box_destroyed(remaining_targets)

	if remaining_targets == 0:
		get_tree().change_scene_to_file(win_scene_path)

func _set_level2_gate(closed: bool) -> void:
	var gate := get_node_or_null(level2_gate_path)
	if gate == null:
		return

	gate.visible = closed
	var collision_shape: CollisionShape3D = gate.get_node_or_null("StaticBody3D/CollisionShape3D")
	if collision_shape != null:
		collision_shape.disabled = not closed
