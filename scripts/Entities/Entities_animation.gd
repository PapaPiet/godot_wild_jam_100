@abstract class_name Entities_animation

func play_all(anim: String, current_anim: String, parts: Dictionary) -> void:
	if anim == current_anim:
		return
	current_anim = anim
	for p in parts.values():
		p.play(anim) # everything starts at frame 0 (sync)

func mirror_parts(parts: Dictionary, facing: String, base_x: Dictionary, base_offset_x: Dictionary) -> void:
	var _sign := 1.0 if facing == "right" else -1.0
	for p in parts.values():
		p.position.x = base_x[p] * _sign
		p.offset.x = base_offset_x[p] * _sign
