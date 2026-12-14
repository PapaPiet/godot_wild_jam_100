shader_type canvas_item;

// Raised level with edges and slopes. Tile only marks floor/wall/edge per pixel;
// colors come from large seamless textures sampled at world position.

uniform sampler2D top_tex : source_color, filter_nearest, repeat_enable;  // level floor
uniform sampler2D wall_tex : source_color, filter_nearest, repeat_enable; // wall texture
uniform sampler2D noise_tex : filter_nearest, repeat_enable;              // edge noise
uniform float step_px = 32.0;        // px per height step, match tile (walls: 180)
uniform float height = 32.0;         // level offset above ground: 32 per step (walls: 180 + 32 per step)
uniform float lip = 1.0;             // max rows top overhangs front edge
uniform float brighten = 0.003;      // brightness gain per px height
uniform float slope_light = 0.75;    // slope shading strength (0 off, 1 full)
uniform vec3 shadow : source_color = vec3(0.74, 0.81, 0.95);        // darkest slope tint
uniform vec4 outline : source_color = vec4(0.16, 0.18, 0.27, 0.4);  // top edge outline
uniform float edge_bright = 1.1;     // top row at back edge brighter
varying vec2 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

vec3 floor_at(float z) {
	// floor below this pixel at height z
	return texture(top_tex, (world + vec2(0.0, z)) / vec2(textureSize(top_tex, 0))).rgb * (1.0 + brighten * min(z, 64.0));
}

vec3 slope_shade(vec3 c, float l) {
	// slopes: sunward brighter, away cooler and darker
	l = mix(1.0, l, slope_light);
	if (l >= 1.0) return c * l;
	return c * mix(shadow, vec3(1.0), clamp((l - 0.5) / 0.5, 0.0, 1.0));
}

float jag(float x, float line, float max_rows) {
	// 0..max_rows rows, smooth along edge, steps >= 4 px
	vec2 p = vec2(floor(x / 4.0) * 3.0, line * 0.7);
	float n = texture(noise_tex, (p * 2.0 + 1.0) / vec2(textureSize(noise_tex, 0))).r;
	return clamp(round((n - 0.5) * 2.6 * max_rows + 0.5 * max_rows), 0.0, max_rows);
}

void fragment() {
	vec4 code = texture(TEXTURE, UV);
	if (code.a < 0.5) discard;
	float r = round(code.r * 255.0);
	vec2 a = floor(world / 2.0);
	vec3 color;
	float alpha = 1.0;
	if (r > 64.0 && r < 192.0) {
		color = slope_shade(floor_at(height - step_px + step_px * code.g), code.b * 1.5);
	} else if (r > 191.0) {
		float k = round(code.b * 255.0) - 64.0;
		if (k < -1.5) discard;
		if (k < -0.5) {
			color = outline.rgb;
			alpha = outline.a;
		} else {
			color = floor_at(height);
			if (k < 0.5) color *= edge_bright;
		}
	} else {
		float d = round(code.g * 255.0) - 64.0;
		float rest = 255.0 - round(code.a * 255.0);
		vec2 w = vec2(a.x, d - height / 2.0);
		color = texture(wall_tex, (w * 2.0 + 1.0) / vec2(textureSize(wall_tex, 0))).rgb * code.b;
		if (rest < step_px / 2.0 - 0.5) {
			float ev = jag(a.x, a.y - d, lip);
			color *= 1.0 - 0.1 * d / (step_px / 2.0);
			if (d < ev) color = floor_at(height);
			else if (d - ev < 0.5) color = floor_at(height) * 0.82;
			else if (d - ev < 1.5) color *= 0.8;
			if (rest < 0.5) color *= 0.66;
		}
	}
	COLOR = vec4(color, alpha);
}
