local uniforms	= require "defrend.render.uniforms"

local M = {
	shadow_options			= {},
	geometry_options		= {},
}

function M.init()
	M.geometry_options.frustum_planes	= render.FRUSTUM_PLANES_ALL
	M.geometry_options.sort_order		= render.SORT_NONE
	M.geometry_options.constants		= uniforms.geometry.uniforms

	M.shadow_options.frustum_planes		= render.FRUSTUM_PLANES_ALL
	M.shadow_options.sort_order			= render.SORT_NONE
	M.shadow_options.constants			= render.constant_buffer()
end

return M
