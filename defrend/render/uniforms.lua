---@diagnostic disable: inject-field
local settings = require "defrend.render.settings"

local M = {
	geometry			= { uniforms = render.constant_buffer() },
	directional_light	= { uniforms = render.constant_buffer() },
	point_light			= { uniforms = render.constant_buffer() },
	spot_light			= { uniforms = render.constant_buffer() },
}

local light_vol_attn = vmath.vector4()

local point_light = settings.point_light
function M.point_light.init()
	light_vol_attn.x = point_light.attenuation

	-- shadow mapping params will be set by the `point_light_with_shadows` controller script

	M.geometry.uniforms.light_vol_attn		= light_vol_attn
	M.point_light.uniforms.light_vol_attn	= light_vol_attn
end

local spot_light = settings.spot_light
function M.spot_light.init()
	light_vol_attn.y = spot_light.range_attenuation
	light_vol_attn.z = spot_light.spread_attenuation

	-- shadow mapping params will be set by the `spot_light_with_shadows` controller script

	M.geometry.uniforms.light_vol_attn		= light_vol_attn
	M.spot_light.uniforms.light_vol_attn	= light_vol_attn
end

return M
