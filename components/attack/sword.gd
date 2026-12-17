extends Node3D
# Sword: draws the blade and animates the swing.

const REST_ANGLE := -35.0
const DAMAGE := 10
const REACH := 2.0
var is_attacking := false

func _ready() -> void:
	var blade := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.1, 0.05, 1.2)
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("d9dde3")
	box.material = material
	blade.mesh = box
	blade.position.z = -0.7
	add_child(blade)
	rotation_degrees.y = REST_ANGLE

func swing() -> void:
	is_attacking = true
	_hit_enemies()
	rotation_degrees.y = -100.0
	var tween := create_tween()
	tween.tween_property(self, "rotation_degrees:y", 80.0, 0.18)
	tween.tween_property(self, "rotation_degrees:y", REST_ANGLE, 0.12)
	await tween.finished
	is_attacking = false

# Damages every enemy that is close and in front of the wielder.
func _hit_enemies() -> void:
	var wielder: Node3D = get_parent()
	var forward := -wielder.global_transform.basis.z
	for enemy in get_tree().get_nodes_in_group("enemies"):
		var to_enemy: Vector3 = enemy.global_position - wielder.global_position
		if to_enemy.length() <= REACH and forward.dot(to_enemy.normalized()) > 0.3:
			enemy.health.take_damage(DAMAGE)
