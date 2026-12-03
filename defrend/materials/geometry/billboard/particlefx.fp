#version 420 core
#extension GL_ARB_shading_language_include : require

#include "/defrend/include/lighting_functions.glsl"

in vec3 var_frag_pos;
in vec2 var_texcoord0;
in mat3 var_tbn;
in flat float var_hash_factor;
in flat float var_depth;

uniform sampler2D albedo_map;

uniform model_transparent_fp {
	vec4 tint;
	vec4 emissive;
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

void main() {
	float threshold = ign(gl_FragCoord.xy + hash22(vec2(var_depth * var_hash_factor)));
	vec4 albedo		= texture(albedo_map, var_texcoord0) * tint;
	if (albedo.a < threshold) discard;
	albedo_out		= albedo;
	normal_out		= vec4(var_tbn[2] * 0.5 + 0.5, 1.0);
	orm_out			= vec4(0, 1.0, 0, 1.0);
	emissive_out	= emissive;
}
