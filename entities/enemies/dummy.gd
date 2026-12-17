extends StaticBody3D
# Training enemy: stands still and takes damage.

const Health = preload("res://components/health/health.gd")

var health: Health

func _ready() -> void:
	add_to_group("enemies")

	var body := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.4
	capsule.height = 1.6
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("a8322d")
	capsule.material = material
	body.mesh = capsule
	body.position.y = 0.8
	add_child(body)

	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.4
	shape.height = 1.6
	collision.shape = shape
	collision.position.y = 0.8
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
