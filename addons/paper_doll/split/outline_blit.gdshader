shader_type texture_blit;

const vec4 ZERO = vec4(0);
uniform vec2 region_ul;
uniform vec2 draw_ul;
uniform vec2 img_size;
uniform vec4 hard_outline_color: source_color;
uniform vec4 soft_outline_color: source_color;
uniform vec4 outline_mapped_color: source_color;
uniform vec4 hard_outline_overlay_color: source_color;
uniform sampler2D ROOT_TEXTURE: hint_blit_source0;
uniform sampler2D PREVIOUS: hint_blit_source1;

vec2 region_uv(vec2 fragcoord) {
	return (region_ul + fragcoord - draw_ul) / img_size;
}

vec2 prev_uv(vec2 fragcoord) {
	return fragcoord / img_size;
}

void blit() {
	vec4 root_px = texture(ROOT_TEXTURE, region_uv(FRAGCOORD.xy));
	vec4 previous = texture(PREVIOUS, prev_uv(FRAGCOORD.xy));
	bool already_written = previous.a > 0. && previous != outline_mapped_color;
	if (root_px == hard_outline_color) {
		if (already_written) {
			COLOR0 = hard_outline_overlay_color;
		} else {
			COLOR0 = outline_mapped_color;
		}
	} else if (root_px == soft_outline_color) {
		if (!already_written) {
			COLOR0 = outline_mapped_color;
		} else {
			COLOR0 = previous;
		}
	} else if (root_px.a > 0.) {
		COLOR0 = root_px;
	} else {
		COLOR0 = previous;
	}
}
