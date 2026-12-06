local render_targets	= require("defrend.render.resources.render_targets")
local predicates		= require("defrend.render.resources.predicates")
local settings          = require("defrend.render.settings").dilate

local M = {}

local options = {}

function M.init()
    ---@class Dilate_Constants
    ---@field params vector4
    options.constants = render.constant_buffer() --[[@as Dilate_Constants]]

    local dilate_params = vmath.vector4()
	dilate_params.x = settings.min_threshold
	dilate_params.y = settings.max_threshold
	dilate_params.z = settings.radius
	dilate_params.w = settings.separation
	options.constants.params = dilate_params
end

function M.update()
    render.set_render_target(render_targets.get_post_target())
    render.enable_material("dilate_material")
    render.enable_texture("color_sampler", render_targets.get_post_source(), render_targets.POST_COLOR)
    render.draw(predicates.screen, options)
    render.disable_texture("color_sampler")
end

return M
