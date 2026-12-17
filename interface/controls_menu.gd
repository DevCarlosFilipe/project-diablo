extends CenterContainer
# Screen to remap keyboard, mouse and gamepad buttons.

signal closed

const LABELS := {
	"move_up": "Move up", "move_down": "Move down",
	"move_left": "Move left", "move_right": "Move right",
	"move_click": "Click to move", "attack": "Attack",
}
const PAD_NAMES := {
	0: "A / Cross", 1: "B / Circle", 2: "X / Square", 3: "Y / Triangle",
	4: "Back", 7: "L3", 8: "R3", 9: "LB / L1", 10: "RB / R1",
	11: "D-Pad up", 12: "D-Pad down", 13: "D-Pad left", 14: "D-Pad right",
}

var _grid: GridContainer
var _buttons := {} # [action, device] -> Button
var _waiting: Array = [] # [action, device] being remapped

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)

	var box := VBoxContainer.new()
	add_child(box)

	_grid = GridContainer.new()
	_grid.columns = 4
	box.add_child(_grid)

	for title in ["Action", "Keyboard", "Mouse", "Gamepad"]:
		var label := Label.new()
		label.text = title
		_grid.add_child(label)

	for action in InputSettings.ACTIONS:
		var label := Label.new()
		label.text = LABELS[action]
		_grid.add_child(label)
		for device in 3:
			var button := Button.new()
			button.custom_minimum_size.x = 170
			button.disabled = action == "move_click" and device == InputSettings.Device.GAMEPAD
			button.pressed.connect(_start_waiting.bind(action, device))
			_grid.add_child(button)
			_buttons[[action, device]] = button

	_add_button(box, "Restore defaults", _restore)
	_add_button(box, "Back", _close)
	visible = false

func open() -> void:
	visible = true
	_refresh()
	_buttons[["move_up", 0]].grab_focus()

func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("pause"): # Esc or Start cancels / goes back
		if _waiting.is_empty():
			_close()
		else:
			_stop_waiting()
		get_viewport().set_input_as_handled()
		return
	if _waiting.is_empty():
		return

	var binding: InputEvent = InputSettings.make_binding(event)
	if binding != null and InputSettings.device_of(binding) == _waiting[1]:
		InputSettings.rebind(_waiting[0], binding)
		get_viewport().set_input_as_handled()
		_stop_waiting()

func _start_waiting(action: String, device: int) -> void:
	_waiting = [action, device]
	_refresh()
	_buttons[_waiting].text = "Press..."

func _stop_waiting() -> void:
	_waiting = []
	_refresh()

func _restore() -> void:
	InputSettings.reset_bindings()
	InputSettings.save()
	_stop_waiting()

func _close() -> void:
	_waiting = []
	visible = false
	closed.emit()

func _refresh() -> void:
	for key in _buttons:
		_buttons[key].text = _event_name(InputSettings.get_binding(key[0], key[1]))

func _event_name(event: InputEvent) -> String:
	if event == null:
		return "---"
	if event is InputEventKey:
		return event.as_text_physical_keycode()
	if event is InputEventJoypadButton:
		return PAD_NAMES.get(event.button_index, "Button %d" % event.button_index)
	if event is InputEventJoypadMotion:
		if event.axis >= JOY_AXIS_TRIGGER_LEFT:
			return "LT / L2" if event.axis == JOY_AXIS_TRIGGER_LEFT else "RT / R2"
		var stick := "L stick" if event.axis < JOY_AXIS_RIGHT_X else "R stick"
		var names := ["left", "right"] if event.axis % 2 == 0 else ["up", "down"]
		return "%s %s" % [stick, names[0] if event.axis_value < 0 else names[1]]
	return event.as_text()

func _add_button(parent: Node, text: String, action: Callable) -> void:
	var button := Button.new()
	button.text = text
	button.pressed.connect(action)
	parent.add_child(button)
