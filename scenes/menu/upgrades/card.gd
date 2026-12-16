class_name Card
extends TextureButton

# Emitted when the player picks this card
signal chosen(card: Card)

enum Rarity {COMMON, EPIC, LEGENDARY}

# Animation names in "sprite" and "hover_glow"
const ANIMATIONS := {
	Rarity.COMMON: &"common",
	Rarity.EPIC: &"epic",
	Rarity.LEGENDARY: &"legendary",
}
const FLIP_TIME := 0.12

@export var title: String = "CARD TITLE":
	set(value):
		title = value
		_refresh()
@export_multiline var text: String = "":
	set(value):
		text = value
		_refresh()
# Leave empty to keep the default picture of the scene
@export var picture: Texture2D:
	set(value):
		picture = value
		_refresh()
@export var rarity: Rarity = Rarity.COMMON:
	set(value):
		rarity = value
		_refresh()

var face_up: bool = false
var highlighted: bool = false

@onready var visual: Control = $visual
@onready var hover_glow: AnimatedSprite2D = $visual/hover_glow
@onready var picture_rect: TextureRect = $visual/picture
@onready var sprite: AnimatedSprite2D = $visual/sprite
@onready var title_label: Label = $visual/title
@onready var text_label: Label = $visual/text

func _ready() -> void:
	disabled = true # not clickable until the card is revealed
	mouse_entered.connect(_set_highlighted.bind(true))
	mouse_exited.connect(_set_highlighted.bind(false))
	focus_entered.connect(_set_highlighted.bind(true))
	focus_exited.connect(_set_highlighted.bind(false))
	pressed.connect(func(): chosen.emit(self))
	_refresh()

# Override this in a child class to give the card an effect
func apply(_target: Entity) -> void:
	pass

# Flips the card from the back to the front
func reveal() -> void:
	if face_up:
		return
	face_up = true
	var tween := create_tween()
	tween.tween_property(visual, "scale:x", 0.0, FLIP_TIME)
	tween.tween_callback(_refresh)
	tween.tween_property(visual, "scale:x", visual.scale.y, FLIP_TIME)
	tween.tween_callback(func(): disabled = false)

func _set_highlighted(value: bool) -> void:
	highlighted = value
	hover_glow.visible = face_up and highlighted

# Writes all inputs into the nodes
func _refresh() -> void:
	if not is_node_ready():
		return
	title_label.text = title
	text_label.text = text
	if picture:
		picture_rect.texture = picture
	for node in [picture_rect, title_label, text_label]:
		node.visible = face_up
	sprite.play(ANIMATIONS[rarity] if face_up else &"back")
	hover_glow.play(ANIMATIONS[rarity])
	hover_glow.visible = face_up and highlighted
