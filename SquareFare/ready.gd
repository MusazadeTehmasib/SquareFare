extends Node2D

var button_rect := Rect2()
var button_size := Vector2(160, 60)
var margin := Vector2(20, 20)
var font: Font


func _ready():
	font = ThemeDB.fallback_font
	update_button_rect()
	get_viewport().size_changed.connect(update_button_rect)


func update_button_rect():
	var screen_size = get_viewport_rect().size
	button_rect.position = screen_size - button_size - margin
	button_rect.size = button_size
	queue_redraw()


func _draw():
	# Button background
	draw_rect(button_rect, Color.GREEN)

	# Button text
	var text := "READY"
	var text_size = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 24)

	var text_pos = button_rect.position \
		+ (button_size - text_size) / 2 \
		+ Vector2(0, font.get_ascent(24))

	draw_string(font, text_pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color.BLACK)

func _input(event):
	# Left click
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if button_rect.has_point(event.position):
			_on_ready_pressed()

	# Enter key
	if event.is_action_pressed("ui_accept"):
		_on_ready_pressed()

func _on_ready_pressed():
	print("READY button pressed!")
