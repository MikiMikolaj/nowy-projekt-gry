# DebugOverlay: F1 toggles a read-out of the player's state for tuning (spec §9). Built entirely in code.
extends CanvasLayer

const FONT_SIZE: int = 20
const MARGIN: float = 16.0
const ROWS: Array[StringName] = [&"state", &"velocity", &"contact", &"dash", &"hp", &"combo", &"time_scale",
		&"fps", &"fall", &"dash_distance"]

var _labels: Dictionary[StringName, Label] = {}
var _player: Player
var _attack: Node
# Fall timing: from the moment the player starts moving down in the air until they land (game time).
var _falling: bool = false
var _fall_time: float = 0.0
var _last_fall_time: float = 0.0
# Dash distance: how far the player actually moved during the Dash state.
var _dash_start: Vector2 = Vector2.ZERO
var _last_dash_distance: float = 0.0


func _ready() -> void:
	# Keeps updating during hitstop, so the overlay never looks frozen.
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	var panel: PanelContainer = PanelContainer.new()
	panel.position = Vector2(MARGIN, MARGIN)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(panel)
	var box: VBoxContainer = VBoxContainer.new()
	panel.add_child(box)
	for row: StringName in ROWS:
		var label: Label = Label.new()
		label.add_theme_font_size_override(&"font_size", FONT_SIZE)
		box.add_child(label)
		_labels[row] = label
	_player = get_tree().get_first_node_in_group(&"player") as Player
	if _player != null:
		var state_machine: StateMachine = _player.get_node(^"StateMachine") as StateMachine
		_attack = state_machine.get_node(^"Attack")
		state_machine.transitioned.connect(_on_player_transitioned)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"debug_overlay"):
		visible = not visible


func _physics_process(delta: float) -> void:
	if _player == null:
		return
	var airborne: bool = not _player.is_on_floor()
	if airborne and _player.velocity.y > 0.0 and not _falling:
		_falling = true
		_fall_time = 0.0
	elif _falling and _player.velocity.y < 0.0:
		# Went up again mid-fall (wall jump, knockback): that fall doesn't count.
		_falling = false
	if _falling:
		_fall_time += delta
		if not airborne:
			_last_fall_time = _fall_time
			_falling = false


func _process(_delta: float) -> void:
	if not visible or _player == null:
		return
	var state_machine: StateMachine = _player.get_node(^"StateMachine") as StateMachine
	var health: HealthComponent = _player.get_node(^"HealthComponent") as HealthComponent
	_labels[&"state"].text = "State: %s" % state_machine.current_state.name
	_labels[&"velocity"].text = "Velocity: (%d, %d)" % [_player.velocity.x, _player.velocity.y]
	_labels[&"contact"].text = "On floor: %s   On wall: %s" % [_player.is_on_floor(), _player.get_wall_dir() != 0]
	_labels[&"dash"].text = "Dash charges: %d" % _player.dash_charges
	_labels[&"hp"].text = "HP: %d / %d" % [health.current_hp, health.max_hp]
	_labels[&"combo"].text = "Combo step: %d" % (_attack.call(&"get_combo_step") + 1)
	_labels[&"time_scale"].text = "Time scale: %.2f" % Engine.time_scale
	_labels[&"fps"].text = "FPS: %d" % Engine.get_frames_per_second()
	_labels[&"fall"].text = "Last fall time: %.3f s" % _last_fall_time
	_labels[&"dash_distance"].text = "Last dash distance: %.1f px" % _last_dash_distance


func _on_player_transitioned(from_state: StringName, to_state: StringName) -> void:
	if to_state == &"Dash":
		_dash_start = _player.global_position
	elif from_state == &"Dash":
		_last_dash_distance = _player.global_position.distance_to(_dash_start)
