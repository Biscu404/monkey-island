shader_type canvas_item;
render_mode blend_mul, unshaded;
// The night over the world (scripts/night.gd). The world is multiplied with a colour that goes from
// near_color round your survivor to edge_color further away; lights cut warm holes in it. Positions are
// world units, so a wide screen sees no further. Steps and dither are on the 2-unit art pixel, as in
// canopy.gdshader.

uniform vec2 centre = vec2(0.0);
uniform vec4 near_color : source_color = vec4(1.0);
uniform vec4 edge_color : source_color = vec4(1.0);
uniform float near_r = 70.0;
uniform float edge_r = 400.0;
uniform float steps = 12.0;
uniform vec4 light_color : source_color = vec4(1.0);
uniform float light_steps = 5.0;
uniform vec4 lights[24];            // x, y, radius, strength
uniform int light_count = 0;

varying vec2 world;

const float BAYER[16] = float[16](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	vec2 px = floor(world / 2.0);
	vec2 p = px * 2.0 + 1.0;
	ivec2 ip = ivec2(px);
	float b = (BAYER[(ip.y & 3) * 4 + (ip.x & 3)] + 0.5) / 16.0;
	float t = smoothstep(near_r, edge_r, length(p - centre));
	t = clamp(floor(t * steps + b) / steps, 0.0, 1.0);
	vec3 col = mix(near_color.rgb, edge_color.rgb, t);
	float lit = 0.0;                // the strongest light here; they never add up
	for (int i = 0; i < light_count; i++) {
		float d = length(p - lights[i].xy);
		if (d >= lights[i].z) continue;
		float l = clamp((lights[i].z - d) / (lights[i].z * 0.55), 0.0, 1.0);
		l = clamp(floor(l * light_steps + b) / light_steps, 0.0, 1.0);
		lit = max(lit, l * lights[i].w);
	}
	col = mix(col, max(col, light_color.rgb), lit);
	COLOR = vec4(col, 1.0);
}
