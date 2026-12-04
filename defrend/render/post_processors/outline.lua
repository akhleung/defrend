local settings			= require("defrend.render.settings").outline
local render_state		= require("defrend.render.render_state")
local render_targets	= require("defrend.render.resources.render_targets")
local predicates		= require("defrend.render.resources.predicates")

local M = {}

local options = {}
local g_buffer

function M.init()
	---@class Outline_Constants
	---@field outline_color vector4
	-- outline detection
	---@field depth_threshold number
	---@field normal_threshold number
	---@field normal_smoothing number
	-- thickness
	---@field min_thickness number
	---@field max_thickness number
	---@field min_distance number
	---@field max_distance number
	-- grazing prevention
	---@field grazing_fresnel_power number
	---@field grazing_angle_mask_power number
	---@field grazing_angle_modulation_factor number
	options.constants = render.constant_buffer() --[[@as Outline_Constants]]

	g_buffer = render_targets.get_g_buffer()

	local outline_params1 = vmath.vector4()
   	outline_params1.x = settings.depth_threshold
	outline_params1.y = settings.normal_threshold
	outline_params1.z = settings.normal_smoothing

	local outline_params2 = vmath.vector4()
	outline_params2.x = settings.max_thickness
	outline_params2.y = settings.min_thickness
	outline_params2.z = settings.max_distance
	outline_params2.w = settings.min_distance

	local outline_params3 = vmath.vector4()
	outline_params3.x = settings.grazing_fresnel_power
	outline_params3.y = settings.grazing_angle_mask_power
	outline_params3.z = settings.grazing_angle_modulation_factor

	options.constants.params1		= outline_params1
	options.constants.params2		= outline_params2
	options.constants.params3		= outline_params3
	options.constants.outline_color	= settings.outline_color
end

function M.update()
	options.constants.frustum_corner	= render_state.frustum_corner
	options.constants.frustum_terms		= render_state.frustum_terms
	render.set_render_target(render_targets.get_post_target())
	render.enable_material("outline_material")
	render.enable_texture("depth_buffer", g_buffer, render_targets.G_BUFFER_DEPTH)
	render.enable_texture("color_sampler", render_targets.get_post_source(), render_targets.POST_COLOR)
	render.enable_texture("normal_sampler", g_buffer, render_targets.G_BUFFER_NORMAL)
	render.draw(predicates.screen, options)
	render.disable_texture("depth_buffer")
	render.disable_texture("color_sampler")
	render.disable_texture("normal_sampler")
end

return M
