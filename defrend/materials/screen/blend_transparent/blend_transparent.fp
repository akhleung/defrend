#version 420

in vec2 var_texcoord0;

uniform sampler2D color_sampler;
uniform sampler2D g_albedo;

uniform ssao_blur_depth_only_fp {
	vec4 delta;
};

layout(location = 0) out vec4 frag_out;

ivec2 frag_xy		= ivec2(gl_FragCoord.xy);
vec3  frag_color	= texelFetch(color_sampler, frag_xy, 0).rgb;
float frag_alpha	= texelFetch(g_albedo, frag_xy, 0).a;
float total_weight	= 1.0;

void blend_neighbor(ivec2 samp_xy) {
	vec3  samp_color	= texelFetch(color_sampler, samp_xy, 0).rgb;
	float samp_alpha	= texelFetch(g_albedo, samp_xy, 0).a;

	// keep it simple for now -- blend a fragment with its neighbor as long as they aren't both opaque
	float samp_weight	= float(frag_alpha < 1.0 || samp_alpha < 1.0);

	frag_color		+= samp_color * samp_weight;
	total_weight	+= samp_weight;
}

void main() {
	ivec2 d = ivec2(delta.xy);

	blend_neighbor(frag_xy - d);
	blend_neighbor(frag_xy + d);

	frag_color /= total_weight;
	frag_out = vec4(frag_color, frag_alpha);
}
