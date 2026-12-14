shader_type canvas_item;

// Ground out of an better texture,
uniform sampler2D _texture : source_color, filter_nearest, repeat_enable;
uniform sampler2D edge : filter_nearest, repeat_enable;
uniform float soft = 0.12;
uniform float wavy = 0.5;
uniform float steps = 4.0;
uniform float heigt = 0.0;
uniform float bright = 0.003;
varying vec2 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy + vec2(0.0, heigt);
}

void fragment() {
	float f = texture(TEXTURE, UV).a;
	float n = texture(edge, world / vec2(textureSize(edge, 0))).r;
	float a = smoothstep(0.5 - soft, 0.5 + soft, f + wavy * (n - 0.5));
	a = round(a * steps) / steps;
	vec3 farbe = texture(_texture, world / vec2(textureSize(_texture, 0))).rgb;
	COLOR = vec4(farbe * (1.0 + bright * min(heigt, 64.0)), f > 0.001 ? a : 0.0);
}
