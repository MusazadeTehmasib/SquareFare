extends Node2D
# card .gd

# ─── EASY TWEAKS ─────────────────────────────────────────────────────────────
@export_group("Card Appearance")
@export var sprite: Texture2D : set = set_sprite # Card face texture
@export var card_base_scale: float = 1.0 # Initial size multiplier
@export_group("Dragging")
@export var clamp_to_screen: bool = true # Keep card inside window
@export var drag_layer_mask: int = 2 # Physics layer for picking (adjust to match your Area2D layer)

# ─── Internal state ──────────────────────────────────────────────────────────
var screen_size: Vector2
var card_being_dragged: Node2D = null
var card_original_pos: Vector2

# Optional signals (you can connect from box manager or elsewhere)
signal card_placed(card: Node2D, box: Node2D, box_name: String)
signal card_removed(card: Node2D, box: Node2D, box_name: String)

func _ready() -> void:
	screen_size = get_viewport_rect().size
	# Apply exported sprite texture right away
	if sprite and has_node("Sprite2D"):
		$Sprite2D.texture = sprite
	# Setup all child cards
	for child in get_children():
		if is_card(child):
			setup_card(child)

func is_card(node: Node) -> bool:
	return node is Node2D and node.has_node("Area2D")

func setup_card(card: Node2D) -> void:
	# Apply base scale
	var initial_scale = Vector2(card_base_scale, card_base_scale)
	card.scale = initial_scale
	card.add_to_group("cards")  # optional but useful
	# Ensure Area2D settings
	var area = card.get_node("Area2D")
	if area:
		area.monitoring = true
		area.monitorable = true
		area.input_pickable = true  # just in case
		# Connect hover signals (only for mouse enter/exit detection if needed later)
		area.mouse_entered.connect(_on_card_mouse_entered.bind(card))
		area.mouse_exited.connect(_on_card_mouse_exited.bind(card))

func set_sprite(new_sprite: Texture2D) -> void:
	sprite = new_sprite
	if has_node("Sprite2D"):
		$Sprite2D.texture = new_sprite

# ─── Simple input handling ───────────────────────────────────────────────────
func _input(event: InputEvent) -> void:
	if not event is InputEventMouseButton:
		return
	if event.button_index != MOUSE_BUTTON_LEFT:
		return
	
	if event.pressed:
		var card = raycast_check_for_card()
		if card:
			start_drag(card)
	else:  # released
		if card_being_dragged:
			stop_drag()

func start_drag(card: Node2D) -> void:
	card_being_dragged = card
	card_original_pos = card.global_position   # better to use global
	card.z_index = 10 # simple lift above others

func stop_drag() -> void:
	if not card_being_dragged:
		return
	
	# Wait one physics-ish frame so overlaps are up-to-date
	await get_tree().process_frame
	
	var target_label = try_find_drop_target(card_being_dragged)
	
	if target_label:
		# Success: let the label handle snapping & logic
		var success = target_label.try_drop_card(card_being_dragged)
		if success:
			card_placed.emit(card_being_dragged, target_label, target_label.name)
	else:
		# Fail: snap back
		card_being_dragged.global_position = card_original_pos
	
	card_being_dragged.z_index = 0
	card_being_dragged = null

func try_find_drop_target(card: Node2D) -> Node2D:
	var area = card.get_node("Area2D")
	if not area:
		return null
	
	var overlaps = area.get_overlapping_areas()
	for overlap_area in overlaps:
		var parent = overlap_area.get_parent()
		if parent and parent.is_in_group("labels"):
			return parent  # return first matching label
	
	return null

func _process(_delta: float) -> void:
	if not card_being_dragged:                      # ← early return if nothing dragged
		return

	var mouse_pos = get_global_mouse_position()
	if clamp_to_screen:
		mouse_pos.x = clamp(mouse_pos.x, 0, screen_size.x)
		mouse_pos.y = clamp(mouse_pos.y, 0, screen_size.y)
	card_being_dragged.global_position = mouse_pos

	# Hover detection only while actually dragging
	# ... (keep your point-query code to update hovered_label)

# ─── Hover callbacks (placeholders – no visual change) ───────────────────────
func _on_card_mouse_entered(_card: Node2D) -> void:
	pass # no hover effect

func _on_card_mouse_exited(_card: Node2D) -> void:
	pass # no hover effect

# ─── Mouse picking ───────────────────────────────────────────────────────────
func raycast_check_for_card():
	var space_state = get_world_2d().direct_space_state
	var parameters = PhysicsPointQueryParameters2D.new()
	parameters.position = get_global_mouse_position()
	parameters.collide_with_areas = true
	parameters.collision_mask = 1 << (drag_layer_mask - 1)  # e.g. if drag_layer_mask=2 → bit 1
	
	var result = space_state.intersect_point(parameters)
	if result.size() > 0:
		var collider = result[0].collider
		var detected = collider.get_parent()
		print("Detected card: ", detected.name, " (layer check: ", collider.collision_layer, ")")
		return detected
	
	print("No card detected at ", get_global_mouse_position())
	return null

# ─── Optional helpers ────────────────────────────────────────────────────────
func add_card(card_scene: PackedScene, position: Vector2 = Vector2.ZERO) -> Node2D:
	var card = card_scene.instantiate() as Node2D
	if card:
		card.position = position
		add_child(card)
		setup_card(card)
	return card

# Placeholder – you can call this from box manager if needed
func _check_cards_on_boxes() -> void:
	pass
