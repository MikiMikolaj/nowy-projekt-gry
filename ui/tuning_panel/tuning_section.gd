# TuningSection: the slider/checkbox rows for one tunable Resource, built from its exported properties.
# Edits write straight into the resource, so every node sharing it changes at once.
class_name TuningSection
extends VBoxContainer

const NAME_WIDTH: float = 300.0
const SLIDER_WIDTH: float = 230.0
const VALUE_WIDTH: float = 110.0
## Without an @export_range, a slider spans 0 to this many times the starting value (± for negatives).
const AUTO_RANGE_FACTOR: float = 3.0
## Without an @export_range, a zero float is assumed to be in px, so the slider spans 0..this × factor.
const AUTO_RANGE_ZERO_MAGNITUDE: float = 100.0
## Without an @export_range, an int slider reaches at least this.
const AUTO_RANGE_MIN_INT_MAX: float = 10.0
## Without an @export_range, a float slider has about this many steps.
const AUTO_RANGE_STEPS: float = 300.0
const VAR_PATTERN: String = "\\bvar\\s+(\\w+)"

var resource: Resource
var _dirty: bool = false
var _font_size: int = 16
var _header: Label
var _summary_label: Label
## Property name → its HSlider or CheckBox.
var _controls: Dictionary[StringName, Control] = {}
var _value_labels: Dictionary[StringName, Label] = {}
var _enum_names: Dictionary[StringName, PackedStringArray] = {}


func setup(target: Resource, font_size: int) -> void:
	resource = target
	_font_size = font_size
	_header = _make_label("", font_size + 2)
	add_child(_header)
	var docs: Dictionary[String, String] = _read_doc_comments(target.get_script() as Script)
	# A group header is only added once a row under it appears (base-class groups have no rows here).
	var pending_group: String = ""
	for property: Dictionary in target.get_property_list():
		var usage: int = property.usage
		# A new class section (e.g. the built-in Resource properties) drops the previous group.
		if usage & PROPERTY_USAGE_CATEGORY:
			pending_group = ""
			continue
		if usage & PROPERTY_USAGE_GROUP:
			pending_group = property.name
			continue
		if not (usage & PROPERTY_USAGE_SCRIPT_VARIABLE and usage & PROPERTY_USAGE_EDITOR):
			continue
		if property.type not in [TYPE_FLOAT, TYPE_INT, TYPE_BOOL]:
			continue
		if pending_group != "":
			add_child(_make_label("— %s —" % pending_group, font_size))
			pending_group = ""
		var tooltip: String = docs.get(String(property.name), "")
		if property.type == TYPE_BOOL:
			_add_check_row(property.name, tooltip)
		else:
			_add_slider_row(property, tooltip)
	# Optional: a resource can show values derived from its exports (e.g. gravity from jump height).
	if resource.has_method(&"tuning_summary"):
		_summary_label = _make_label("", font_size)
		add_child(_summary_label)
	add_child(HSeparator.new())
	_refresh_labels()


func is_dirty() -> bool:
	return _dirty


func file_name() -> String:
	return resource.resource_path.get_file()


## Writes the resource back to its own .tres file.
func save() -> Error:
	var path: String = resource.resource_path
	if not path.begins_with("res://") or path.contains("::"):
		return ERR_FILE_BAD_PATH
	# ResourceSaver drops the file's uid when it rewrites it; put the same uid back so the editor
	# doesn't see it as a new file.
	var uid: int = ResourceLoader.get_resource_uid(path)
	var error: Error = ResourceSaver.save(resource, path)
	if error == OK and uid != ResourceUID.INVALID_ID:
		error = ResourceSaver.set_uid(path, uid)
	if error == OK:
		_dirty = false
		_refresh_labels()
	return error


## Copies every value from the file back into the live resource (same object, so users keep sharing it).
func reset() -> void:
	var saved: Resource = ResourceLoader.load(resource.resource_path, "", ResourceLoader.CACHE_MODE_IGNORE)
	if saved == null:
		return
	for property: Dictionary in saved.get_property_list():
		if property.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and property.usage & PROPERTY_USAGE_STORAGE:
			resource.set(property.name, saved.get(property.name))
	for property: StringName in _controls:
		var control: Control = _controls[property]
		if control is HSlider:
			(control as HSlider).set_value_no_signal(resource.get(property))
		else:
			(control as CheckBox).set_pressed_no_signal(resource.get(property))
	_dirty = false
	_refresh_labels()


func _add_slider_row(property: Dictionary, tooltip: String) -> void:
	var slider: HSlider = HSlider.new()
	_configure_range(slider, property)
	slider.custom_minimum_size.x = SLIDER_WIDTH
	slider.focus_mode = Control.FOCUS_NONE
	slider.set_value_no_signal(resource.get(property.name))
	slider.value_changed.connect(_on_slider_changed.bind(property.name, property.type))
	_add_row(property.name, slider, tooltip)


