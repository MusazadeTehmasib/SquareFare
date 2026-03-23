extends Control

@onready var buttons = [$Buttons/StartButton, $Buttons/OptionsButton, $Buttons/QuitButton]
var current_focus_index = 0

func _ready():
	set_anchors_preset(Control.PRESET_FULL_RECT)
	setup_animations()
	connect_signals()
	fix_button_layout()  # ADD THIS LINE
	buttons[0].grab_focus()

func fix_button_layout():
	# Method 1: Simple positioning (try this first)
	var screen_size = get_viewport_rect().size
	$Buttons.position = Vector2(screen_size.x / 2 - 100, screen_size.y * 0.6)
	
	# Make buttons larger
	for button in buttons:
		button.custom_minimum_size = Vector2(200, 60)
		
		# Optional: Larger font
		button.add_theme_font_size_override("font_size", 20)

func setup_animations():
	modulate.a = 0
	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 1.0, 1.0)

func connect_signals():
	$Buttons/StartButton.pressed.connect(_on_start_button_pressed)
	$Buttons/OptionsButton.pressed.connect(_on_options_button_pressed)
	$Buttons/QuitButton.pressed.connect(_on_quit_button_pressed)
	
	for button in buttons:
		button.mouse_entered.connect(_on_button_hover)

func _on_button_hover():
	print("Button hovered!")

func _on_start_button_pressed():
	await transition_to_scene("res://node_2d.tscn")

func _on_options_button_pressed():
	await transition_to_scene("res://node_2d.tscn")

func _on_quit_button_pressed():
	await get_tree().create_timer(0.2).timeout
	get_tree().quit()

func transition_to_scene(scene_path):
	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.5)
	await tween.finished
	get_tree().change_scene_to_file(scene_path)

func _input(event):
	if event.is_action_pressed("ui_down"):
		current_focus_index = (current_focus_index + 1) % buttons.size()
		buttons[current_focus_index].grab_focus()
	elif event.is_action_pressed("ui_up"):
		current_focus_index = (current_focus_index - 1) % buttons.size()
		buttons[current_focus_index].grab_focus()
