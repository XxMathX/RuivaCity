extends CanvasLayer

var root: Control
var player: Node
var joystick_finger := -1
var joystick_origin := Vector2.ZERO
var joystick_vector := Vector2.ZERO
var camera_finger := -1
var button_fingers: Dictionary = {}
var sprint_rect := Rect2()
var jump_rect := Rect2()
var joystick_radius := 76.0
var knob_radius := 31.0

func _ready() -> void:
	if not OS.has_feature("mobile"):
		return
	player = get_parent()
	root = Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	var size := get_viewport().get_visible_rect().size
	joystick_origin = Vector2(112, size.y - 145)
	sprint_rect = Rect2(size.x - 190, size.y - 112, 88, 64)
	jump_rect = Rect2(size.x - 105, size.y - 205, 88, 76)
	root.draw.connect(_draw_controls)
	root.queue_redraw()

func _input(event: InputEvent) -> void:
	if not root:
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			if event.position.x < get_viewport().get_visible_rect().size.x * 0.43 and joystick_finger == -1:
				joystick_finger = event.index
				joystick_origin = event.position
				joystick_vector = Vector2.ZERO
				root.queue_redraw()
			elif event.position.x >= get_viewport().get_visible_rect().size.x * 0.43 and camera_finger == -1 and not sprint_rect.has_point(event.position) and not jump_rect.has_point(event.position):
				camera_finger = event.index
			if sprint_rect.has_point(event.position):
				button_fingers[event.index] = "sprint"
				Input.action_press("sprint")
			elif jump_rect.has_point(event.position):
				button_fingers[event.index] = "jump"
				Input.action_press("jump")
		else:
			if event.index == joystick_finger:
				joystick_finger = -1
				joystick_vector = Vector2.ZERO
				_update_movement_actions()
				root.queue_redraw()
			if event.index == camera_finger:
				camera_finger = -1
			if button_fingers.has(event.index):
				var action: String = button_fingers[event.index]
				button_fingers.erase(event.index)
				if not button_fingers.values().has(action):
					Input.action_release(action)
	elif event is InputEventScreenDrag:
		if event.index == joystick_finger:
			var offset: Vector2 = event.position - joystick_origin
			joystick_vector = offset.limit_length(joystick_radius) / joystick_radius
			_update_movement_actions()
			root.queue_redraw()
		elif event.index == camera_finger and player and player.has_method("add_camera_drag"):
			player.call("add_camera_drag", event.relative)

func _update_movement_actions() -> void:
	_set_action("move_left", joystick_vector.x < -0.18)
	_set_action("move_right", joystick_vector.x > 0.18)
	_set_action("move_forward", joystick_vector.y < -0.18)
	_set_action("move_back", joystick_vector.y > 0.18)

func _set_action(action: String, pressed: bool) -> void:
	if pressed and not Input.is_action_pressed(action):
		Input.action_press(action)
	elif not pressed and Input.is_action_pressed(action):
		Input.action_release(action)

func _draw_controls() -> void:
	root.draw_circle(joystick_origin, joystick_radius, Color(0.04, 0.04, 0.07, 0.34))
	root.draw_arc(joystick_origin, joystick_radius, 0.0, TAU, 48, Color(1, 1, 1, 0.48), 3.0)
	root.draw_circle(joystick_origin + joystick_vector * joystick_radius, knob_radius, Color(0.78, 0.78, 0.84, 0.62))
	root.draw_rect(sprint_rect, Color(0.04, 0.04, 0.07, 0.48), true)
	root.draw_rect(jump_rect, Color(0.04, 0.04, 0.07, 0.48), true)
	var font := ThemeDB.fallback_font
	root.draw_string(font, sprint_rect.position + Vector2(15, 39), "CORRER", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color.WHITE)
	root.draw_string(font, jump_rect.position + Vector2(20, 45), "PULAR", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color.WHITE)

func _exit_tree() -> void:
	for action in ["move_left", "move_right", "move_forward", "move_back", "sprint", "jump"]:
		Input.action_release(action)
