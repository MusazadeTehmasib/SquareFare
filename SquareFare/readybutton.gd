extends Control

func _ready():
	# Ensure root fills the screen
	set_anchors_preset(Control.PRESET_FULL_RECT)

	# Margin container
	var margin = MarginContainer.new()
	add_child(margin)
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_bottom", 20)

	# VBox to push content down
	var vbox = VBoxContainer.new()
	margin.add_child(vbox)
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)

	# Vertical spacer
	var v_spacer = Control.new()
	v_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(v_spacer)

	# HBox to push content right
	var hbox = HBoxContainer.new()
	vbox.add_child(hbox)
	hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	# Horizontal spacer
	var h_spacer = Control.new()
	h_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_child(h_spacer)

	# READY button
	var ready_button = Button.new()
	ready_button.text = "READY"
	ready_button.custom_minimum_size = Vector2(160, 60)
	hbox.add_child(ready_button)

	ready_button.pressed.connect(_on_ready_pressed)

func _on_ready_pressed():
	print("READY button pressed!")
