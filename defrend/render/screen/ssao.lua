local render_targets	= require("defrend.render.resources.render_targets")
local render_state		= require("defrend.render.render_state")
local predicates		= require("defrend.render.resources.predicates")
local settings			= require("defrend.render.settings").ssao

local M = {}

local g_buffer
local options = {}
local h_options = {}
local v_options = {}

function M.init()
	---@class SSAO_Constants
	---@field params1 vector4
	---@field params2 vector4
	---@field params3 vector4
	---@field frustum_corner vector4
	---@field frustum_terms vector4
	options.constants = render.constant_buffer() --[[@as SSAO_Constants]]

	g_buffer = render_targets.get_g_buffer()

	local ssao_params1	= vmath.vector4()
	ssao_params1.x = settings.samples
	ssao_params1.y = settings.intensity
	ssao_params1.z = settings.bias_angle
	ssao_params1.w = settings.bias_dist

	local ssao_params2	= vmath.vector4()
	ssao_params2.x = settings.min_distance
	ssao_params2.y = settings.max_distance
	ssao_params2.z = settings.attenuation
	ssao_params2.w = settings.radius

	local ssao_params3	= vmath.vector4()
	ssao_params3.x = settings.granularity
	ssao_params3.y = settings.hash_factor

	options.constants.params1 = ssao_params1
	options.constants.params2 = ssao_params2
	options.constants.params3 = ssao_params3

	---@class SSAO_Blur_Constants
	---@field params vector4
	---@field frustum_terms vector4
	---@field delta vector4

	local ssao_blur_params = vmath.vector4()
	ssao_blur_params.x = settings.blur_radius
	ssao_blur_params.y = settings.blur_depth_threshold
	ssao_blur_params.z = settings.blur_normal_threshold

	h_options.constants = render.constant_buffer() --[[@as SSAO_Blur_Constants]]
	h_options.constants.params = ssao_blur_params
	h_options.constants.delta = vmath.vector4(1, 0, 0, 0)

	v_options.constants = render.constant_buffer() --[[@as SSAO_Blur_Constants]]
	v_options.constants.params = ssao_blur_params
	v_options.constants.delta = vmath.vector4(0, 1, 0, 0)
end

function M.update()
	render.enable_material("ssao_material")
	render.enable_texture("depth_buffer", g_buffer, render_targets.G_BUFFER_DEPTH)
	render.enable_texture("normal_sampler", g_buffer, render_targets.G_BUFFER_NORMAL)
	options.constants.frustum_corner = render_state.frustum_corner
	options.constants.frustum_terms = render_state.frustum_terms
	render.draw(predicates.screen, options)
	render.disable_texture("depth_buffer")
	render.disable_texture("normal_sampler")

	if settings.blur then
		render_targets.ping_pong()
		render.set_render_target(render_targets.get_post_target())
		local compare_normals = settings.blur_compares_normals
		if compare_normals then
			render.enable_material("ssao_blur_material")
			render.enable_texture("normal_sampler", g_buffer, render_targets.G_BUFFER_NORMAL)
		else
			render.enable_material("ssao_blur_depth_only_material")
		end
		render.enable_texture("color_sampler", render_targets.get_post_source(), render_targets.POST_COLOR)
		render.enable_texture("depth_buffer", g_buffer, render_targets.G_BUFFER_DEPTH)
		h_options.constants.frustum_terms = render_state.frustum_terms
		render.draw(predicates.screen, h_options)
		render.disable_texture("color_sampler")
		render_targets.ping_pong()
		render.set_render_target(render_targets.get_post_target())
		render.enable_texture("color_sampler", render_targets.get_post_source(), render_targets.POST_COLOR)
		v_options.constants.frustum_terms = render_state.frustum_terms
		render.draw(predicates.screen, v_options)
		if compare_normals then
			render.disable_texture("normal_sampler")
		end
		render.disable_texture("color_sampler")
		render.disable_texture("depth_buffer")
	end
end

return M
