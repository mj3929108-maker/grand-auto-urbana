extends Control

## iKahraba OS - GrandAutoUrbana Smartphone System
## Handles contacts, missions, and web browsing UI.

signal mission_accepted(mission_id: String)
signal phone_closed

@onready var clock_label: Label = $Screen/TopBar/Clock
@onready var apps_container: GridContainer = $Screen/HomeScreen/Apps
@onready var contact_list: VBoxContainer = $Screen/ContactsApp/Scroll/List
@onready var browser_ui: Control = $Screen/BrowserApp

var is_open: bool = false
var player_balance: int = 1500

func _ready() -> void:
	visible = false
	_update_time()
	_populate_contacts()

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("toggle_phone"):
		if is_open: close_phone() else: open_phone()
	
	if is_open:
		_update_time()

func open_phone() -> void:
	is_open = true
	visible = true
	var tween = create_tween()
	tween.tween_property(self, "position:y", 100, 0.4).from(get_viewport_rect().size.y)
	tween.set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)

func close_phone() -> void:
	var tween = create_tween()
	tween.tween_property(self, "position:y", get_viewport_rect().size.y, 0.3)
	tween.set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_IN)
	tween.finished.connect(func(): 
		visible = false
		is_open = false
		phone_closed.emit()
	)

func _update_time() -> void:
	var time = Time.get_time_dict_from_system()
	clock_label.text = "%02d:%02d" % [time.hour, time.minute]

func _populate_contacts() -> void:
	var contacts = [
		{"name": "Lamar", "phone": "555-0102", "job": "Street Race"},
		{"name": "The Boss", "phone": "555-9988", "job": "Heist Setup"},
		{"name": "Mechanic", "phone": "555-CAR-HELP", "job": "Vehicle Delivery"}
	]
	
	for c in contacts:
		var btn = Button.new()
		btn.text = c.name + "\n" + c.job
		btn.custom_minimum_size.y = 80
		btn.pressed.connect(_on_contact_pressed.bind(c))
		contact_list.add_child(btn)

func _on_contact_pressed(contact_data: Dictionary) -> void:
	print("Calling ", contact_data.name)
	# Logic for starting dialogue or mission
	mission_accepted.emit(contact_data.job)
	close_phone()

func open_app(app_name: String) -> void:
	# Hide all app containers
	$Screen/HomeScreen.visible = false
	$Screen/ContactsApp.visible = false
	$Screen/BrowserApp.visible = false
	
	match app_name:
		"Home": $Screen/HomeScreen.visible = true
		"Contacts": $Screen/ContactsApp.visible = true
		"Internet": $Screen/BrowserApp.visible = true

func _on_home_button_pressed() -> void:
	open_app("Home")
