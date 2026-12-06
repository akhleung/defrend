local render_targets	= require("defrend.render.resources.render_targets")
local predicates		= require("defrend.render.resources.predicates")

local M = {}

local h_options = {}
local v_options = {}

function M.init()
	---@class Blend_Transparent_Constants
	---@field frustum_terms vector4
	---@field delta vector4

	h_options.constants = render.constant_buffer() --[[@as Blend_Transparent_Constants]]
	h_options.constants.delta = vmath.vector4(1, 0, 0, 0)

	v_options.constants = render.constant_buffer() --[[@as Blend_Transparent_Constants]]
	v_options.constants.delta = vmath.vector4(0, 1, 0, 0)
end

function M.update()
	render.enable_material("blend_transparent_material")
	render.enable_texture("color_sampler", render_targets.get_post_source(), render_targets.POST_COLOR)
	render.enable_texture("g_albedo", render_targets.get_g_buffer(), render_targets.G_BUFFER_ALBEDO)
	-- blend horizontally
	render.set_render_target(render_targets.get_post_target())
	render.draw(predicates.screen, h_options)
	render_targets.ping_pong()
	-- blend vertically
	render.set_render_target(render_targets.get_post_target())
	render.draw(predicates.screen, v_options)
	render.disable_texture("color_sampler")
	render.disable_texture("g_albedo")
end

return M
