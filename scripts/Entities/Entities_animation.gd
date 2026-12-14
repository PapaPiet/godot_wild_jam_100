@abstract class_name Entities_animation
extends Node

# Sprite valiables
var parts: Dictionary [String, AnimatedSprite2D]
var facing: String = "right"
var current_anim: String = ""
var base_x: Dictionary
var base_offset_x: Dictionary

func play_all(anim: String) -> void:
	if anim == current_anim:
		return
	current_anim = anim
	for p in parts.values():
		p.play(anim) # everything starts at frame 0 (sync)

func mirror_parts() -> void:
	var _sign := 1.0 if facing == "right" else -1.0
	for p in parts.values():
		p.position.x = base_x[p] * _sign
		p.offset.x = base_offset_x[p] * _sign

# Sprite mirror on change 
func on_facing_changed(new_facing: String) -> void:
	facing = new_facing
	mirror_parts()

func setup(parts: Dictionary [String, AnimatedSprite2D]) -> void:
	self.parts = parts
	# Saves the start position, so that mirror_parts can use it
	for p in parts.values():
		base_x[p] = p.position.x
		base_offset_x[p] = p.offset.x

func update_animation(state: String) -> void:
	play_all(state + "_" + facing)
