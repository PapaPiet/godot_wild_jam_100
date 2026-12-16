extends Control

# Test scene for the upgrade cards, start it with F6

const CARD := preload("res://scenes/menu/upgrades/card.tscn")

@onready var row: HBoxContainer = $row

func _ready() -> void:
	_add_card("Schnellfeuer", "Du schießt 20 % schneller.", Card.Rarity.COMMON)
	_add_card("Panzerung", "+25 Leben", Card.Rarity.EPIC)
	_add_card("Magazin", "+6 Schuss pro Magazin.", Card.Rarity.LEGENDARY)

	await get_tree().create_timer(1.0).timeout
	for card: Card in row.get_children():
		card.reveal()

func _add_card(title: String, text: String, rarity: Card.Rarity) -> void:
	var card: Card = CARD.instantiate()
	card.title = title
	card.text = text
	card.rarity = rarity
	card.chosen.connect(_on_card_chosen)
	row.add_child(card)

func _on_card_chosen(card: Card) -> void:
	print("Gewählt: ", card.title)
