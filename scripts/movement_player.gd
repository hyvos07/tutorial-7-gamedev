extends CharacterBody3D

@export_group("Movement")
@export var walk_speed: float = 10.0
@export var sprint_multiplier: float = 1.6
@export var crouch_multiplier: float = 0.45
@export var acceleration: float = 7.0
@export var gravity: float = 12.5
@export var jump_power: float = 5.0
@export var mouse_sensitivity: float = 0.3

@export_group("Combat")
@export var shoot_distance: float = 120.0
@export var shoot_cooldown: float = 0.18

@export_group("Crouch")
@export var standing_head_height: float = 0.0
@export var crouching_head_height: float = -0.7
@export var crouch_lerp_speed: float = 10.0

@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D
@onready var weapon_holder: Node3D = $Head/Camera3D/WeaponHolder
@onready var crosshair: Label = $HUD/UI/Crosshair
@onready var state_label: Label = $HUD/UI/StateLabel
@onready var inventory_label: Label = $HUD/UI/InventoryLabel
@onready var hint_label: Label = $HUD/UI/HintLabel

const BLASTER_SCENE := preload("res://scenes/BlasterSimple.tscn")
const BULLET_TRACER_SCENE := preload("res://scenes/BulletTracer.tscn")

const SFX_SHOOT := "res://assets/FPS Kenney/sounds/blaster.ogg"
const SFX_PICKUP := "res://assets/FPS Kenney/sounds/weapon_change.ogg"
const SFX_TARGET_HIT := "res://assets/FPS Kenney/sounds/enemy_hurt.ogg"
const SFX_TARGET_DESTROY := "res://assets/FPS Kenney/sounds/enemy_destroy.ogg"
const SFX_JUMPS := [
	"res://assets/FPS Kenney/sounds/jump_a.ogg",
	"res://assets/FPS Kenney/sounds/jump_b.ogg",
	"res://assets/FPS Kenney/sounds/jump_c.ogg",
]

var camera_x_rotation: float = 0.0
var shot_cooldown_remaining := 0.0
var hint_timeout := 0.0
var inventory: Dictionary = {}
var equipped_weapon_id := ""
var is_fps_mode := false
var total_targets := 0
var remaining_targets := 0
var is_interact_targeted := false

func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	add_to_group("player")
	_set_controls_label()
	_update_hud()

func _input(event):
	if Input.is_action_just_pressed("ui_cancel"):
		if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
			push_hint("Mouse released. Left click to capture again.")
		else:
			_capture_mouse()

	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if Input.get_mouse_mode() != Input.MOUSE_MODE_CAPTURED:
			_capture_mouse()
			return

		_try_shoot()

	if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		head.rotate_y(deg_to_rad(-event.relative.x * mouse_sensitivity))

		var x_delta = event.relative.y * mouse_sensitivity
		camera_x_rotation = clamp(camera_x_rotation + x_delta, -90.0, 90.0)
		camera.rotation_degrees.x = -camera_x_rotation

func _physics_process(delta):
	var movement_vector = Vector3.ZERO
	var current_speed = walk_speed
	var is_crouching = Input.is_key_pressed(KEY_CTRL)

	if Input.is_action_pressed("movement_forward"):
		movement_vector -= head.basis.z
	if Input.is_action_pressed("movement_backward"):
		movement_vector += head.basis.z
	if Input.is_action_pressed("movement_left"):
		movement_vector -= head.basis.x
	if Input.is_action_pressed("movement_right"):
		movement_vector += head.basis.x

	movement_vector = movement_vector.normalized()

	if Input.is_key_pressed(KEY_SHIFT):
		current_speed *= sprint_multiplier

	if is_crouching:
		current_speed *= crouch_multiplier

	velocity.x = lerp(velocity.x, movement_vector.x * current_speed, acceleration * delta)
	velocity.z = lerp(velocity.z, movement_vector.z * current_speed, acceleration * delta)

	if not is_on_floor():
		velocity.y -= gravity * delta

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_power
		play_sfx_key("jump")

	head.position.y = lerp(
		head.position.y,
		crouching_head_height if is_crouching else standing_head_height,
		crouch_lerp_speed * delta
	)

	if shot_cooldown_remaining > 0.0:
		shot_cooldown_remaining -= delta

	if hint_timeout > 0.0:
		hint_timeout -= delta
		if hint_timeout <= 0.0:
			hint_label.text = ""

	move_and_slide()

func has_item(item_id: String) -> bool:
	return int(inventory.get(item_id, 0)) > 0

func add_item_to_inventory(item_id: String) -> void:
	inventory[item_id] = int(inventory.get(item_id, 0)) + 1
	_update_hud()

func equip_weapon(item_id: String) -> void:
	if item_id != "blaster" or not has_item(item_id):
		return

	equipped_weapon_id = item_id
	_spawn_blaster_model()
	push_hint("Blaster equipped. Left click to shoot.")
	_update_hud()
	_refresh_crosshair()

