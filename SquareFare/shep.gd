extends Node2D

@export var slide_distance := 300.0          # pixels to move right
@export var use_area_detection := true       # toggle between area check vs simple rect


var is_toggled := false
var original_position: Vector2
var screen_size: Vector2


func _ready() -> void:
	get_viewport().set_disable_input(false)
	screen_size = get_viewport_rect().size
	original_position = Vector2(0, screen_size.y / 2)
	position = original_position


func _input(event: InputEvent) -> void:
	if not event is InputEventMouseButton:
		return
		
	if not event.button_index == MOUSE_BUTTON_LEFT:
		return
		
	if not event.pressed:
		return  # we only care about press (not release)
	
	if is_mouse_over_self():
		toggle_state()


func is_mouse_over_self() -> bool:
	if not use_area_detection:
		# Alternative: simple rectangular check (faster, no physics)
		var mouse_pos = get_global_mouse_position()
		var rect = get_rect_global()  # you'll need to implement or use Control/Area2D bounds
		return rect.has_point(mouse_pos)
	
	# Physics-based detection (your original approach)
	var space = get_world_2d().direct_space_state
	var params = PhysicsPointQueryParameters2D.new()
	params.position = get_global_mouse_position()
	params.collide_with_areas = true
	
	for result in space.intersect_point(params):
		# Check if any detected area belongs to this node
		if result.collider.get_parent() == self:
			return true
	
	return false


func toggle_state() -> void:
	if is_toggled:
		# Reset
		position = original_position
		scale.x = 1.0
		is_toggled = false
	else:
		# Activate / slide
		position.x = original_position.x + slide_distance
		# scale.x = -1.0   ← uncomment if you want to flip horizontally
		is_toggled = true


# Optional helper - if you're using Sprite2D / TextureRect / etc.
func get_rect_global() -> Rect2:
	# Example for Sprite2D — adjust depending on your actual child node
	if has_node("Sprite2D"):
		var sprite = $Sprite2D
		var size = sprite.get_texture().get_size() * sprite.scale
		var half = size / 2.0
		return Rect2(global_position - half, size)
	
	# fallback
	return Rect2(global_position - Vector2(60, 40), Vector2(120, 80))
