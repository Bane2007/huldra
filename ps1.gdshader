shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D albedo_tex : source_color, filter_nearest;
uniform vec4 albedo_color : source_color = vec4(0.4, 0.4, 0.45, 1.0);
uniform float resolution = 180.0; // The jitter resolution

void vertex() {
	// PS1 Vertex Jitter/Snapping
	vec4 clip_pos = PROJECTION_MATRIX * VIEW_MATRIX * MODEL_MATRIX * vec4(VERTEX, 1.0);
	vec3 clip_pos_xyz = clip_pos.xyz / clip_pos.w;
	
	// Snap vertices to a grid based on screen resolution
	clip_pos_xyz.xy = floor(clip_pos_xyz.xy * resolution) / resolution;
	
	POSITION = vec4(clip_pos_xyz * clip_pos.w, clip_pos.w);
}

void fragment() {
	// Simple affine texture mapping (no perspective correction) 
	// Godot does perspective correction by default, but keeping filter_nearest gives us the chunky pixels
	vec4 tex_color = texture(albedo_tex, UV * 4.0); // Scale UVs to tile the texture
	ALBEDO = tex_color.rgb * albedo_color.rgb;
}
