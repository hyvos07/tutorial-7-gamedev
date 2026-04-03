extends Interactable

@export var item_id := "blaster"
@export var spin_speed := 1.8
@export var float_height := 0.12
@export var float_speed := 2.0

@onready var visual: Node3D = $Visual

var base_visual_y := 0.0

func _ready() -> void:
	base_visual_y = visual.position.y

func _process(delta: float) -> void:
	visual.rotate_y(delta * spin_speed)
	visual.position.y = base_visual_y + sin(Time.get_ticks_msec() / 1000.0 * float_speed) * float_height

func interact() -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player == null:
		return

	if player.has_method("add_item_to_inventory"):
		player.add_item_to_inventory(item_id)

	if item_id == "blaster" and player.has_method("equip_weapon"):
		player.equip_weapon(item_id)

	if player.has_method("play_sfx_key"):
		player.play_sfx_key("pickup")

	if player.has_method("push_hint"):
		player.push_hint("Picked up blaster.")

	queue_free()
