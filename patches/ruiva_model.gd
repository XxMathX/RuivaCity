extends Node3D
## Loads the organic Blender character exported into the Android build.
var motion := "idle"
var motion_clock := 0.0
var imported_character: Node3D

func _ready() -> void:
	var packed := load("res://assets/ruiva_character.glb") as PackedScene
	if packed == null:
		push_error("Ruiva City: assets/ruiva_character.glb was not imported.")
		return
	imported_character = packed.instantiate() as Node3D
	if imported_character == null:
		push_error("Ruiva City: GLB root is not Node3D.")
		return
	imported_character.name = "Ruiva_Malha_Organica"
	add_child(imported_character)

func set_motion(value: String) -> void:
	motion = value

func _process(delta: float) -> void:
	motion_clock += delta
	if imported_character == null:
		return
	var bob := 0.0
	if motion == "walk":
		bob = 0.018 * sin(motion_clock * 12.0)
	elif motion == "run":
		bob = 0.035 * sin(motion_clock * 18.0)
	elif motion == "jump":
		bob = 0.012 * sin(motion_clock * 4.0)
	imported_character.position.y = bob
