local settings          = require("defrend.render.settings").bloom
local render_targets	= require("defrend.render.resources.render_targets")
local predicates		= require("defrend.render.resources.predicates")

local M = {}

local options = {}

function M.init()
	---@class Bloom_Constants
	---@field threshold number
	---@field radius number
	---@field separation number
	---@field strength number
    options.constants = render.constant_buffer() --[[@as Bloom_Constants]]

    local bloom_params = vmath.vector4()
	bloom_params.x = settings.threshold
	bloom_params.y = settings.radius
	bloom_params.z = settings.separation
	bloom_params.w = settings.strength
	options.constants.params = bloom_params
end

function M.update()
    render.set_render_target(render_targets.get_post_target())
    render.enable_material("bloom_material")
    render.enable_texture("color_sampler", render_targets.get_post_source(), render_targets.POST_COLOR)
    render.draw(predicates.screen, options)
    render.disable_texture("color_sampler")
end

return M
