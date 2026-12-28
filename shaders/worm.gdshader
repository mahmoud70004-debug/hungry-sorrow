shader_type spatial;
// A body that never stops swallowing its way through the soil.

uniform vec3 tint : source_color = vec3(0.62, 0.56, 0.44);

varying float along;

void vertex() {
	along = VERTEX.x;
	float pulse = sin(VERTEX.x * 5.0 - TIME * 1.7);
	VERTEX.yz *= 1.0 + 0.1 * pulse;
	VERTEX.z += sin(VERTEX.x * 2.2 - TIME * 0.6) * 0.16;
	VERTEX.y += max(sin(VERTEX.x * 1.6 - TIME * 0.45), 0.0) * 0.14;
	VERTEX.x += sin(TIME * 0.45) * 0.12;
}

void fragment() {
	float ring = smoothstep(0.1, 0.4, abs(fract(along * 9.0) - 0.5) * 2.0);
	ALBEDO = tint * mix(0.68, 1.0, ring);
	ROUGHNESS = 0.3;
	SPECULAR = 0.6;
}
