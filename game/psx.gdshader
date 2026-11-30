shader_type spatial;
render_mode diffuse_lambert, specular_disabled, cull_disabled;

// PS1-style material: vertex snapping, flat colour, world-space grime, alpha scissor.
uniform sampler2D tex : source_color, filter_nearest, hint_default_white;
uniform vec4 color : source_color = vec4(1.0);
uniform vec3 emission : source_color = vec3(0.0);
uniform float snap = 160.0;
uniform float grime = 0.18;

varying vec3 wpos;

float hash(vec3 p) { return fract(sin(dot(floor(p), vec3(12.9898, 78.233, 37.719))) * 43758.5453); }

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec4 p = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	p.xy = floor(p.xy / p.w * snap) / snap * p.w;
	POSITION = p;
}

void fragment() {
	vec4 t = texture(tex, UV);
	float g = hash(wpos * 6.0) * 0.5 + hash(wpos * 1.7) * 0.5;
	ALBEDO = t.rgb * color.rgb * (1.0 - grime + 2.0 * grime * g);
	EMISSION = emission * t.rgb;
	ALPHA = t.a * color.a;
	ALPHA_SCISSOR_THRESHOLD = 0.5;
}
