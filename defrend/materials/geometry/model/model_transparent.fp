#version 420 core
#extension GL_ARB_shading_language_include : require

#include "/defrend/include/lighting_functions.glsl"

in vec3 var_frag_pos;
in vec2 var_texcoord0;
in mat3 var_tbn;
in flat float var_hash_factor;
in flat float var_depth;

uniform sampler2D albedo_map;
uniform sampler2D normal_map;
uniform sampler2D spec_glow_map;

uniform model_transparent_fp {
	vec4 tint;
};

layout(location = 0) out vec4 albedo_out;
layout(location = 1) out vec4 normal_out;
layout(location = 2) out vec4 orm_out;
layout(location = 3) out vec4 emissive_out;

float ign(vec2 pos) {
    // http://www.iryoku.com/next-generation-post-processing-in-call-of-duty-advanced-warfare
    const vec3 magic = vec3(0.06711056, 0.00583715, 52.9829189);
    return fract(magic.z * fract(dot(pos, magic.xy)));
}

vec3 perturb_normal() {
	return normalize(var_tbn * (texture(normal_map, var_texcoord0).xyz * 2.0 - 1.0));
}

void main() {
	float threshold = ign(gl_FragCoord.xy + hash22(vec2(var_depth * var_hash_factor)));
	vec4 albedo		= texture(albedo_map, var_texcoord0) * tint;
	if (albedo.a < threshold) discard;
	vec4 spec_glow	= texture(spec_glow_map, var_texcoord0);
	albedo_out		= albedo;
	normal_out		= vec4(perturb_normal() * 0.5 + 0.5, 1.0);
	orm_out			= vec4(0, 1.0 - spec_glow.r, 0, 1.0);
	emissive_out	= vec4(albedo.rgb * spec_glow.g, 1.0);

	#ifdef EDITOR
	if (albedo.a == 0) discard; // make sure alpha masking works in the editor
	#endif
}
