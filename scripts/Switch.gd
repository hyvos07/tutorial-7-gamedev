extends Interactable

@export var light : NodePath
@export var on_by_default = true
@export var energy_when_on = 10
@export var energy_when_off = 3
@export var animated_node_path : NodePath = NodePath("..")
@export var press_depth = 0.2
@export var press_duration = 0.12
@export var release_duration = 0.14
@export var press_axis = Vector3(0, 0, 1)

@onready var light_node : Light3D = get_node(light)
@onready var animated_node : Node3D = get_node_or_null(animated_node_path)

var on = on_by_default
var animated_rest_position = Vector3.ZERO
var press_tween : Tween

func _ready():
	light_node.light_energy = energy_when_on if on else energy_when_off
	if animated_node:
		animated_rest_position = animated_node.position

func interact():
	on = !on
	light_node.light_energy = energy_when_on if on else energy_when_off
	_play_switch_animation()

func _play_switch_animation():
	if !animated_node:
		return

	if press_tween and press_tween.is_valid():
		press_tween.kill()

	var direction = press_axis
	if direction.length() == 0:
		direction = Vector3(0, -1, 0)

	var pressed_position = animated_rest_position + direction.normalized() * press_depth
	press_tween = create_tween()
	press_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	press_tween.tween_property(animated_node, "position", pressed_position, press_duration)
	press_tween.set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	press_tween.tween_property(animated_node, "position", animated_rest_position, release_duration)
