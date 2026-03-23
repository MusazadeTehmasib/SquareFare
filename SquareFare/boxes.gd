# BoxGrid.gd
# Attach to the parent Node2D that has your 4 label .tscn instances as direct children

extends Node2D

@export var cell_size := Vector2(420, 320)   # Adjust to match your card/label visual size
@export var spacing   := Vector2(60, 80)     # Gap between the four zones

var label_scenes: Array[Node2D] = []         # Will hold your 4 Node2D "label" instances


func _ready() -> void:
	call_deferred("_collect_and_arrange")     # Defers to next frame → safe for instanced scenes


func _collect_and_arrange() -> void:
	label_scenes.clear()
	
	for child in get_children():
		if child is Node2D and child.has_node("Sprite2D"):  # more reliable filter
			label_scenes.append(child)
	
	if label_scenes.size() != 4:
		push_warning("Expected 4 labels, found %d" % label_scenes.size())
		for c in get_children():
			print("Child: %s (%s) → has Sprite2D? %s" % [c.name, c.get_class(), c.has_node("Sprite2D")])
		return
	
	var screen_size := get_viewport_rect().size
	var grid_w := 2 * cell_size.x + spacing.x
	var grid_h := 2 * cell_size.y + spacing.y
	
	var start := (screen_size - Vector2(grid_w, grid_h)) / 2
	
	for i in 4:
		var node: Node2D = label_scenes[i]
		var col := i % 2
		var row := i / 2
		
		# Option A: assume label origin = center of card
		node.position = start + Vector2(
			col * (cell_size.x + spacing.x) + 650,
			row * (cell_size.y + spacing.y)
		)
		
		# Option B: if label origin = top-left, uncomment this instead:
		# node.position = start + Vector2(
		#     col * (cell_size.x + spacing.x) + cell_size.x / 2,
		#     row * (cell_size.y + spacing.y) + cell_size.y / 2
		# )
		
		# Fix collision (assuming sprite centered → collision also centered)
		var shape_node = node.get_node_or_null("Area2D/CollisionShape2D")
		if shape_node and shape_node.shape is RectangleShape2D:
			shape_node.shape.extents = cell_size / 2
			shape_node.position = Vector2.ZERO   # most common correct value
	
	print("BoxGrid arranged – top-left of grid at ", start)
