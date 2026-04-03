extends RayCast3D

var current_collider

func _ready():
	pass

func _process(_delta):
	var collider = get_collider()
	var interact_targeted := is_colliding() and collider is Interactable

	var player := get_tree().get_first_node_in_group("player")
	if player != null and player.has_method("set_interact_crosshair"):
		player.set_interact_crosshair(interact_targeted)

	if interact_targeted:
		if Input.is_action_just_pressed("interact"):
			collider.interact()
