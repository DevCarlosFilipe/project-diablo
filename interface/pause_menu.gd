extends CanvasLayer
# Pause menu where the player picks the control mode.

const ControlsMenu = preload("res://interface/controls_menu.gd")
const MODE_NAMES := ["Mouse", "Keyboard (WASD)", "Gamepad"]

var _panel: CenterContainer
var _controls: ControlsMenu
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

	var controls := Button.new()
	controls.text = "Controls"
	controls.pressed.connect(_open_controls)
	box.add_child(controls)

	var resume := Button.new()
	resume.text = "Resume"
	resume.pressed.connect(_toggle)
	box.add_child(resume)

	_controls = ControlsMenu.new()
	_controls.closed.connect(_close_controls)
	add_child(_controls)

	_panel.visible = false
	_refresh()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") and not _controls.visible:
		_toggle()

func _toggle() -> void:
	_panel.visible = not _panel.visible
	get_tree().paused = _panel.visible
	if _panel.visible:
		_buttons[InputSettings.mode].grab_focus()

func _select_mode(index: int) -> void:
	InputSettings.mode = index as InputSettings.Mode
	InputSettings.save()
	_refresh()

func _open_controls() -> void:
	_panel.visible = false
	_controls.open()

func _close_controls() -> void:
	_panel.visible = true
	_buttons[InputSettings.mode].grab_focus()

func _refresh() -> void:
	for i in _buttons.size():
		var mark := "> " if i == InputSettings.mode else ""
		_buttons[i].text = mark + MODE_NAMES[i]
