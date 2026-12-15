shader_type spatial;

render_mode cull_disabled;

varying vec4 vertex_color;

uniform sampler2D sprite_texture : filter_nearest;
uniform vec4 emission_color_mask: source_color = vec4(0,0,0,1);
uniform vec4 color_to_emit: source_color = vec4(0,0,0,1);
uniform float emission_strengh = 0;
uniform float alpha : hint_range(0.0, 1.0) = 1.;

void vertex() {
    vertex_color = COLOR;
}

void fragment() {
	vec4 tex = texture(sprite_texture, UV);
	// Called for every pixel the material is visible on.
	ALBEDO = tex.rgb * vertex_color.rgb;
	ALPHA = tex.a * vertex_color.a * alpha;
	
	float diff = distance(tex.rgb, emission_color_mask.rgb);
	float mask = diff < 0.25 ? 1.0 : 0.0;
	
	
	EMISSION = color_to_emit.rgb * emission_strengh * mask;
}

//void light() {
//	// Called for every pixel for every light affecting the material.
//	// Uncomment to replace the default light processing function with this one.
//}
