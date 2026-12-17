extends Node3D
# Assembles the game, like App.jsx in a React project.

const Hero = preload("res://entities/hero/hero.gd")
const Camera = preload("res://world/isometric_camera.gd")
const Room = preload("res://world/room.gd")
const Skeleton = preload("res://entities/enemies/skeleton.gd")
const PauseMenu = preload("res://interface/pause_menu.gd")

func _ready() -> void:
	add_child(PauseMenu.new())
	add_child(Room.new())
	var hero := Hero.new()
	add_child(hero)
	var camera := Camera.new()
	camera.target = hero
	add_child(camera)

	for pos in [Vector3(-2, 0, -6), Vector3(6, 0, 1)]:
		var skeleton := Skeleton.new()
		skeleton.position = pos
		skeleton.target = hero
		add_child(skeleton)
