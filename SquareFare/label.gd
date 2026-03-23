extends Node2D
# label.gd

@export var sprite: Texture2D : set = set_sprite
@export var snap_offset := Vector2(0, -30)

# Signals – card dropped exactly on this label
signal card_dropped_on_label(card: Node2D, label: Node2D)
signal card_removed_from_label(card: Node2D, label: Node2D)

# Optional: if you want to notify when drag is hovering (visual feedback)
signal card_entered_while_dragging(card: Node2D)
signal card_exited_while_dragging(card: Node2D)
var hovered_label: Node2D = null

var current_card: Node2D = null
var hovered: bool = false

func _ready() -> void:
	add_to_group("labels")  # ← REQUIRED for manager to find us
	update_collision_to_match_sprite()
	var area = $Area2D
	if area:
		area.monitoring = true
		area.monitorable = true
		area.mouse_entered.connect(_on_mouse_entered)
		area.mouse_exited.connect(_on_mouse_exited)



func update_collision_to_match_sprite() -> void:
	if not sprite or not $Sprite2D:
		return
	var tex_size: Vector2 = sprite.get_size()
	var sprite_scale: Vector2 = $Sprite2D.scale.abs()
	var rect = $Area2D/CollisionShape2D.shape as RectangleShape2D
	if rect:
		rect.extents = (tex_size * sprite_scale) / 2.0
		$Area2D/CollisionShape2D.position = Vector2.ZERO
	else:
		push_warning("CollisionShape2D is not a RectangleShape2D!")

func set_sprite(new_sprite: Texture2D) -> void:
	sprite = new_sprite
	var sprite_node = $Sprite2D
	if sprite_node:
		sprite_node.texture = sprite

func _on_mouse_entered() -> void:
	hovered = true
	modulate = Color(1.3, 1.3, 1.6)
	# Optional: check if something is being dragged (for preview/highlight)
	# You could get the global drag reference if you expose it

func _on_mouse_exited() -> void:
	hovered = false
	modulate = Color(1, 1, 1)

func try_drop_card(card: Node2D) -> bool:
	if current_card and current_card != card:
		return false  # one card per label (remove if stacking allowed)
	
	# Snap card to this label
	card.global_position = global_position + snap_offset
	
	# Optional: reparent under label (uncomment if you want hierarchy)
	# if card.get_parent() != self:
	#     if card.get_parent():
	#         card.get_parent().remove_child(card)
	#     add_child(card)
	#     card.position = snap_offset
	
	# Handle previous card if replacing
	if current_card and current_card != card:
		card_removed_from_label.emit(current_card, self)
		# Optional: reset old card visuals, z_index, etc.
	
	current_card = card
	card_dropped_on_label.emit(card, self)
	modulate = Color(1.2, 1.2, 1.4)  # success tint
	
	return true

# Add this method
func set_hovered(state: bool) -> void:
	hovered = state
	if current_card:                             # ← if something is already placed here
		modulate = Color(1.2, 1.2, 1.4)          # keep success tint even when mouse leaves
	else:
		if state:
			modulate = Color(1.3, 1.3, 1.6)
		else:
			modulate = Color(1, 1, 1)
