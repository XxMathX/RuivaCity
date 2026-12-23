extends CharacterBody3D

@export var walk_speed := 4.2
@export var sprint_speed := 7.0
@export var jump_velocity := 4.8
@export var mouse_sensitivity := 0.0025
@export var camera_distance := 4.2
@export var ground_acceleration := 18.0
@export var ground_deceleration := 22.0

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var camera_yaw := 0.0
var camera_pitch := -0.16
var active_look_finger := -1
var look_touch_sensitivity := 0.0022
var current_motion := "idle"

@onready var pivot: Node3D = $CameraPivot
@onready var spring_arm: SpringArm3D = $CameraPivot/SpringArm3D

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	spring_arm.spring_length = camera_distance
	_build_visual()
	_create_character_animations()

func _build_visual() -> void:
	var character := Node3D.new()
	character.name = "Ruiva_Modelo3D"
	var model_script: Script = load("res://scripts/ruiva_model.gd") as Script
	if model_script == null:
		push_error("Ruiva City: não foi possível carregar res://scripts/ruiva_model.gd")
	else:
		character.set_script(model_script)
	character.scale = Vector3.ONE
	character.position = Vector3.ZERO
	character.visible = true
	add_child(character)
	character.owner = self
	# O _ready do modelo constrói a malha ao entrar na árvore. Se não gerar peças, usa fallback.
	if character.get_child_count() == 0:
		_add_emergency_character_mesh(character)
	var mobile_controls := CanvasLayer.new()
	mobile_controls.name = "MobileControls"
	var controls_script: Script = load("res://scripts/mobile_controls.gd") as Script
	if controls_script:
		mobile_controls.set_script(controls_script)
		add_child(mobile_controls)
	else:
		push_error("Ruiva City: script de controles móveis não encontrado.")

func _add_emergency_character_mesh(root: Node3D) -> void:
	var body := MeshInstance3D.new()
	var body_mesh := CapsuleMesh.new()
	body_mesh.radius = 0.34
	body_mesh.height = 1.35
	body.mesh = body_mesh
	body.position.y = 1.0
	var body_material := StandardMaterial3D.new()
	body_material.albedo_color = Color("#a20d32")
	body.material_override = body_material
	root.add_child(body)
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.38
	head_mesh.height = 0.76
	head.mesh = head_mesh
	head.position = Vector3(0, 2.0, 0)
	var skin_material := StandardMaterial3D.new()
	skin_material.albedo_color = Color("#efb3aa")
	head.material_override = skin_material
	root.add_child(head)
	var hair := MeshInstance3D.new()
	var hair_mesh := SphereMesh.new()
	hair_mesh.radius = 0.43
	hair_mesh.height = 0.55
	hair.mesh = hair_mesh
	hair.position = Vector3(0, 2.34, 0.02)
	var hair_material := StandardMaterial3D.new()
	hair_material.albedo_color = Color("#87301f")
	hair.material_override = hair_material
	root.add_child(hair)

func _create_character_animations() -> void:
	var anim_player := AnimationPlayer.new()
	anim_player.name = "CharacterAnimationPlayer"
	anim_player.root_node = NodePath("..")
	add_child(anim_player)
	var library := AnimationLibrary.new()
	library.add_animation("idle", _make_bob_animation(2.4, 0.018, 0.0, true))
	library.add_animation("walk", _make_bob_animation(0.62, 0.045, 0.025, true))
	library.add_animation("run", _make_bob_animation(0.40, 0.075, 0.055, true))
	library.add_animation("jump", _make_bob_animation(0.7, 0.035, 0.0, false))
	anim_player.add_animation_library("", library)
	anim_player.play("idle")

