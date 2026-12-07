local settings = require("defrend.render.settings")

local M = {
	directional_lights	= {}, ---@type table<Directional_Light, boolean>
	point_lights		= {}, ---@type table<Point_Light, boolean>
	spot_lights			= {}, ---@type table<Spot_Light, boolean>

	directional_light_options = {},
	light_volume_options = {
		frustum_planes = render.FRUSTUM_PLANES_ALL,
		sort_order = render.SORT_NONE,
	},
}

function M.init()
	---@class Light_Volume_Constants
	---@field frustum_corner vector4
	---@field frustum_terms vector4
	---@field light_vol_attn vector4
	M.light_volume_options.constants = render.constant_buffer() --[[@as Light_Volume_Constants]]

	local light_vol_attn = vmath.vector4()
	light_vol_attn.x = settings.point_light.attenuation
	light_vol_attn.y = settings.spot_light.range_attenuation
	light_vol_attn.z = settings.spot_light.spread_attenuation
	M.light_volume_options.constants.light_vol_attn = light_vol_attn
end

return M
