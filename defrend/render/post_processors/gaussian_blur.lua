local render_targets	= require("defrend.render.resources.render_targets")
local predicates		= require("defrend.render.resources.predicates")
local settings			= require("defrend.render.settings").gaussian_blur

local M = {}

local h_options = {}
local v_options = {}

function M.init()
	---@class Gaussian_Blur_Constants
	---@field params vector4
	---@field delta vector4

	local gaussian_params = vmath.vector4()
	gaussian_params.x = settings.separation

	h_options.constants = render.constant_buffer() --[[@as Gaussian_Blur_Constants]]
	h_options.constants.params = gaussian_params
	h_options.constants.delta = vmath.vector4(1, 0, 0, 0)

	v_options.constants = render.constant_buffer() --[[@as Gaussian_Blur_Constants]]
	v_options.constants.params = gaussian_params
	v_options.constants.delta = vmath.vector4(0, 1, 0, 0)
end


function M.update()

	local downsamples = settings.downsamples
	-- downsample
	for _ = 1, downsamples do
		render_targets.downsample_source()
	end

	render.enable_material("gaussian_blur_material")

	-- blur horizontally
	render.set_render_target(render_targets.get_post_target())
	render.enable_texture("color_sampler", render_targets.get_post_source(), render_targets.POST_COLOR)
	render.draw(predicates.screen, h_options)
	render.disable_texture("color_sampler")

	render_targets.ping_pong()

	-- blur vertically
	render.set_render_target(render_targets.get_post_target())
	render.enable_texture("color_sampler", render_targets.get_post_source(), render_targets.POST_COLOR)
	render.draw(predicates.screen, v_options)
	render.disable_texture("color_sampler")

	-- upsample
	for _ = 1, downsamples do
		render_targets.upsample_target()
	end
end

return M
