extends CharacterBody3D
# Hero movement and controls.

const Sword = preload("res://components/attack/sword.gd")
const Humanoid = preload("res://components/visuals/humanoid.gd")
const SPEED := 5.0

var visual: Humanoid
var destination := Vector3.ZERO
var sword: Sword

func _ready() -> void:
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING

	visual = Humanoid.new()
	add_child(visual)

	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.4
	shape.height = 1.6
	collision.shape = shape
	collision.position.y = 0.8
	add_child(collision)

	sword = Sword.new()
	sword.position = Vector3(0.45, 0.9, 0)
	add_child(sword)

func _physics_process(delta):
	var direction := Vector3.ZERO
	if InputSettings.mode == InputSettings.Mode.MOUSE:
		direction = _get_mouse_direction()
	else:
		direction = _get_stick_direction()
		destination = global_position

	if sword.is_attacking:
		direction = Vector3.ZERO
	if direction != Vector3.ZERO:
		_face_direction(direction)
	velocity = direction * SPEED
	move_and_slide()
	visual.animate(velocity != Vector3.ZERO, delta)

# WASD or analog stick, rotated to match the 45 degree camera.
func _get_stick_direction() -> Vector3:
	var input := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	return Vector3(input.x, 0, input.y).rotated(Vector3.UP, deg_to_rad(45))

# Click (or touch) to move.
func _get_mouse_direction() -> Vector3:
	if Input.is_action_pressed("move_click"):
		var point = _get_mouse_ground_point()
		if point != null:
			destination = point
	var path := destination - global_position
	path.y = 0
	return path.normalized() if path.length() > 0.15 else Vector3.ZERO

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("attack") and not sword.is_attacking:
		var uses_mouse := InputSettings.mode == InputSettings.Mode.MOUSE or event is InputEventMouseButton
		var point = _get_mouse_ground_point()
		if uses_mouse and point != null:
			_face_direction(point - global_position)
		destination = global_position
		sword.swing()

# Turns the hero to face a direction.
func _face_direction(direction: Vector3) -> void:
	rotation.y = atan2(-direction.x, -direction.z)
	
# Finds the point on the ground under the mouse.
func _get_mouse_ground_point():
	var camera := get_viewport().get_camera_3d()
	var mouse := get_viewport().get_mouse_position()
	var ground := Plane(Vector3.UP, 0.0)
	return ground.intersects_ray(camera.project_ray_origin(mouse), camera.project_ray_normal(mouse))
