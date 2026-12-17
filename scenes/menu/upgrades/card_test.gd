extends Control

const CARD := preload("res://scenes/menu/upgrades/card.tscn")

# Array for all different upgrade types
@export var all_upgrades: Array[UpgradeData] = []
@export var player: Entity

@onready var row: HBoxContainer = $row


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()

# Initializes upgrade overlay, shuffles the array and
# chooses the first three upgrades
func show_upgrades() -> void:
	for child in row.get_children():
		child.queue_free()

	var pool := all_upgrades.duplicate()
	pool.shuffle()
	
	for data in pool.slice(0, min(3, pool.size())):
		var card = CARD.instantiate()
		card.setup(data)
		card.chosen.connect(_on_card_chosen)
		row.add_child(card)

# Show the upgrade screen and pause game
	show()
	get_tree().paused = true

	await get_tree().create_timer(0.5, true).timeout
	for card: Card in row.get_children():
		card.reveal()

func _on_card_chosen(card: Card) -> void:
	print("Gewählt: ", card.title)
	if player != null:
		card.apply(player)
	# Hides upgrade menu again after the player chose an upgrade
	hide()
	get_tree().paused = false
