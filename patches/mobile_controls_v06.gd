extends CanvasLayer
## Joystick analógico à esquerda; arraste o lado direito da tela para girar a câmera.

var held_actions: Array[String] = []
var joystick_base: Control
var joystick_knob: Control
var joystick_touch := -1
var joystick_radius := 76.0

func _ready() -> void:
	if not OS.has_feature("mobile"):
		return
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(root)
	var size := get_viewport().get_visible_rect().size
	_create_joystick(root, Vector2(116, size.y - 142))
	_add_action_button(root, "CORRER", "sprint", Vector2(size.x - 154, size.y - 112), Vector2(112, 62))
	_add_action_button(root, "PULAR", "jump", Vector2(size.x - 104, size.y - 202), Vector2(88, 72))

func _create_joystick(parent: Control, center: Vector2) -> void:
	joystick_base = Control.new()
	joystick_base.position = center - Vector2(joystick_radius, joystick_radius)
	joystick_base.size = Vector2(joystick_radius * 2.0, joystick_radius * 2.0)
	joystick_base.mouse_filter = Control.MOUSE_FILTER_STOP
	joystick_base.draw.connect(func(): joystick_base.draw_circle(Vector2(joystick_radius, joystick_radius), joystick_radius, Color(0.05, 0.06, 0.09, 0.38)); joystick_base.draw_arc(Vector2(joystick_radius, joystick_radius), joystick_radius - 2.0, 0, TAU, 48, Color(1, 1, 1, 0.28), 3.0))
	joystick_base.gui_input.connect(_on_joystick_input)
	parent.add_child(joystick_base)
	joystick_knob = Control.new()
	joystick_knob.size = Vector2(66, 66)
	joystick_knob.position = Vector2(joystick_radius - 33, joystick_radius - 33)
	joystick_knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	joystick_knob.draw.connect(func(): joystick_knob.draw_circle(Vector2(33, 33), 31, Color(0.82, 0.82, 0.88, 0.78)); joystick_knob.draw_arc(Vector2(33, 33), 30, 0, TAU, 36, Color(1, 1, 1, 0.72), 2.0))
	joystick_base.add_child(joystick_knob)

func _on_joystick_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and joystick_touch == -1:
			joystick_touch = event.index
			_update_joystick(event.position)
		elif not event.pressed and event.index == joystick_touch:
			joystick_touch = -1
			_reset_joystick()
	elif event is InputEventScreenDrag and event.index == joystick_touch:
		_update_joystick(event.position)

func _update_joystick(screen_position: Vector2) -> void:
	# gui_input entrega event.position em coordenadas locais do joystick.
	# Não transformar novamente como se fosse uma coordenada global da tela.
	var offset := screen_position - Vector2(joystick_radius, joystick_radius)
	if offset.length() > joystick_radius:
		offset = offset.normalized() * joystick_radius
	joystick_knob.position = Vector2(joystick_radius - 33, joystick_radius - 33) + offset * 0.72
	var x := offset.x / joystick_radius
	var y := offset.y / joystick_radius
	_set_axis("move_left", "move_right", -x, x)
	_set_axis("move_forward", "move_back", -y, y)

func _set_axis(negative_action: String, positive_action: String, negative: float, positive: float) -> void:
	Input.action_release(negative_action)
	Input.action_release(positive_action)
	if negative > 0.08:
		Input.action_press(negative_action, minf(negative, 1.0))
	if positive > 0.08:
		Input.action_press(positive_action, minf(positive, 1.0))

func _reset_joystick() -> void:
	for action in ["move_left", "move_right", "move_forward", "move_back"]:
		Input.action_release(action)
	if is_instance_valid(joystick_knob):
		joystick_knob.position = Vector2(joystick_radius - 33, joystick_radius - 33)

func _add_action_button(parent: Control, caption: String, action: String, pos: Vector2, button_size: Vector2) -> void:
	var button := Button.new()
	button.text = caption
	button.position = pos
	button.size = button_size
	button.modulate = Color(1, 1, 1, 0.82)
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 16)
	button.button_down.connect(_press.bind(action))
	button.button_up.connect(_release.bind(action))
	parent.add_child(button)

func _press(action: String) -> void:
	if not held_actions.has(action):
		held_actions.append(action)
	Input.action_press(action)

func _release(action: String) -> void:
	Input.action_release(action)
	held_actions.erase(action)

func _exit_tree() -> void:
	_reset_joystick()
	for action in held_actions:
		Input.action_release(action)
