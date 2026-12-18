class_name UpgradeData
extends Resource


enum StatType {
	HEALTH,
	BULLET_SPEED,
	MOVEMENT_SPEED
}

@export var title: String = "CARD TITLE"
@export_multiline var text: String = ""
@export var picture: Texture2D
@export var rarity: Card.Rarity = Card.Rarity.COMMON
@export var stat_type: StatType = StatType.HEALTH
@export var value: float = 10.0
