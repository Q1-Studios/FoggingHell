shader_type spatial;
render_mode unshaded, blend_mix, depth_test_disabled,depth_draw_never;


uniform vec4 Tint:source_color = vec4(1.0,1.0,0.0,1.0);

void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	// Called for every pixel the material is visible on.
	ALBEDO = Tint.rgb; 
	ALPHA = Tint.a; 
}

//void light() {
//	// Called for every pixel for every light affecting the material.
//	// Uncomment to replace the default light processing function with this one.
//}
