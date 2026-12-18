extends Node
# Global input settings (autoload). Creates the actions and stores the chosen mode.

enum Mode { MOUSE, KEYBOARD, GAMEPAD }

const SAVE_PATH := "user://controls.cfg"
const ACTIONS := ["move_up", "move_down", "move_left", "move_right", "move_click", "attack"]

enum Device { KEYBOARD, MOUSE, GAMEPAD }

var mode: Mode = Mode.KEYBOARD

func _ready() -> void:
	if OS.has_feature("mobile"):
		mode = Mode.MOUSE
	reset_bindings()
	_load()

func reset_bindings() -> void:
	_set_events("move_up", [_key(KEY_W), _axis(JOY_AXIS_LEFT_Y, -1.0)])
	_set_events("move_down", [_key(KEY_S), _axis(JOY_AXIS_LEFT_Y, 1.0)])
	_set_events("move_left", [_key(KEY_A), _axis(JOY_AXIS_LEFT_X, -1.0)])
	_set_events("move_right", [_key(KEY_D), _axis(JOY_AXIS_LEFT_X, 1.0)])
	_set_events("move_click", [_mouse(MOUSE_BUTTON_LEFT)])
	_set_events("attack", [_key(KEY_SPACE), _mouse(MOUSE_BUTTON_RIGHT), _pad(JOY_BUTTON_X)])
	_set_events("pause", [_key(KEY_ESCAPE), _pad(JOY_BUTTON_START)])

func device_of(event: InputEvent) -> Device:
	if event is InputEventKey:
		return Device.KEYBOARD
	if event is InputEventMouseButton:
		return Device.MOUSE
	return Device.GAMEPAD

# The event an action uses on a device, or null.
func get_binding(action: String, device: Device) -> InputEvent:
	for event in InputMap.action_get_events(action):
		if device_of(event) == device:
			return event
	return null

# Binds a new event. If another action already used it, the two are swapped.
func rebind(action: String, new_event: InputEvent) -> void:
	var device := device_of(new_event)
	var old := get_binding(action, device)
	for other in ACTIONS:
		var used := get_binding(other, device)
		if other != action and used != null and used.as_text() == new_event.as_text():
			InputMap.action_erase_event(other, used)
			if old != null:
				InputMap.action_add_event(other, old)
	if old != null:
		InputMap.action_erase_event(action, old)
	InputMap.action_add_event(action, new_event)
	save()

# Turns what the player pressed into a clean binding, or null if it does not count.
func make_binding(event: InputEvent) -> InputEvent:
	if event is InputEventKey and event.pressed and not event.echo:
		return _key(event.physical_keycode)
	if event is InputEventMouseButton and event.pressed:
		return _mouse(event.button_index)
	if event is InputEventJoypadButton and event.pressed:
		return _pad(event.button_index)
	if event is InputEventJoypadMotion and absf(event.axis_value) > 0.6:
		return _axis(event.axis, signf(event.axis_value))
	return null

func save() -> void:
	var config := ConfigFile.new()
	config.set_value("general", "mode", mode)
	for action in ACTIONS:
		config.set_value("bindings", action, InputMap.action_get_events(action))
	config.save(SAVE_PATH)

func _load() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return
	mode = config.get_value("general", "mode", mode)
	for action in ACTIONS:
		if config.has_section_key("bindings", action):
			_set_events(action, config.get_value("bindings", action))

func _set_events(action: String, events: Array) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action, 0.2) # 0.2 = analog stick dead zone
	InputMap.action_erase_events(action)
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
	event.device = -1 # any controller
	return event

func _axis(axis: JoyAxis, value: float) -> InputEventJoypadMotion:
	var event := InputEventJoypadMotion.new()
	event.axis = axis
	event.axis_value = value
	event.device = -1
	return event
