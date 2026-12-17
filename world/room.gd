extends Node3D
# Floor, light and pillars.

func _ready() -> void:
	_add_ground()
	for pos in [Vector3(-4, 1, -4), Vector3(4, 1, -4), Vector3(-4, 1, 4), Vector3(4, 1, 4)]:
		_add_block(Vector3(1, 2, 1), pos, Color("6e675c"))

	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-55, 30, 0)
	add_child(light)

	var world_env := WorldEnvironment.new()
	world_env.environment = Environment.new()
	world_env.environment.background_mode = Environment.BG_COLOR
	world_env.environment.background_color = Color("0d0c10")
	world_env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world_env.environment.ambient_light_color = Color("55506a")
	add_child(world_env)

# Creates a visible, solid block.
func _add_block(size_3d: Vector3, pos: Vector3, color: Color) -> void:
	var body := StaticBody3D.new()
	body.position = pos

	var mesh_instance := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size_3d
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	box.material = material
	mesh_instance.mesh = box
	body.add_child(mesh_instance)

	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size_3d
	collision.shape = shape
	body.add_child(collision)
	add_child(body)

# Flat ground with a dirt texture generated from noise (no image files).
func _add_ground() -> void:
	var colors := Gradient.new()
	colors.set_color(0, Color("3a281a"))
	colors.set_color(1, Color("80603f"))
	var noise := FastNoiseLite.new()
	noise.frequency = 0.04
	var texture := NoiseTexture2D.new()
	texture.noise = noise
	texture.seamless = true
	texture.color_ramp = colors
	var material := StandardMaterial3D.new()
	material.albedo_texture = texture
	material.uv1_scale = Vector3(6, 6, 6)
	var plane := PlaneMesh.new()
	plane.size = Vector2(30, 30)
	plane.material = material
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.mesh = plane
	add_child(mesh_instance)
