shader_type texture_blit;

const vec4 ZERO = vec4(0);
uniform vec4 hard_outline_color: source_color;
uniform vec4 soft_outline_color: source_color;
uniform vec4 outline_mapped_color: source_color;
uniform vec4 hard_outline_overlay_color: source_color;
uniform sampler2D SOURCE: hint_blit_source0;

bool approx_eq(vec4 a, vec4 b) {
	vec4 delta = abs(a - b);
	return delta.x < 0.000001 && delta.y < 0.000001 && delta.z < 0.000001 && delta.w < 0.000001;
}

void blit() {
	vec4 pixel = texture(SOURCE, UV);
	if (approx_eq(pixel, hard_outline_color)) {
		COLOR0 = ZERO;
		COLOR1 = outline_mapped_color;
		COLOR2 = ZERO;
	} else if (approx_eq(pixel, soft_outline_color)) {
		COLOR0 = ZERO;
		COLOR1 = ZERO;
		COLOR2 = outline_mapped_color;
	} else {
		COLOR0 = pixel;
		COLOR1 = ZERO;
		COLOR2 = ZERO;
	}
}
