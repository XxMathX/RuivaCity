extends Node3D
## Modelo procedural da protagonista Ruiva City. Peças separadas para evolução do rig e do guarda-roupa.

var mats := {}
var motion := "idle"
var motion_clock := 0.0

func _ready() -> void:
	build()

func set_motion(value: String) -> void:
	motion = value

func _process(delta: float) -> void:
	motion_clock += delta
	var amplitude := 0.0
	var frequency := 6.0
	if motion == "walk":
		amplitude = 0.34
	elif motion == "run":
		amplitude = 0.58
		frequency = 10.0
	elif motion == "jump":
		amplitude = 0.12
		frequency = 3.0
	var swing := sin(motion_clock * frequency) * amplitude
	for node_name in ["Braco_E", "Braco_D"]:
		var arm := get_node_or_null(NodePath(node_name)) as Node3D
		if arm:
			var sign := 1.0 if node_name == "Braco_E" else -1.0
			arm.rotation.x = lerp(arm.rotation.x, swing * sign, delta * 9.0)
	var head := get_node_or_null("Rosto")
	if head:
		head.rotation.z = sin(motion_clock * 1.3) * 0.018
	var hair := get_node_or_null("Cabelo_Base")
	if hair:
		hair.rotation.z = sin(motion_clock * frequency * 0.7) * (0.035 if amplitude > 0.0 else 0.012)

func build() -> void:
	if get_child_count() > 0: return
	_make_materials()
	_ellipsoid("Tenis_Esq", Vector3(-0.19, 0.12, -0.04), Vector3(0.18, 0.12, 0.27), "shoe")
	_ellipsoid("Tenis_Dir", Vector3(0.19, 0.12, -0.04), Vector3(0.18, 0.12, 0.27), "shoe")
	_limb("Perna_Esq", Vector3(-0.19, 0.23, 0), Vector3(-0.19, 0.91, 0), 0.105, "skin")
	_limb("Perna_Dir", Vector3(0.19, 0.23, 0), Vector3(0.19, 0.91, 0), 0.105, "skin")
	_ellipsoid("Shorts_Cintura", Vector3(0, 1.12, 0), Vector3(0.43, 0.29, 0.27), "black")
	_ellipsoid("Shorts_Esq", Vector3(-0.22, 0.98, 0), Vector3(0.22, 0.24, 0.27), "black")
	_ellipsoid("Shorts_Dir", Vector3(0.22, 0.98, 0), Vector3(0.22, 0.24, 0.27), "black")
	_ellipsoid("Cintura", Vector3(0, 1.48, 0), Vector3(0.285, 0.34, 0.20), "skin")
	_ellipsoid("Blusa_Base", Vector3(0, 1.68, 0), Vector3(0.38, 0.39, 0.235), "red")
	_ellipsoid("Blusa_Busto", Vector3(0, 1.80, -0.015), Vector3(0.39, 0.23, 0.24), "red")
	for i in range(6):
		_ellipsoid("Listra_%02d" % i, Vector3(0, 1.52 + i * 0.075, -0.002), Vector3(0.365, 0.014, 0.238), "black" if i % 2 == 0 else "red")
	_ellipsoid("Faixa_Branca", Vector3(0, 1.31, 0), Vector3(0.405, 0.045, 0.265), "white")
	for side in [-1, 1]:
		var suffix := "_E" if side < 0 else "_D"
		_ellipsoid("Ombro" + suffix, Vector3(side * 0.36, 1.82, 0), Vector3(0.19, 0.20, 0.20), "red")
		_limb("Braco" + suffix, Vector3(side * 0.39, 1.78, 0), Vector3(side * 0.51, 1.48, 0), 0.115, "red")
		_limb("Antebraco" + suffix, Vector3(side * 0.51, 1.48, 0), Vector3(side * 0.59, 1.22, -0.015), 0.085, "red")
		_ellipsoid("Mao" + suffix, Vector3(side * 0.60, 1.15, -0.02), Vector3(0.095, 0.12, 0.09), "skin")
	_limb("Pescoco", Vector3(0, 1.88, 0), Vector3(0, 2.08, 0), 0.115, "skin")
	_ellipsoid("Rosto", Vector3(0, 2.34, 0), Vector3(0.43, 0.48, 0.37), "skin")
	for side in [-1, 1]:
		_ellipsoid("Orelha_%d" % side, Vector3(side * 0.415, 2.31, -0.005), Vector3(0.105, 0.15, 0.085), "skin")
		var x := side * 0.17
		_ellipsoid("Olho_Branco_%d" % side, Vector3(x, 2.39, -0.326), Vector3(0.115, 0.14, 0.055), "eye_white")
		_ellipsoid("Iris_%d" % side, Vector3(x, 2.385, -0.375), Vector3(0.078, 0.095, 0.027), "iris")
		_ellipsoid("Pupila_%d" % side, Vector3(x, 2.385, -0.398), Vector3(0.043, 0.06, 0.018), "pupil")
		_ellipsoid("Brilho_%d" % side, Vector3(x - 0.025, 2.43, -0.418), Vector3(0.022, 0.026, 0.009), "white")
		_ellipsoid("Sobrancelha_%d" % side, Vector3(x, 2.555, -0.34), Vector3(0.09, 0.018, 0.018), "hair_dark")
		_ellipsoid("Blush_%d" % side, Vector3(side * 0.255, 2.22, -0.315), Vector3(0.105, 0.055, 0.018), "pink")
		for j in range(4):
			_ellipsoid("Sarda_%d_%d" % [side, j], Vector3(side * (0.22 + 0.025 * (j % 2)), 2.255 - 0.028 * floor(j / 2), -0.352), Vector3(0.009, 0.009, 0.006), "freckle")
	_ellipsoid("Nariz", Vector3(0, 2.27, -0.374), Vector3(0.035, 0.035, 0.025), "skin_shadow")
	_ellipsoid("Boca", Vector3(0, 2.17, -0.352), Vector3(0.075, 0.018, 0.012), "lip")
	_ellipsoid("Cabelo_Costas", Vector3(0, 2.48, 0.20), Vector3(0.43, 0.43, 0.28), "hair_dark")
	_ellipsoid("Cabelo_Base", Vector3(0, 2.66, 0.035), Vector3(0.48, 0.31, 0.405), "hair")
	var curl_id := 0
	var layers := [[0.34, 0.27, 2.83, 18], [0.43, 0.34, 2.72, 24], [0.45, 0.34, 2.56, 24]]
	for layer in range(layers.size()):
		var data: Array = layers[layer]
		for k in range(int(data[3])):
			var t := TAU * float(k) / float(data[3]) + layer * 0.18
			var p := Vector3(float(data[0]) * cos(t), float(data[2]) + 0.045 * sin(t * 3.0 + layer), 0.02 + float(data[1]) * sin(t))
			_add_curl("Cacho_%03d" % curl_id, p, curl_id % 5 == 0)
			curl_id += 1
	for side in [-1, 1]:
		for k in range(8):
			_add_curl("Mecha_%d_%d" % [side, k], Vector3(side * (0.40 + 0.025 * sin(k)), 2.55 - k * 0.055, -0.02 + 0.015 * k), k % 3 == 0)
	for k in range(8):
		_add_curl("Franja_%02d" % k, Vector3(-0.32 + k * 0.09, 2.68 + 0.035 * sin(k * 1.7), -0.29), k % 3 == 0)
	_ellipsoid("Coque", Vector3(0, 2.91, 0.19), Vector3(0.31, 0.22, 0.30), "hair")
	for k in range(10):
		var t := TAU * float(k) / 10.0
		_add_curl("Coque_Cacho_%02d" % k, Vector3(0.22 * cos(t), 2.92 + 0.10 * sin(t * 2.0), 0.19 + 0.20 * sin(t)), k % 3 == 0)

