extends Node

enum Mode { MOUSE, KEYBOARD, GAMEPAD }

var mode: Mode = Mode.KEYBOARD

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if OS.has_feature("mobile"):
		mode = Mode.MOUSE
	_add_action("move_up", [_key(KEY_W), _axis(JOY_AXIS_LEFT_Y, -1.0)])
	_add_action("move_down", [_key(KEY_S), _axis(JOY_AXIS_LEFT_Y, 1.0)])
	_add_action("move_left", [_key(KEY_A), _axis(JOY_AXIS_LEFT_X, -1.0)])
	_add_action("move_right", [_key(KEY_D), _axis(JOY_AXIS_LEFT_X, 1.0)])
	_add_action("move_click", [_mouse(MOUSE_BUTTON_LEFT)])
	_add_action("attack", [_key(KEY_SPACE), _mouse(MOUSE_BUTTON_RIGHT), _pad(JOY_BUTTON_X)])
	_add_action("pause", [_key(KEY_ESCAPE), _pad(JOY_BUTTON_START)])

func _add_action(action: String, events: Array) -> void:
	InputMap.add_action(action, 0.2) # 0.2 = analog stick dead zone
	for event in events:
		InputMap.action_add_event(action, event)
	
func _key(code: Key) -> InputEventKey:
	var event := InputEventKey.new()
	event.physical_keycode = code
	return event
	
func _mouse(button: MouseButton) -> InputEventMouseButton:
	var event := InputEventMouseButton.new()
	event.button_index = button
	return event
	
func _pad(button: JoyButton) -> InputEventJoypadButton:
	var event := InputEventJoypadButton.new()
	event.button_index = button
	event.device = -1
	return event
	
func _axis(axis: JoyAxis, value: float) -> InputEventJoypadMotion:
	var event := InputEventJoypadMotion.new()
	event.axis = axis
	event.axis_value = value
	event.device = -1
	return event
