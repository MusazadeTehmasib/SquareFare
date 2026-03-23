extends Node2D
# cardmanager.gd

var screen_size
var card_being_dragged = null
var card_original_pos = null
var currently_hovered_card = null
var card_original_positions = {} # Store original positions for each card
# Near the top – make this readable from anywhere
var is_any_card_being_dragged: bool = false

# UNO-style settings
var hover_rise_amount = 20  # How much cards rise when hovered (pixels)
var normal_z_index_base = 0  # Base z-index for normal cards


func _ready() -> void:
	screen_size = get_viewport_rect().size
	arrange_cards_in_grid()
	find_and_connect_cards()
	store_original_positions()


func store_original_positions():
	# Store original positions for all cards
	for child in get_children():
		if child is Node2D and child.get_node_or_null("Area2D"):
			card_original_positions[child] = child.position


func find_and_connect_cards():
	# Get all card nodes (Node2D children that have Area2D as child)
	for child in get_children():
		if child is Node2D and child.get_node_or_null("Area2D"):
			# Get metadata (if any)
			var card_value = null
			if child.has_meta("value"):
				card_value = child.get_meta("value")
			print("Found card: ", child.name, " | Metadata value: ", card_value)
			
			connect_card_signals(child)
		else:
			print("Skipping child: ", child.name, " - no Area2D found")


func arrange_cards_in_grid():
	var cards = []
	# Collect all cards that have Area2D children
	for child in get_children():
		if child is Node2D and child.get_node_or_null("Area2D"):
			cards.append(child)
	
	if cards.size() == 0:
		print("No cards found to arrange!")
		return
	
	# UNO-style configuration - single row with overlapping/tighter spacing
	var card_size = Vector2(100, 150)  # Width and height of each card
	
	# For UNO-style, we want cards to overlap slightly or be very close together
	var card_spacing = 75  # Try values between 30-60 for different overlap amounts
	
	# Calculate total width needed
	var total_width = (cards.size() - 1) * card_spacing + card_size.x
	
	# Center the row horizontally
	var start_x = screen_size.x / 2 - total_width / 2 + card_size.x / 2
	
	# Position vertically - place cards near bottom of screen
	var y_position = screen_size.y - 125  # Adjust this value to move cards up/down
	
	for i in range(cards.size()):
		# Calculate position with tight spacing (cards will overlap visually)
		var card_pos = Vector2(
			start_x + i * card_spacing,
			y_position
		)
		
		cards[i].position = card_pos
		cards[i].z_index = i + normal_z_index_base  # Stack them so later cards appear on top
		cards[i].scale = Vector2(1, 1)
		
		card_original_positions[cards[i]] = card_pos # Store position


func _process(_delta: float) -> void:
	if card_being_dragged:
		var mouse_pos = get_global_mouse_position()
		card_being_dragged.position = Vector2(
			clamp(mouse_pos.x, 0, screen_size.x),
			clamp(mouse_pos.y, 0, screen_size.y)
		)


func get_all_cards():
	var cards = []
	for child in get_children():
		if child is Node2D and child.get_node_or_null("Area2D"):
			cards.append(child)
	return cards


func _input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			var card = raycast_check_for_card()
			if card:  # Cards are always visible now
				card_being_dragged = card
				card_original_pos = card.position
				# When dragging starts, reset hover state and highlight
				if currently_hovered_card == card:
					hover_card(card, false)
				highlight_card(card, true)
		else:
			if card_being_dragged:
				card_being_dragged.position = card_original_pos
				highlight_card(card_being_dragged, false)
				card_being_dragged = null


func connect_card_signals(card):
	var area = card.get_node("Area2D")
	area.mouse_entered.connect(_on_card_mouse_entered.bind(card))
	area.mouse_exited.connect(_on_card_mouse_exited.bind(card))


func _on_card_mouse_entered(card):
	if card_being_dragged:
		return
	
	# If there was a previously hovered card, reset it
	if currently_hovered_card and currently_hovered_card != card:
		hover_card(currently_hovered_card, false)
	
	currently_hovered_card = card
	hover_card(card, true)


func _on_card_mouse_exited(card):
	if currently_hovered_card == card and not card_being_dragged:
		hover_card(card, false)
		currently_hovered_card = null


func hover_card(card, should_hover):
	if not card:
		return
	
	# Kill any existing tweens on this card
	if card.has_method("get_tree"):
		var tree = card.get_tree()
		if tree:
			var existing_tween = tree.create_tween()
			existing_tween.kill()
	
	# Get original position
	var original_pos = card_original_positions.get(card, card.position)
	
	# Calculate target position (rise up when hovered)
	var target_pos = original_pos
	if should_hover:
		target_pos.y -= hover_rise_amount
		card.z_index = 999  # Bring to front when hovered
	else:
		card.z_index = card_original_positions.keys().find(card) + normal_z_index_base  # Restore original z-index
	
	# Animate the position change
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_QUAD)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(card, "position", target_pos, 0.15)


func highlight_card(card, should_highlight):
	if not card:
		return
	
	# This is only for dragging - just change z-index
	var target_z_index = 1000 if should_highlight else card_original_positions.keys().find(card) + normal_z_index_base
	card.z_index = target_z_index


func raycast_check_for_card():
	var space_state = get_world_2d().direct_space_state
	var parameters = PhysicsPointQueryParameters2D.new()
	parameters.position = get_global_mouse_position()
	parameters.collide_with_areas = true
	parameters.collision_mask = 1 << 1
	var result = space_state.intersect_point(parameters)
	if result.size() > 0:
		return result[0].collider.get_parent()
	return null
