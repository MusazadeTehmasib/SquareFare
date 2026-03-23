extends Node2D

var box_names = ["Medicine", "Fuel", "Bomb", "Finance"]
var boxes: Array[Control] = []
var cards_on_boxes: Dictionary = {}

# ─── TUNABLE VALUES ─────────────────────────────────────────────
var box_size   = Vector2(400, 300)   # size of each zone
var spacing    = Vector2(20, 60)     # ← SAME value for X and Y → equal gaps
var right_offset = 640               # moves the whole 2×2 group to the right side of the board
var up_offset = -85

signal card_placed(card, box, box_name)
signal card_removed(card, box, box_name)

func _ready() -> void:
	create_grid()
	
	var check_timer = Timer.new()
	check_timer.wait_time = 0.1
	check_timer.timeout.connect(_check_cards_on_boxes)
	add_child(check_timer)
	check_timer.start()


func create_grid() -> void:
	var screen_size = get_viewport_rect().size
	
	# Clean total size (no more hacks)
	var total_width  = 2 * box_size.x + spacing.x
	var total_height = 2 * box_size.y + spacing.y
	
	# Center the grid, then shift it to the right side of the board
	var start_x = (screen_size.x - total_width) / 2 + right_offset
	var start_y = (screen_size.y - total_height) / 2 + up_offset
	
	var container = Control.new()
	container.position = Vector2(start_x, start_y)
	add_child(container)
	
	for i in range(4):
		var row = i / 2
		var col = i % 2
		
		# Clean position – no +500 or -100 hacks
		var box_pos = Vector2(
			col * (box_size.x + spacing.x - 150),
			row * (box_size.y + spacing.y)
		)
		
		var box = Control.new()
		box.position = box_pos
		box.size     = box_size
		box.name     = "Box_" + box_names[i]
		container.add_child(box)
		
		boxes.append(box)
		cards_on_boxes[box] = null
		
		var sprite = Sprite2D.new()
		sprite.name = "Sprite"
		sprite.centered = false
		box.add_child(sprite)
		
		match box_names[i]:
			"Medicine": sprite.texture = preload("res://MedicineZone1.png")
			"Fuel":     sprite.texture = preload("res://FuelZone.png")
			"Bomb":     sprite.texture = preload("res://MilitaryZone.png")
			"Finance":  sprite.texture = preload("res://EconomyZone.png")
		
		# Keep proportions + center the sprite inside the box
		if sprite.texture:
			var tex_size = sprite.texture.get_size()
			var scale_factor = min(box_size.x / tex_size.x, box_size.y / tex_size.y)
			sprite.scale = Vector2(scale_factor, scale_factor)
			var scaled_size = tex_size * scale_factor
			sprite.position = (box_size - scaled_size) / 2


# ─── The rest of your functions stay exactly the same ────────────────────────
func _check_cards_on_boxes() -> void:
	var cards = find_all_cards()
	for box in boxes:
		var previous = cards_on_boxes[box]
		cards_on_boxes[box] = null
		for card in cards:
			if is_card_over_box(card, box):
				cards_on_boxes[box] = card
				if previous != card:
					on_card_placed_on_box(card, box)
				break
		if previous != null and cards_on_boxes[box] == null:
			on_card_removed_from_box(previous, box)

func find_all_cards() -> Array:
	var cards = []
	find_cards_recursive(get_tree().get_root(), cards)
	return cards

func find_cards_recursive(node: Node, cards_array: Array) -> void:
	if node.name.contains("Card") or node.is_in_group("cards"):
		if not node in cards_array:
			cards_array.append(node)
	for child in node.get_children():
		find_cards_recursive(child, cards_array)

func is_card_over_box(card: Node, box: Control) -> bool:
	if not card or not box: return false
	var card_pos = card.global_position
	var card_size := Vector2(180, 240)
	if "size" in card:
		card_size = card.size
	elif card is Sprite2D and card.texture:
		card_size = card.texture.get_size() * card.scale
	elif card.has_method("get_texture") and card.get_texture():
		card_size = card.get_texture().get_size() * card.scale
	var card_center = card_pos + card_size / 2
	var box_rect = Rect2(box.global_position, box.size)
	return box_rect.has_point(card_center)

func on_card_placed_on_box(card: Node, box: Control) -> void:
	var idx = boxes.find(box)
	if idx == -1: return
	var box_name = box_names[idx]
	print("Card placed on ", box_name)
	highlight_box(box, true)
	card_placed.emit(card, box, box_name)

func on_card_removed_from_box(card: Node, box: Control) -> void:
	var idx = boxes.find(box)
	if idx == -1: return
	var box_name = box_names[idx]
	print("Card removed from ", box_name)
	highlight_box(box, false)
	card_removed.emit(card, box, box_name)

func highlight_box(box: Control, enable: bool) -> void:
	var sprite = box.get_node_or_null("Sprite") as Sprite2D
	if sprite:
		if enable:
			sprite.modulate = Color(1.3, 1.3, 1.5, 1.0)
		else:
			sprite.modulate = Color(1,1,1,1)

# Add these new functions near the bottom

func get_box_at_position(global_pos: Vector2) -> Control:
	for box in boxes:
		var box_rect = Rect2(box.global_position, box.size)
		if box_rect.has_point(global_pos):
			return box
	return null


func is_position_over_any_box(global_pos: Vector2) -> bool:
	return get_box_at_position(global_pos) != null


# Optional: better version using card center (more accurate for placement)
func get_box_under_card(card: Node2D) -> Control:
	if not card: return null
	
	var card_center := card.global_position
	if card is Sprite2D and card.texture:
		card_center += (card.texture.get_size() * card.scale) / 2
	elif card.has_node("CollisionShape2D") or card.has_node("Area2D"):
		# If card has Area2D → use its center or approximate
		card_center += Vector2(90, 120)  # adjust to your card approx center offset
	
	return get_box_at_position(card_center)
