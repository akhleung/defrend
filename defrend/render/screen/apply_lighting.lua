local settings			= require("defrend.render.settings").apply_lighting
local render_targets	= require("defrend.render.resources.render_targets")
local render_state      = require("defrend.render.render_state")
local predicates		= require("defrend.render.resources.predicates")

local M = {}

local g_buffer
local options = {}

function M.init()
	---@class Apply_Lighting_Constants
	---@field frustum_corner vector4
	---@field frustum_terms vector4
	---@field params vector4
	---@field fog_color vector4
	---@field ambient_color vector4
	options.constants = render.constant_buffer() --[[@as Apply_Lighting_Constants]]

	g_buffer = render_targets.get_g_buffer()

	local params = vmath.vector4()
	params.x = settings.fog_near
	params.y = settings.fog_far
	params.z = 0
	if settings.ssao_occludes_direct_light then
		params.z = 1
	end
	options.constants.params		= params
	options.constants.fog_color		= settings.fog_color
	options.constants.ambient_color	= settings.ambient_color
end

function M.update()
	render.enable_material("apply_lighting_material")
	render.enable_texture("depth_buffer", g_buffer, render_targets.G_BUFFER_DEPTH)
	render.enable_texture("albedo_sampler", g_buffer, render_targets.G_BUFFER_ALBEDO)
	render.enable_texture("normal_sampler", g_buffer, render_targets.G_BUFFER_NORMAL)
	render.enable_texture("emissive_sampler", g_buffer, render_targets.G_BUFFER_EMISSIVE)
	render.enable_texture("ssao_sampler", render_targets.get_post_source(), render_targets.POST_COLOR)
	render.enable_texture("light_sampler", render_targets.get_spare(), render_targets.POST_COLOR)
	options.constants.frustum_corner = render_state.frustum_corner
	options.constants.frustum_terms = render_state.frustum_terms
	render.draw(predicates.screen, options)
	render.disable_texture("depth_buffer")
	render.disable_texture("albedo_sampler")
	render.disable_texture("normal_sampler")
	render.disable_texture("emissive_sampler")
	render.disable_texture("ssao_sampler")
	render.disable_texture("light_sampler")
end

return M
