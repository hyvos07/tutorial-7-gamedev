extends Area3D

enum TriggerAction {
	CHANGE_SCENE,
	START_FPS_MODE,
}

@export var trigger_action: TriggerAction = TriggerAction.CHANGE_SCENE
@export var sceneName := "Level 1"

func _on_body_entered(body: Node3D) -> void:
	if body.get_name() != "Player":
		return

	if trigger_action == TriggerAction.CHANGE_SCENE:
		if sceneName.strip_edges().is_empty():
			return
		get_tree().change_scene_to_file("res://scenes/%s.tscn" % sceneName)
		return

	var current: Node = self
	while current != null:
		if current.has_method("start_fps_mode"):
			current.start_fps_mode()
			return
		current = current.get_parent()
