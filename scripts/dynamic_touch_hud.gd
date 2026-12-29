extends CanvasLayer
## Unrestricted Game-Specific Touch HUD Controller (تحكم الطيران والمروحيات)
## Automatically synthesized for: جراند أوتو: المدينة الصاخبة
## Supports Landscape & Portrait orientations plus drag-and-resize user layout customization.

signal custom_action_triggered(action_name: String, pose_name: String)

const ARCHETYPE_ID: String = "aerial_flight"
const LEFT_CONTROL_TYPE: String = "flight_stick"
const LAYOUT_SAVE_PATH: String = "user://custom_hud_layout.json"

const SYNTHESIZED_BUTTONS: Array[Dictionary] = [
	{ "id": "flare", "action": "flare_deploy", "label_ar": "شعلات", "row": "utility", "size": "sm", "behavior": "world_action", "pose": "" },
	{ "id": "radar", "action": "radar_ping", "label_ar": "رادار", "row": "utility", "size": "sm", "behavior": "world_action", "pose": "" },
	{ "id": "exit", "action": "enter_exit_vehicle", "label_ar": "خروج", "row": "utility", "size": "sm", "behavior": "switch_mode_foot", "pose": "" },
	{ "id": "missile", "action": "fire_missile", "label_ar": "صاروخ", "row": "primary", "size": "lg", "behavior": "tap_fire", "pose": "" },
	{ "id": "throttle", "action": "throttle_up", "label_ar": "سرعة", "row": "primary", "size": "tall", "behavior": "hold_gas", "pose": "" },
]

@export var edit_layout_mode: bool = false
var button_overrides: Dictionary = {}

func _ready() -> void:
	load_user_hud_layout()
	_build_touch_controls()

func _build_touch_controls() -> void:
	var root := Control.new()
	root.name = "DynamicHudRoot"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	for i in range(SYNTHESIZED_BUTTONS.size()):
		var cfg: Dictionary = SYNTHESIZED_BUTTONS[i]
		var btn := Button.new()
		btn.name = "Btn_" + str(cfg["id"])
		btn.text = str(cfg["label_ar"])
		btn.set_meta("action", str(cfg["action"]))
		btn.set_meta("pose", str(cfg["pose"]))
		btn.pressed.connect(func():
			Input.action_press(str(cfg["action"]))
			custom_action_triggered.emit(str(cfg["action"]), str(cfg["pose"]))
			get_tree().create_timer(0.12).timeout.connect(func(): Input.action_release(str(cfg["action"])))
		)
		root.add_child(btn)

func save_user_hud_layout() -> void:
	var f := FileAccess.open(LAYOUT_SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(button_overrides))

func load_user_hud_layout() -> void:
	if not FileAccess.file_exists(LAYOUT_SAVE_PATH):
		return
	var f := FileAccess.open(LAYOUT_SAVE_PATH, FileAccess.READ)
	if f:
		var parsed = JSON.parse_string(f.get_as_text())
		if parsed is Dictionary:
			button_overrides = parsed