func _add_check_row(property: StringName, tooltip: String) -> void:
	var check: CheckBox = CheckBox.new()
	check.focus_mode = Control.FOCUS_NONE
	check.set_pressed_no_signal(resource.get(property))
	check.toggled.connect(_on_check_toggled.bind(property))
	_add_row(property, check, tooltip)


func _add_row(property: StringName, control: Control, tooltip: String) -> void:
	var row: HBoxContainer = HBoxContainer.new()
	add_child(row)
	var name_label: Label = _make_label(property, _font_size)
	name_label.custom_minimum_size.x = NAME_WIDTH
	name_label.clip_text = true
	# Labels ignore the mouse by default, which would also hide their tooltip.
	name_label.mouse_filter = Control.MOUSE_FILTER_STOP
	row.add_child(name_label)
	control.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(control)
	var value_label: Label = _make_label("", _font_size)
	value_label.custom_minimum_size.x = VALUE_WIDTH
	row.add_child(value_label)
	for part: Control in [name_label, control]:
		part.tooltip_text = tooltip
	_controls[property] = control
	_value_labels[property] = value_label


# Uses the @export_range (or enum) hint when there is one; otherwise guesses a range around the value.
func _configure_range(slider: HSlider, property: Dictionary) -> void:
	var is_int: bool = property.type == TYPE_INT
	var hint: int = property.hint
	var hint_string: String = property.hint_string
	if hint == PROPERTY_HINT_RANGE:
		var parts: PackedStringArray = hint_string.split(",")
		slider.min_value = parts[0].to_float()
		slider.max_value = parts[1].to_float()
		var has_step: bool = parts.size() > 2 and parts[2].strip_edges().is_valid_float()
		slider.step = parts[2].to_float() if has_step else (1.0 if is_int else _auto_step(slider))
		return
	if hint == PROPERTY_HINT_ENUM:
		var names: PackedStringArray = []
		for entry: String in hint_string.split(","):
			names.append(entry.get_slice(":", 0))
		_enum_names[property.name] = names
		slider.min_value = 0.0
		slider.max_value = names.size() - 1
		slider.step = 1.0
		return
	var value: float = resource.get(property.name)
	var magnitude: float = absf(value)
	if magnitude == 0.0:
		magnitude = 1.0 if is_int else AUTO_RANGE_ZERO_MAGNITUDE
	slider.max_value = magnitude * AUTO_RANGE_FACTOR
	slider.min_value = -slider.max_value if value < 0.0 else 0.0
	if is_int:
		slider.max_value = maxf(slider.max_value, AUTO_RANGE_MIN_INT_MAX)
	slider.step = 1.0 if is_int else _auto_step(slider)
	# A guessed range must never clamp a value typed in the Inspector or loaded by Reset.
	slider.allow_greater = true
	slider.allow_lesser = true


# A round step (1, 0.1, 0.01, ...) giving roughly AUTO_RANGE_STEPS steps across the slider.
func _auto_step(slider: HSlider) -> float:
	var span: float = slider.max_value - slider.min_value
	return pow(10.0, floorf(log(span / AUTO_RANGE_STEPS) / log(10.0)))


func _on_slider_changed(value: float, property: StringName, type: int) -> void:
	var typed_value: Variant = value
	if type == TYPE_INT:
		typed_value = int(value)
	resource.set(property, typed_value)
	_mark_dirty()


func _on_check_toggled(pressed: bool, property: StringName) -> void:
	resource.set(property, pressed)
	_mark_dirty()


func _mark_dirty() -> void:
	_dirty = true
	_refresh_labels()


func _refresh_labels() -> void:
	_header.text = file_name() + ("  (unsaved)" if _dirty else "")
	for property: StringName in _value_labels:
		var value: Variant = resource.get(property)
		var text: String = str(value)
		if _enum_names.has(property):
			text = _enum_names[property][int(value)]
		elif value is float:
			text = str(snappedf(value, 0.001))
		_value_labels[property].text = text
	if _summary_label != null:
		_summary_label.text = resource.call(&"tuning_summary")


func _make_label(text: String, font_size: int) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.add_theme_font_size_override(&"font_size", font_size)
	return label


# Godot has no runtime API for `##` doc comments, so read them from the script source (available in debug
# runs from the editor). Returns property name → its doc comment; empty if the source is unavailable.
static func _read_doc_comments(script: Script) -> Dictionary[String, String]:
	var docs: Dictionary[String, String] = {}
	var var_regex: RegEx = RegEx.create_from_string(VAR_PATTERN)
	while script != null:
		var pending: PackedStringArray = []
		for raw_line: String in script.source_code.split("\n"):
			var line: String = raw_line.strip_edges()
			if line.begins_with("##"):
				pending.append(line.trim_prefix("##").strip_edges())
				continue
			if line.begins_with("@export") and not pending.is_empty():
				var found: RegExMatch = var_regex.search(line)
				if found != null and not docs.has(found.get_string(1)):
					docs[found.get_string(1)] = " ".join(pending)
			pending.clear()
		script = script.get_base_script()
	return docs
