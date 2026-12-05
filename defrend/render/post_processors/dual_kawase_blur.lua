local render_targets	= require("defrend.render.resources.render_targets")
local predicates		= require("defrend.render.resources.predicates")
local settings			= require("defrend.render.settings").dual_kawase_blur
local M = {}

local options = {}

function M.init()
	---@class Dual_Kawase_Blur_Constants
	---@field separation number
	---@field bloom number
	options.constants = render.constant_buffer() --[[@as Dual_Kawase_Blur_Constants]]

	local kawase_params = vmath.vector4()
	kawase_params.x = settings.separation
	kawase_params.y = settings.bloom
	options.constants.params = kawase_params
end

function M.update(settings_override, draw_options_override)
	local settings		= settings_override or settings
	local options		= draw_options_override or options
	local iterations	= settings.iterations
	-- downsample
	render.enable_material("kawase_downsample_material")
	for _ = 1, iterations do
		render_targets.downsample_source_with(function (source, target)
			render.set_render_target(target)
			render.enable_texture("color_sampler", source, render_targets.POST_COLOR)
			render.draw(predicates.screen, options)
			render.disable_texture("color_sampler")
		end)
	end
	-- upsample
	render_targets.ping_pong_downsampled()
	render.enable_material("kawase_upsample_material")
	for _ = 1, iterations do
		render_targets.upsample_target_with(function (source, target)
			render.set_render_target(target)
			render.enable_texture("color_sampler", source, render_targets.POST_COLOR)
			render.draw(predicates.screen, options)
			render.disable_texture("color_sampler")
		end)
	end
end

return M
