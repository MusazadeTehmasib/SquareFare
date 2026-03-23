extends Node2D

func _ready():
	var grid_width = 9
	var grid_height = 16
	var cell_size = Vector2(40, 40)     # Size of each grid cell
	var spacing = Vector2(2, 2)         # Space between cells
	
	# Get screen size
	var screen_size = get_viewport_rect().size
	
	# Calculate total grid size
	var total_width = grid_width * cell_size.x + (grid_width - 1) * spacing.x
	var total_height = grid_height * cell_size.y + (grid_height - 1) * spacing.y
	
	# Calculate starting position (centered)
	var start_x = (screen_size.x - total_width) / 2
	var start_y = (screen_size.y - total_height) / 2 - 125
	
	# Create container for the grid
	var grid_container = Control.new()
	grid_container.position = Vector2(start_x, start_y)
	add_child(grid_container)
	
	# Create the 9×16 grid with checkerboard pattern
	for row in range(grid_height):
		for col in range(grid_width):
			# Calculate cell position
			var cell_pos = Vector2(
				col * (cell_size.x + spacing.x),
				row * (cell_size.y + spacing.y)
			)
			
			# Create cell container
			var cell = Control.new()
			cell.position = cell_pos
			cell.size = cell_size
			grid_container.add_child(cell)
			
			# Determine checkerboard color
			var is_dark_cell = (col + row) % 2 == 0
			var cell_color = Color(0.2, 0.5, 0.2) if is_dark_cell else Color(0.4, 0.8, 0.4)
			
			# Create cell background
			var background = ColorRect.new()
			background.size = cell_size
			background.color = cell_color
			background.mouse_filter = Control.MOUSE_FILTER_PASS
			cell.add_child(background)
			# ← coordinate label removed
