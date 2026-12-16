shader_type canvas_item;

// Ground from a large texture: the tile gives only the mask (alpha),
// the color comes from ground_tex at world position. noise_tex makes the noise_tex waviness.
uniform sampler2D ground_tex : source_color, filter_nearest, repeat_enable;
uniform sampler2D noise_tex : filter_nearest, repeat_enable;
uniform float softness = 0.12;
uniform float waviness = 0.5;
uniform float steps = 4.0;
uniform float height = 0.0;
uniform float brighten = 0.003;
varying vec2 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy + vec2(0.0, height);
}

void fragment() {
	float f = texture(TEXTURE, UV).a;
	float n = texture(noise_tex, world / vec2(textureSize(noise_tex, 0))).r;
	float a = smoothstep(0.5 - softness, 0.5 + softness, f + waviness * (n - 0.5));
	a = round(a * steps) / steps;
	vec3 color = texture(ground_tex, world / vec2(textureSize(ground_tex, 0))).rgb;
	COLOR = vec4(color * (1.0 + brighten * min(height, 64.0)), f > 0.001 ? a : 0.0);
}