func _make_materials() -> void:
	var colors := {
		"skin": Color("efb3aa"), "skin_shadow": Color("c77b78"), "hair": Color("87301f"),
		"hair_dark": Color("4d1715"), "hair_hi": Color("b65336"), "red": Color("a20d32"),
		"black": Color("17131d"), "white": Color("eee2df"), "eye_white": Color("fff0e9"),
		"iris": Color("34201e"), "pupil": Color("100b12"), "pink": Color("e77b83"),
		"freckle": Color("9a4538"), "lip": Color("a34e5a"), "shoe": Color("211c2a")
	}
	for key in colors:
		var material := StandardMaterial3D.new()
		material.albedo_color = colors[key]
		material.roughness = 0.72
		material.metallic = 0.0
		mats[key] = material

func _ellipsoid(part_name: String, pos: Vector3, dimensions: Vector3, material_key: String) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = part_name
	var mesh := SphereMesh.new()
	mesh.radial_segments = 24
	mesh.rings = 16
	mesh.radius = 1.0
	mesh.height = 2.0
	node.mesh = mesh
	node.scale = dimensions
	node.position = pos
	node.material_override = mats[material_key]
	add_child(node)
	return node

func _limb(part_name: String, start: Vector3, finish: Vector3, radius: float, material_key: String) -> void:
	var middle := (start + finish) * 0.5
	var direction := finish - start
	var node := _ellipsoid(part_name, middle, Vector3(radius, direction.length() * 0.58, radius), material_key)
	node.quaternion = Quaternion(Vector3.UP, direction.normalized())

func _add_curl(part_name: String, pos: Vector3, highlight: bool) -> void:
	_ellipsoid(part_name, pos, Vector3(0.105, 0.095, 0.105), "hair_hi" if highlight else "hair")
