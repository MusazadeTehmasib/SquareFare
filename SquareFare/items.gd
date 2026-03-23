extends Node2D

# Put your sprite file paths here
const SPRITE_1_PATH = "res://Medkit.png"
const SPRITE_2_PATH = "res://Landmine.png"
const SPRITE_3_PATH = "res://Gold.png"
const SPRITE_4_PATH = "res://Fuel.png"

# How far each sprite is from the exact center of the screen
const OFFSETS = [
	Vector2(820,  435),   # sprite 1 - Medkit
	Vector2( 740,  435),   # sprite 2 - Landmine
	Vector2(640,  440),   # sprite 3 - Gold
	Vector2( 540,  440)    # sprite 4 - Fuel
]

# Base scale for most sprites
const BIG_SCALE = Vector2(4.0, 4.0)

# Special scale for sprite 3 (2× smaller than the others)
const SMALLER_SCALE = Vector2(2, 2)

var sprites: Array[Sprite2D] = []

func _ready() -> void:
	create_sprites()
	center_on_screen()
	apply_scales()


# Create the four sprites
func create_sprites() -> void:
	var paths = [SPRITE_1_PATH, SPRITE_2_PATH, SPRITE_3_PATH, SPRITE_4_PATH]
	
	for i in 4:
		var sprite = Sprite2D.new()
		sprite.name = "Sprite" + str(i + 1)
		
		if ResourceLoader.exists(paths[i]):
			sprite.texture = load(paths[i])
		else:
			print("Warning: Texture not found → ", paths[i])
		
		sprite.centered = true
		add_child(sprite)
		sprites.append(sprite)


# Position them around screen center
func center_on_screen() -> void:
	var center = get_viewport_rect().size / 2.0
	
	for i in 4:
		if i < sprites.size():
			sprites[i].position = center + OFFSETS[i]


# Apply the desired scales
func apply_scales() -> void:
	for i in 4:
		if i == 2:  # sprite 3 (0-based index 2)
			sprites[i].scale = SMALLER_SCALE
		else:
			sprites[i].scale = BIG_SCALE


# Optional API if you want to change scales later
func set_scale_for_all(scale: Vector2) -> void:
	for sprite in sprites:
		sprite.scale = scale


func set_scale_for_sprite(index: int, scale: Vector2) -> void:
	if index >= 0 and index < sprites.size():
		sprites[index].scale = scale


func recenter() -> void:
	center_on_screen()
