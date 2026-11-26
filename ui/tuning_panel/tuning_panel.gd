# TuningPanel UI: the F2 window, created by the TuningPanel autoload in debug builds only. One tab per
# registered tab name; each tab holds a TuningSection per resource plus Save/Reset buttons for that tab.
extends CanvasLayer

const FONT_SIZE: int = 16
const MARGIN: int = 16
const PANEL_WIDTH: float = 720.0
const CANVAS_LAYER: int = 11

var _tabs: TabContainer
var _status_label: Label
## Tab name → the box its sections go in.
var _section_boxes: Dictionary[String, VBoxContainer] = {}
## Tab name → its TuningSections.
var _sections: Dictionary[String, Array] = {}
var _registered: Dictionary[Resource, bool] = {}


func _ready() -> void:
	layer = CANVAS_LAYER
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_build()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"tuning_panel"):
		visible = not visible


## Adds a section for `resource` to the tab `tab_name`. A resource that is already shown is skipped.
func add_resource(tab_name: String, resource: Resource) -> void:
	if _registered.has(resource):
		return
	_registered[resource] = true
	var section: TuningSection = TuningSection.new()
	section.setup(resource, FONT_SIZE)
	_get_section_box(tab_name).add_child(section)
	_sections[tab_name].append(section)


func _build() -> void:
	var panel: PanelContainer = PanelContainer.new()
	# Grows leftward from the right edge (otherwise it would extend off-screen).
	panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	panel.custom_minimum_size = Vector2(PANEL_WIDTH, get_viewport().get_visible_rect().size.y - 2.0 * MARGIN)
	add_child(panel)
	var box: VBoxContainer = VBoxContainer.new()
	panel.add_child(box)
	box.add_child(_make_label("Tuning (F2)"))
	_tabs = TabContainer.new()
	_tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	# No keyboard focus anywhere: arrow keys and Space must keep controlling the player.
	_tabs.tab_focus_mode = Control.FOCUS_NONE
	_tabs.add_theme_font_size_override(&"font_size", FONT_SIZE)
	box.add_child(_tabs)
	_status_label = _make_label("")
	box.add_child(_status_label)
	panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, MARGIN)


func _get_section_box(tab_name: String) -> VBoxContainer:
	if _section_boxes.has(tab_name):
		return _section_boxes[tab_name]
	var page: VBoxContainer = VBoxContainer.new()
	page.name = tab_name
	_tabs.add_child(page)
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.focus_mode = Control.FOCUS_NONE
	page.add_child(scroll)
	var sections: VBoxContainer = VBoxContainer.new()
	sections.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(sections)
	var buttons: HBoxContainer = HBoxContainer.new()
	page.add_child(buttons)
	buttons.add_child(_make_button("Save %s" % tab_name, _save.bind(tab_name)))
	buttons.add_child(_make_button("Reset %s" % tab_name, _reset.bind(tab_name)))
	_section_boxes[tab_name] = sections
	_sections[tab_name] = []
	return sections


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


# Writes only the resources in this tab that were changed, each to its own .tres file.
func _save(tab_name: String) -> void:
	var saved: PackedStringArray = []
	var failed: PackedStringArray = []
	for section: TuningSection in _sections[tab_name]:
		if not section.is_dirty():
			continue
		var error: Error = section.save()
		if error == OK:
			saved.append(section.file_name())
		else:
			failed.append("%s (%s)" % [section.file_name(), error_string(error)])
	if not failed.is_empty():
		_status_label.text = "Save failed: %s" % ", ".join(failed)
	elif saved.is_empty():
		_status_label.text = "%s: nothing changed" % tab_name
	else:
		_status_label.text = "Saved %s" % ", ".join(saved)


# Throws away unsaved changes in this tab by reloading every resource from its file.
func _reset(tab_name: String) -> void:
	for section: TuningSection in _sections[tab_name]:
		section.reset()
	_status_label.text = "%s reset to the saved files" % tab_name
