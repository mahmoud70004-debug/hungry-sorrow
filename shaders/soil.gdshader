shader_type spatial;
render_mode specular_schlick_ggx;
// Low-resolution soil, projected from three sides so digging needs no UVs.

uniform sampler2D grit : source_color, filter_nearest_mipmap, repeat_enable;
uniform vec3 tint : source_color = vec3(0.42, 0.4, 0.3);
uniform float scale = 0.42;
uniform float wet : hint_range(0.0, 1.0) = 0.35;
uniform bool object_space = false;

varying vec3 pos;
varying vec3 nor;

void vertex() {
	pos = object_space ? VERTEX : (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	nor = object_space ? NORMAL : normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

void fragment() {
	vec3 w = pow(abs(nor), vec3(6.0));
	w /= w.x + w.y + w.z;
	vec3 p = pos * scale;
	float g = texture(grit, p.zy).r * w.x + texture(grit, p.xz).r * w.y + texture(grit, p.xy).r * w.z;
	float big = texture(grit, p.xz * 0.23 + p.y * 0.17).r;
	ALBEDO = tint * COLOR.rgb * mix(0.45, 1.25, g) * mix(0.6, 1.25, big);
	ROUGHNESS = mix(0.95, 0.42, wet * smoothstep(0.45, 0.75, big));
	SPECULAR = 0.35;
}
