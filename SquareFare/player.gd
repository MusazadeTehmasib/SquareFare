extends Node2D

# Player position in grid coordinates - starts at bottom
var player_grid_position = Vector2(0, 0)
var player_node: ColorRect
var grid_container: Control
var scale_factor = 8

func _ready():
	var grid_width = 11
	var grid_height = 21
	var cell_size = Vector2(30, 30)
	var spacing = Vector2(2, 2)
	
	
	var screen_size = get_viewport_rect().size
	
	var total_width = grid_width * cell_size.x + (grid_width - 1) * spacing.x - 105
	var total_height = grid_height * cell_size.y + (grid_height - 1) * spacing.y + 10
	
	var start_x = (screen_size.x - total_width) / 2 
	var start_y = (screen_size.y - total_height) / 2 - 125
	
	# Create container for the grid
	grid_container = Control.new()
	grid_container.position = Vector2(start_x, start_y + 40)
	add_child(grid_container)
	
	# ─────────────────────────────────────────────────────────────
	#  ADD YOUR BACKGROUND SPRITE HERE (4x scaling)
	# ─────────────────────────────────────────────────────────────
	var background_sprite = Sprite2D.new()
	background_sprite.name = "Background"
	
	# Load your sprite
	background_sprite.texture = preload("res://Battlefield2.png")
	
	# Set texture filter to nearest for pixel-perfect look (no blur)
	background_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	
	# Get original texture size
	var tex_size = background_sprite.texture.get_size()
	
	# Apply 4x scaling using the scale_factor variable
	background_sprite.scale = Vector2(scale_factor, scale_factor)
	
	# Center the sprite in the grid container
	background_sprite.centered = false
	background_sprite.position = Vector2(
		(total_width - (tex_size.x * scale_factor)) / 2,
		(total_height - (tex_size.y * scale_factor)) / 2
	)
	
	grid_container.add_child(background_sprite)
	# Make sure background is drawn first (behind everything)
	background_sprite.z_index = -1
	# ─────────────────────────────────────────────────────────────
	
	# Create invisible grid cells (with sprite highlight)
	for row in range(grid_height):
		for col in range(grid_width):
			var cell_pos = Vector2(
				col * (cell_size.x + spacing.x),
				row * (cell_size.y + spacing.y) + 10
			)
			
			var cell = Control.new()
			cell.position = cell_pos
			cell.size = cell_size
			cell.set_meta("grid_x", col)
			cell.set_meta("grid_y", row)
			cell.mouse_filter = Control.MOUSE_FILTER_PASS
			cell.gui_input.connect(_on_cell_clicked.bind(cell))
			grid_container.add_child(cell)
			
			# Highlight overlay using a sprite instead of red square
			var highlight_sprite = Sprite2D.new()
			highlight_sprite.name = "HighlightSprite"
			# Load your highlight sprite - change this path to your actual sprite
			highlight_sprite.texture = preload("res://Player.png")  # Make sure this file exists
			highlight_sprite.visible = false
			
			# Scale sprite to fit cell
			if highlight_sprite.texture:
				var tex_size_sprite = highlight_sprite.texture.get_size()
				var scale_factor_sprite = min(cell_size.x / tex_size_sprite.x, cell_size.y / tex_size_sprite.y)
				highlight_sprite.scale = Vector2(scale_factor_sprite + 2.5, scale_factor_sprite + 2.5)
				
				# Center the sprite
				var scaled_size = tex_size_sprite * scale_factor_sprite
				highlight_sprite.position = (cell_size - scaled_size) / 2 + Vector2(-15, 12)
			
			cell.add_child(highlight_sprite)
			cell.set_meta("highlight_node", highlight_sprite)
	
	# Set initial position
	setup_input()
	update_highlights()

func setup_input():
	set_process_input(true)

func _input(event):
	if event is InputEventKey and event.pressed:
		var new_position = player_grid_position
		match event.keycode:
			KEY_W, KEY_UP:
				new_position.y = max(0, player_grid_position.y - 1)
			KEY_S, KEY_DOWN:
				new_position.y = min(20, player_grid_position.y + 1)
			KEY_A, KEY_LEFT:
				new_position.x = max(0, player_grid_position.x - 1)
			KEY_D, KEY_RIGHT:
				new_position.x = min(10, player_grid_position.x + 1)
		if new_position != player_grid_position:
			player_grid_position = new_position
			update_highlights()

func _on_cell_clicked(event: InputEvent, cell: Control):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var target_x = cell.get_meta("grid_x")
		var target_y = cell.get_meta("grid_y")
		
		# Allow moving to any cell (not just adjacent)
		player_grid_position = Vector2(target_x, target_y)
		update_highlights()

func update_highlights():
	for cell in grid_container.get_children():
		if cell is Control and cell.has_meta("highlight_node"):
			var x = cell.get_meta("grid_x")
			var y = cell.get_meta("grid_y")
			var highlight = cell.get_meta("highlight_node") as Sprite2D
			
			# Only show highlight on the player's current position
			var is_player_position = (x == player_grid_position.x and y == player_grid_position.y)
			
			highlight.visible = is_player_position