func _make_bob_animation(duration: float, height: float, lean: float, looping: bool) -> Animation:
	var animation := Animation.new()
	animation.length = duration
	animation.loop_mode = Animation.LOOP_LINEAR if looping else Animation.LOOP_NONE
	var position_track := animation.add_track(Animation.TYPE_VALUE)
	animation.track_set_path(position_track, NodePath("Ruiva_Modelo3D:position"))
	animation.track_set_interpolation_type(position_track, Animation.INTERPOLATION_CUBIC)
	animation.track_insert_key(position_track, 0.0, Vector3.ZERO)
	animation.track_insert_key(position_track, duration * 0.25, Vector3(0, height, 0))
	animation.track_insert_key(position_track, duration * 0.5, Vector3.ZERO)
	animation.track_insert_key(position_track, duration * 0.75, Vector3(0, height, 0))
	animation.track_insert_key(position_track, duration, Vector3.ZERO)
	var rotation_track := animation.add_track(Animation.TYPE_VALUE)
	animation.track_set_path(rotation_track, NodePath("Ruiva_Modelo3D:rotation"))
	animation.track_set_interpolation_type(rotation_track, Animation.INTERPOLATION_CUBIC)
	animation.track_insert_key(rotation_track, 0.0, Vector3.ZERO)
	animation.track_insert_key(rotation_track, duration * 0.5, Vector3(lean, 0, 0))
	animation.track_insert_key(rotation_track, duration, Vector3.ZERO)
	return animation

func _play_motion(name: String) -> void:
	if name == current_motion:
		return
	current_motion = name
	var animation_player := get_node_or_null("CharacterAnimationPlayer") as AnimationPlayer
	if animation_player and animation_player.has_animation(name):
		animation_player.play(name, 0.18)
	var character := get_node_or_null("Ruiva_Modelo3D")
	if character and character.has_method("set_motion"):
		character.call("set_motion", name)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and event.position.x >= get_viewport().get_visible_rect().size.x * 0.48:
			active_look_finger = event.index
		elif not event.pressed and event.index == active_look_finger:
			active_look_finger = -1
	elif event is InputEventScreenDrag and event.index == active_look_finger:
		camera_yaw -= event.relative.x * look_touch_sensitivity
		camera_pitch = clamp(camera_pitch - event.relative.y * look_touch_sensitivity, -0.85, 0.25)
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		camera_yaw -= event.relative.x * mouse_sensitivity
		camera_pitch = clamp(camera_pitch - event.relative.y * mouse_sensitivity, -0.85, 0.25)
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
	elif Input.is_action_just_pressed("jump"):
		velocity.y = jump_velocity
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	# A câmera usa direção GLOBAL. O pivô é mantido no yaw global para
	# que a rotação do corpo ao caminhar não gire a câmera junto (dupla rotação).
	pivot.global_rotation = Vector3(camera_pitch, camera_yaw, 0.0)
	var camera_forward := -pivot.global_basis.z
	var camera_right := pivot.global_basis.x
	camera_forward.y = 0.0
	camera_right.y = 0.0
	camera_forward = camera_forward.normalized()
	camera_right = camera_right.normalized()
	# input_dir.y é negativo quando o joystick aponta para frente.
	var direction := (camera_right * input_dir.x + camera_forward * -input_dir.y).normalized()
	var moving := direction.length() > 0.01
	var sprinting := Input.is_action_pressed("sprint")
	var speed := sprint_speed if sprinting else walk_speed
	var target_x := direction.x * speed if moving else 0.0
	var target_z := direction.z * speed if moving else 0.0
	var rate := ground_acceleration if moving else ground_deceleration
	velocity.x = move_toward(velocity.x, target_x, rate * delta)
	velocity.z = move_toward(velocity.z, target_z, rate * delta)
	if moving:
		var target_yaw := atan2(-direction.x, -direction.z)
		rotation.y = lerp_angle(rotation.y, target_yaw, minf(delta * 12.0, 1.0))
	move_and_slide()
	if not is_on_floor():
		_play_motion("jump")
	elif moving and sprinting:
		_play_motion("run")
	elif moving:
		_play_motion("walk")
	else:
		_play_motion("idle")
