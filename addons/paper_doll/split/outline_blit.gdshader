shader_type texture_blit;

const vec4 ZERO = vec4(0);
uniform vec2 region_ul;
uniform vec2 region_lr;
uniform vec2 img_size;
uniform vec4 outline_mapped_color: source_color;
uniform vec4 hard_outline_overlay_color: source_color;
uniform sampler2D TEXTURE_INFILL: hint_blit_source0;
uniform sampler2D TEXTURE_HARD_OUTLINE: hint_blit_source1;
uniform sampler2D TEXTURE_SOFT_OUTLINE: hint_blit_source2;
uniform sampler2D PREVIOUS: hint_blit_source3;

vec2 region_uv(vec2 fragcoord) {
	return (region_ul + fragcoord) / img_size;
}

void blit() {
	vec2 ruv = region_uv(FRAGCOORD.xy);
	vec4 infill_px = texture(TEXTURE_INFILL, ruv);
	vec4 hard_outline_px = texture(TEXTURE_HARD_OUTLINE, ruv);
	vec4 soft_outline_px = texture(TEXTURE_SOFT_OUTLINE, ruv);
	vec4 previous = texture(PREVIOUS, UV);
	bool already_written = previous.a > 0. && previous != outline_mapped_color;
	if (hard_outline_px.a > 0.) {
		if (already_written) {
			COLOR0 = hard_outline_overlay_color;
		} else {
			COLOR0 = outline_mapped_color;
		}
	} else if (soft_outline_px.a > 0. && !already_written) {
		COLOR0 = outline_mapped_color;
	} else if (infill_px.a > 0.) {
		COLOR0 = infill_px;
	} else {
		COLOR0 = previous;
	}
}
