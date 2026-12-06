local render_targets	= require("defrend.render.resources.render_targets")
local predicates		= require("defrend.render.resources.predicates")
local settings          = require("defrend.render.settings").fxaa

local M = {}

local options = {}

function M.init()
    ---@class FXAA_Constants
    ---@field params vector4
    options.constants = render.constant_buffer() --[[@as FXAA_Constants]]

    local fxaa_params = vmath.vector4()
	fxaa_params.x = settings.iterations
	options.constants.params = fxaa_params
end

function M.update()
    render.set_render_target(render.RENDER_TARGET_DEFAULT)
    render.enable_material("fxaa_material")
    render.enable_texture("color_sampler", render_targets.get_post_source(), render_targets.POST_COLOR)
    render.draw(predicates.screen, options)
    render.disable_texture("color_sampler")
end

return M
