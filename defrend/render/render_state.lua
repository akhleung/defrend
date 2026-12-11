local settings = require("defrend.render.settings")

local min_corner = vmath.vector3(math.huge)
local max_corner = vmath.vector3(-math.huge)

local M = {
	frustum_corner  = vmath.vector4(), ---@type vector4
	frustum_terms   = vmath.vector4(), ---@type vector4
	frustum_aabb	= { min = min_corner, max = max_corner }, ---@type table<string, vector3>
}

local NDC_MIN_Z = 0
local NDC_CORNERS
function M.init_camera_frustum()
	-- minimum NDC depth is -1 in OpenGL, 0 for everything else
	if settings.adapter_info.family == "opengl" or settings.adapter_info.family == "opengles" then
		NDC_MIN_Z = -1
	end
	NDC_CORNERS = {
		vmath.vector4(-1, -1, NDC_MIN_Z, 1),
		vmath.vector4(-1, -1, 1, 1),
		vmath.vector4(-1, 1, NDC_MIN_Z, 1),
		vmath.vector4(-1, 1, 1, 1),
		vmath.vector4(1, -1, NDC_MIN_Z, 1),
		vmath.vector4(1, -1, 1, 1),
		vmath.vector4(1, 1, NDC_MIN_Z, 1),
		vmath.vector4(1, 1, 1, 1),
	}
end

function M.update_camera_frustum()
	-- calculate an aabb for the camera frustum
	local cam = settings.scene_camera_url
	local view = camera.get_view(cam)
	local proj = camera.get_projection(cam)
	local mtx_inv = vmath.inv(proj * view)

	min_corner.x, min_corner.y, min_corner.z = math.huge, math.huge, math.huge
	max_corner.x, max_corner.y, max_corner.z = -math.huge, -math.huge, -math.huge
	for i = 1, 8 do
		local world_corner = mtx_inv * NDC_CORNERS[i]
		world_corner.x = world_corner.x / world_corner.w
		world_corner.y = world_corner.y / world_corner.w
		world_corner.z = world_corner.z / world_corner.w
		world_corner.w = 1
		min_corner.x, max_corner.x = math.min(min_corner.x, world_corner.x), math.max(max_corner.x, world_corner.x)
		min_corner.y, max_corner.y = math.min(min_corner.y, world_corner.y), math.max(max_corner.y, world_corner.y)
		min_corner.z, max_corner.z = math.min(min_corner.z, world_corner.z), math.max(max_corner.z, world_corner.z)
	end

	-- calculate various frustum parameters for reconstructing position from depth
	local near		= camera.get_near_z(cam)
	local proj_inv	= vmath.inv(proj)

	local frustum_corner	= proj_inv * NDC_CORNERS[8]
	frustum_corner			= frustum_corner / frustum_corner.w
	frustum_corner.w		= -near
	M.frustum_corner		= frustum_corner

	local frustum_terms	= M.frustum_terms
	frustum_terms.x		= frustum_corner.z * frustum_corner.w * 2
	frustum_terms.y		= frustum_corner.z + frustum_corner.w
	frustum_terms.z		= frustum_corner.z - frustum_corner.w
end

return M
