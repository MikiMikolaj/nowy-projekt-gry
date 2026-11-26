# TuningPanel: debug-only registry for live tuning. Any node calls TuningPanel.register("Tab", resource) and
# the F2 panel shows sliders for it. In release builds register() does nothing and no panel is ever created.
extends Node

const PANEL_SCENE_PATH: String = "res://ui/tuning_panel/tuning_panel.tscn"

var _panel: Node
# Registrations that arrive before _ready (the main scene can enter the tree first), as [tab_name, resource].
var _pending: Array[Array] = []


func _ready() -> void:
	if not OS.is_debug_build():
		return
	# load(), not preload(): a release build must never even load the panel scene.
	_panel = (load(PANEL_SCENE_PATH) as PackedScene).instantiate()
	add_child(_panel)
	for entry: Array in _pending:
		_panel.add_resource(entry[0], entry[1])
	_pending.clear()


## Shows `resource` on the tab `tab_name` (the tab is created on first use). Registering the same resource
## again is ignored, so every walker can register the shared WalkerStats. Edits change the resource itself,
## so everything that uses it changes at once.
func register(tab_name: String, resource: Resource) -> void:
	if not OS.is_debug_build() or resource == null:
		return
	if _panel == null:
		_pending.append([tab_name, resource])
		return
	_panel.add_resource(tab_name, resource)
