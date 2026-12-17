extends CharacterBody3D
# Skeleton: walks toward the hero and takes damage.

const Health = preload("res://components/health/health.gd")
const Humanoid = preload("res://components/visuals/humanoid.gd")
const SPEED := 1.8

var target: Node3D
var health: Health
var visual: Humanoid

func _ready() -> void:
	add_to_group("enemies")
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING

	visual = Humanoid.new()
	visual.skin = Color("e8e2cc")
	visual.clothes = Color("bdb69c")
	visual.thickness = 0.6
	add_child(visual)

	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.4
	shape.height = 1.7
	collision.shape = shape
	collision.position.y = 0.85
	add_child(collision)

	var label := Label3D.new()
	label.position.y = 2.1
	label.font_size = 64
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(label)

	health = Health.new()
	add_child(health)
	label.text = str(health.current)
	health.changed.connect(func(value: int): label.text = str(value))
	health.died.connect(queue_free)

func _physics_process(delta: float) -> void:
	var path := target.global_position - global_position
	path.y = 0
	var chasing := path.length() < 7.0 and path.length() > 1.2
	velocity = path.normalized() * SPEED if chasing else Vector3.ZERO
	if path.length() < 7.0:
		rotation.y = atan2(-path.x, -path.z)
	move_and_slide()
	visual.animate(chasing, delta)
