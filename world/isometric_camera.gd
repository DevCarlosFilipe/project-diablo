extends Camera3D
# High, tilted camera that follows the target without rotating (Diablo style).

const OFFSET := Vector3(9, 13, 9)
var target: Node3D

func _ready() -> void:
	fov = 35.0
	look_at_from_position(OFFSET, Vector3.ZERO)
	make_current()

func _process(_delta: float) -> void:
	global_position = target.global_position + OFFSET
