local render_targets	= require("defrend.render.resources.render_targets")
local predicates		= require("defrend.render.resources.predicates")
local settings          = require("defrend.render.settings").kuwahara_blur

local M = {}

local options = {}

function M.init()
    ---@class Kuwahara_Blur_Constants
    ---@field params vector4
    options.constants = render.constant_buffer() --[[@as Kuwahara_Blur_Constants]]

    local kuwahara_blur_params = vmath.vector4()
	kuwahara_blur_params.x = settings.samples
	options.constants.params = kuwahara_blur_params
end

function M.update()
    render.set_render_target(render_targets.get_post_target())
    render.enable_material("kuwahara_blur_material")
    render.enable_texture("color_sampler", render_targets.get_post_source(), render_targets.POST_COLOR)
    render.draw(predicates.screen, options)
    render.disable_texture("color_sampler")
end

return M
