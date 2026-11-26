# TuningPanel: F2 toggles live sliders for the main movement numbers in PlayerStats. Changes apply
# immediately (derived gravity and jump speed are recalculated from them). Save writes player_stats.tres;
# Reset reloads it. Built entirely in code.
extends CanvasLayer

const STATS_PATH: String = "res://entities/player/player_stats.tres"
const FONT_SIZE: int = 18
const MARGIN: int = 16
const SLIDER_WIDTH: float = 360.0
## One row per tuned value: [property, min, max, step].
const SLIDERS: Array = [
	[&"max_run_speed", 200.0, 1600.0, 10.0],
	[&"ground_accel", 1000.0, 20000.0, 100.0],
	[&"jump_height", 64.0, 512.0, 2.0],
	[&"time_to_apex", 0.15, 0.6, 0.01],
	[&"fall_gravity_multiplier", 1.0, 6.0, 0.05],
	[&"max_fall_speed", 500.0, 3000.0, 50.0],
	[&"dash_distance", 100.0, 800.0, 10.0],
	[&"dash_duration", 0.05, 0.4, 0.01],
]

var _stats: PlayerStats
var _sliders: Dictionary[StringName, HSlider] = {}
var _value_labels: Dictionary[StringName, Label] = {}
var _derived_label: Label
var _status_label: Label


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	var player: Player = get_tree().get_first_node_in_group(&"player") as Player
	if player == null:
		return
	# The player's live stats resource: editing it changes the game immediately.
	_stats = player.stats
	_build()
	_sync_sliders()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"tuning_panel"):
		visible = not visible


func _build() -> void:
	var panel: PanelContainer = PanelContainer.new()
	# Grows leftward from the right edge as rows are added (otherwise it would extend off-screen).
	panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	add_child(panel)
	var box: VBoxContainer = VBoxContainer.new()
	panel.add_child(box)
	box.add_child(_make_label("Tuning (F2)"))
	for row: Array in SLIDERS:
		var property: StringName = row[0]
		var label: Label = _make_label("")
		box.add_child(label)
		_value_labels[property] = label
		var slider: HSlider = HSlider.new()
		slider.min_value = row[1]
		slider.max_value = row[2]
		slider.step = row[3]
		slider.custom_minimum_size.x = SLIDER_WIDTH
		# No keyboard focus: arrow keys and Space must keep controlling the player, not the slider.
		slider.focus_mode = Control.FOCUS_NONE
		slider.value_changed.connect(_on_slider_changed.bind(property))
		box.add_child(slider)
		_sliders[property] = slider
	_derived_label = _make_label("")
	box.add_child(_derived_label)
	var buttons: HBoxContainer = HBoxContainer.new()
	box.add_child(buttons)
	buttons.add_child(_make_button("Save", _save))
	buttons.add_child(_make_button("Reset", _reset))
	_status_label = _make_label("")
	box.add_child(_status_label)
	# Anchored only now that the rows exist, so the minimum size it is placed with is the real one.
	panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, MARGIN)


func _make_label(text: String) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.add_theme_font_size_override(&"font_size", FONT_SIZE)
	return label


func _make_button(text: String, on_pressed: Callable) -> Button:
	var button: Button = Button.new()
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override(&"font_size", FONT_SIZE)
	button.pressed.connect(on_pressed)
	return button


func _on_slider_changed(value: float, property: StringName) -> void:
	_stats.set(property, value)
	_refresh_labels()


# Moves every slider to the stats' current values without writing them back.
func _sync_sliders() -> void:
	for property: StringName in _sliders:
		_sliders[property].set_value_no_signal(_stats.get(property))
	_refresh_labels()


func _refresh_labels() -> void:
	for property: StringName in _value_labels:
		_value_labels[property].text = "%s: %s" % [property, snappedf(_stats.get(property), 0.001)]
	_derived_label.text = "gravity: %d px/s²   jump_velocity: %d px/s   dash speed: %d px/s" % [
			_stats.gravity, _stats.jump_velocity, _stats.dash_speed]


func _save() -> void:
	# ResourceSaver drops the file's uid when it rewrites it; put the same uid back so the editor
	# doesn't see it as a new file.
	var uid: int = ResourceLoader.get_resource_uid(STATS_PATH)
	var error: Error = ResourceSaver.save(_stats, STATS_PATH)
	if error == OK and uid != ResourceUID.INVALID_ID:
		error = ResourceSaver.set_uid(STATS_PATH, uid)
	_status_label.text = "Saved to player_stats.tres" if error == OK else "Save failed: %s" % error_string(error)


# Throws away unsaved slider changes: copies every value from the file back into the live resource.
func _reset() -> void:
	var saved: Resource = ResourceLoader.load(STATS_PATH, "", ResourceLoader.CACHE_MODE_IGNORE)
	for property: Dictionary in saved.get_property_list():
		if property.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and property.usage & PROPERTY_USAGE_STORAGE:
			_stats.set(property.name, saved.get(property.name))
	_sync_sliders()
	_status_label.text = "Reset to the saved file"
