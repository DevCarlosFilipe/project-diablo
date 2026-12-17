extends Node3D
# Placeholder character built from boxes, with a simple walk cycle.

var skin := Color("d9a67e")
var clothes := Color("2f5fa8")
var thickness := 1.0
var _legs: Array[Node3D] = []
var _time := 0.0

func _ready() -> void:
	_add_box(self, Vector3(0.5, 0.6, 0.28) * Vector3(thickness, 1, thickness), Vector3(0, 1.05, 0), clothes)
	_add_box(self, Vector3(0.34, 0.34, 0.32), Vector3(0, 1.54, 0), skin)
	for side in [-1.0, 1.0]:
		_add_box(self, Vector3(0.14, 0.6, 0.14) * Vector3(thickness, 1, thickness), Vector3(side * 0.34, 1.02, 0), skin)
		_add_box(self, Vector3(0.07, 0.07, 0.02), Vector3(side * 0.08, 1.58, -0.17), Color("111111"))
		var hip := Node3D.new()
		hip.position = Vector3(side * 0.14, 0.75, 0)
		add_child(hip)
		_add_box(hip, Vector3(0.18, 0.75, 0.18) * Vector3(thickness, 1, thickness), Vector3(0, -0.375, 0), clothes.darkened(0.3))
		_legs.append(hip)

func animate(walking: bool, delta: float) -> void:
	_time = _time + delta * 10.0 if walking else 0.0
	_legs[0].rotation.x = sin(_time) * 0.6
	_legs[1].rotation.x = -sin(_time) * 0.6

func _add_box(parent: Node3D, size_3d: Vector3, pos: Vector3, color: Color) -> void:
	var mesh_instance := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size_3d
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	box.material = material
	mesh_instance.mesh = box
	mesh_instance.position = pos
	parent.add_child(mesh_instance)
