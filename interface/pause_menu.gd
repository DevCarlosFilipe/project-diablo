extends CanvasLayer
# Pause menu where the player picks the control mode.

const MODE_NAMES := ["Mouse", "Keyboard (WASD)", "Gamepad"]

var _panel: CenterContainer
var _buttons: Array[Button] = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS # keeps working while paused

	_panel = CenterContainer.new()
	_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_panel)

	var box := VBoxContainer.new()
	_panel.add_child(box)

	for i in MODE_NAMES.size():
		var button := Button.new()
		button.pressed.connect(_select_mode.bind(i))
		box.add_child(button)
		_buttons.append(button)

	var resume := Button.new()
	resume.text = "Resume"
	resume.pressed.connect(_toggle)
	box.add_child(resume)

	_panel.visible = false
	_refresh()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		_toggle()

func _toggle() -> void:
	_panel.visible = not _panel.visible
	get_tree().paused = _panel.visible
	if _panel.visible:
		_buttons[InputSettings.mode].grab_focus()

func _select_mode(index: int) -> void:
	InputSettings.mode = index as InputSettings.Mode
	_refresh()

func _refresh() -> void:
	for i in _buttons.size():
		var mark := "> " if i == InputSettings.mode else ""
		_buttons[i].text = mark + MODE_NAMES[i]