func start_fps_mode(target_count: int) -> void:
	is_fps_mode = true
	total_targets = target_count
	remaining_targets = target_count
	push_hint("FPS mode started. Destroy all target boxes!")
	_update_hud()

func on_target_box_destroyed(new_remaining_targets: int) -> void:
	remaining_targets = new_remaining_targets
	if remaining_targets <= 0:
		push_hint("All targets destroyed!")
	_update_hud()

func push_hint(message: String) -> void:
	hint_label.text = message
	hint_timeout = 3.0

func _spawn_blaster_model() -> void:
	for child in weapon_holder.get_children():
		child.queue_free()

	var blaster = BLASTER_SCENE.instantiate()
	weapon_holder.add_child(blaster)
	blaster.position = Vector3(0.3, -0.28, -0.75)
	blaster.rotation_degrees = Vector3(-8.0, 178.0, 0.0)
	blaster.scale = Vector3(0.55, 0.55, 0.55)

	for mesh in blaster.find_children("*", "MeshInstance3D"):
		mesh.layers = 1

func _try_shoot() -> void:
	if equipped_weapon_id == "":
		push_hint("Pick up the blaster first.")
		return

	if not is_fps_mode:
		push_hint("Enter Room 1 to start FPS mode.")
		return

	if shot_cooldown_remaining > 0.0:
		return

	shot_cooldown_remaining = shoot_cooldown
	play_sfx_key("shoot")

	var from = camera.global_transform.origin
	var to = from + -camera.global_transform.basis.z * shoot_distance

	var query = PhysicsRayQueryParameters3D.create(from, to)
	query.exclude = [self]
	var result = get_world_3d().direct_space_state.intersect_ray(query)
	var tracer_start = _get_muzzle_world_position()

	if result.is_empty():
		_spawn_bullet_tracer(tracer_start, to)
		return

	var hit_position: Vector3 = result.get("position", to)
	_spawn_bullet_tracer(tracer_start, hit_position)

	var collider = result.get("collider")
	if collider != null and collider.has_method("on_shot"):
		collider.on_shot()
		play_sfx_key("target_hit")
		return

	if collider != null and collider.get_parent() != null and collider.get_parent().has_method("on_shot"):
		collider.get_parent().on_shot()
		play_sfx_key("target_hit")

func _spawn_bullet_tracer(from: Vector3, to: Vector3) -> void:
	if from.distance_to(to) <= 0.01:
		return

	var tracer = BULLET_TRACER_SCENE.instantiate()
	if tracer.has_method("setup"):
		tracer.setup(from, to)

	var scene_root = get_tree().current_scene
	if scene_root != null:
		scene_root.add_child(tracer)
	else:
		add_child(tracer)

func _get_muzzle_world_position() -> Vector3:
	var basis := camera.global_transform.basis
	# Right-handed offset from the weapon holder to approximate muzzle tip.
	return weapon_holder.global_transform.origin \
		+ basis.x * 0.10 \
		+ basis.y * -0.04 \
		+ -basis.z * 0.95

func _set_controls_label() -> void:
	state_label.text = "Controls:\nW/A/S/D - Move\nShift - Sprint\nCtrl - Crouch\nSpace - Jump\nE - Interact / Pick up\nLeft Click - Shoot (infinite) / Capture mouse\nEsc - Release mouse"

func _capture_mouse() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func set_interact_crosshair(targeted: bool) -> void:
	is_interact_targeted = targeted
	_refresh_crosshair()

func play_sfx_key(key: String) -> void:
	match key:
		"shoot":
			_play_sfx_file(SFX_SHOOT, -6.0)
		"pickup":
			_play_sfx_file(SFX_PICKUP, -7.5)
		"target_hit":
			_play_sfx_file(SFX_TARGET_HIT, -8.0)
		"target_destroy":
			_play_sfx_file(SFX_TARGET_DESTROY, -7.0)
		"jump":
			var random_index := randi_range(0, SFX_JUMPS.size() - 1)
			_play_sfx_file(SFX_JUMPS[random_index], -10.0)

func _play_sfx_file(path: String, volume_db: float = -8.0) -> void:
	var stream = load(path)
	if stream == null:
		return

	var player := AudioStreamPlayer.new()
	player.stream = stream
	player.volume_db = volume_db
	add_child(player)
	player.finished.connect(player.queue_free)
	player.play()

func _update_hud() -> void:
	crosshair.visible = true
	_refresh_crosshair()
	inventory_label.visible = false

func _refresh_crosshair() -> void:
	var has_weapon := equipped_weapon_id != ""
	crosshair.text = "+" if has_weapon else "o"

	if is_interact_targeted:
		crosshair.text = "O"
		crosshair.modulate = Color(1.0, 0.95, 0.45, 1.0)
	else:
		crosshair.modulate = Color(1.0, 1.0, 1.0, 0.95)
