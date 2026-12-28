shader_type canvas_item;
// The whole picture is one sick olive colour, crushed blacks and crawling grain.

uniform float dread : hint_range(0.0, 1.0) = 0.0;
uniform float lift = 1.0;

float hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

void fragment() {
	vec2 grid = floor(UV / TEXTURE_PIXEL_SIZE);
	float frame = floor(TIME * 14.0);
	float noise = hash(grid + mod(frame, 97.0) * vec2(17.0, 59.0)) - 0.5;
	float lum = dot(texture(TEXTURE, UV).rgb, vec3(0.35, 0.5, 0.15)) * lift;
	vec2 c = UV - 0.5;
	lum *= 1.0 - dot(c, c) * mix(1.15, 2.6, dread);
	lum = max(lum - 0.012, 0.0);
	lum += noise * (0.022 + 0.16 * lum);
	lum = floor(max(lum, 0.0) * 40.0 + hash(grid) * 0.8) / 40.0;
	vec3 col = mix(vec3(0.0), vec3(0.24, 0.27, 0.035), smoothstep(0.0, 0.42, lum));
	col = mix(col, vec3(0.74, 0.75, 0.38), smoothstep(0.35, 1.0, lum));
	COLOR = vec4(col, 1.0);
}
