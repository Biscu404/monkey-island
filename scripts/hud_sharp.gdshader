shader_type canvas_item;
// The HUD is drawn at T.UI_SCALE, so a painted pixel is not a whole number of screen pixels. Plain nearest
// sampling would make some strokes thicker than others. This keeps each painted pixel a solid block and
// blends only the one screen pixel where two meet. It needs linear filtering on the node.

varying vec4 tint;

void vertex() {
	tint = COLOR;
}

void fragment() {
	vec2 at = UV / TEXTURE_PIXEL_SIZE;
	vec2 seam = floor(at + 0.5);
	vec2 step_size = max(fwidth(at), vec2(0.0001));
	at = seam + clamp((at - seam) / step_size, -0.5, 0.5);
	COLOR = texture(TEXTURE, at * TEXTURE_PIXEL_SIZE) * tint;
}
