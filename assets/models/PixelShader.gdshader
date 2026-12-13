shader_type spatial;
render_mode depth_draw_always; 

uniform sampler2D Texture:source_color,filter_nearest;
uniform float pixel_count = 64.0;
uniform vec3 tint:source_color = vec3(1.0,0.0,0.0); 
void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	vec2 pixelUV = (floor(UV*pixel_count)+0.5)/pixel_count;
	vec3 tex = textureLod(Texture,pixelUV,0.0).rgb;
	float brightness = dot(tex,vec3(0.299,0.587,0.114));
	
	float mask = step(0.2, brightness);
	vec3 colorTex = mix(tex,tex*tint,mask);
	
	
	ALBEDO = colorTex;
	ALPHA=1.0;
	// Called for every pixel the material is visible on.
}
