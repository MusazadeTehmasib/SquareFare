extends Node2D

func _ready():
	# Create the background sprite
	var background = Sprite2D.new()
	
	# Load your background image
	var image_path = "res://Table.png"
	var texture = load(image_path)
	
	if texture:
		# Create a new ImageTexture with proper flags for the best quality
		var image = texture.get_image()
		
		# Create a new ImageTexture with mipmaps enabled
		var new_texture = ImageTexture.create_from_image(image)
		

		
		background.texture = new_texture
		
		# Position at center of screen
		background.position = get_viewport_rect().size / 2
		
		# Optional: Scale to fit screen
		var screen_size = get_viewport_rect().size
		var texture_size = new_texture.get_size()
		
		# Calculate scale to cover screen while maintaining aspect ratio
		var scale_x = screen_size.x / texture_size.x
		var scale_y = screen_size.y / texture_size.y
		var scale = max(scale_x, scale_y)
		background.scale = Vector2(scale, scale)
		
		# Ensure it's at the back
		background.z_index = -100
		
		# Add to scene
		add_child(background)
		print("Background added successfully with antialiasing")
	else:
		print("Failed to load background image from: ", image_path)

# Alternative method using the editor
@export var background_texture: Texture2D

func _ready_alternative():
	if background_texture:
		var background = Sprite2D.new()
		background.texture = background_texture
		

		
		# Position and scale
		background.position = get_viewport_rect().size / 2
		var screen_size = get_viewport_rect().size
		var texture_size = background_texture.get_size()
		var scale_x = screen_size.x / texture_size.x
		var scale_y = screen_size.y / texture_size.y
		background.scale = Vector2(max(scale_x, scale_y), max(scale_x, scale_y))
		
		background.z_index = -100
		add_child(background)
