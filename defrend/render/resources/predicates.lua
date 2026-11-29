local M = {}

function M.init()
	M.model							= render.predicate({"model"})
	M.model_shadowless				= render.predicate({"model_shadowless"})
	M.model_transparent				= render.predicate({"model_transparent"})
	M.model_transparent_shadowless	= render.predicate({"model_transparent_shadowless"})
	M.billboard						= render.predicate({"billboard"})
	M.shadowless_billboard			= render.predicate({"shadowless_billboard"})
	M.sprite						= render.predicate({"sprite"})
	M.shadowless_sprite				= render.predicate({"shadowless_sprite"})
	M.decal							= render.predicate({"decal"})
	M.skybox						= render.predicate({"skybox"})
	M.point_light					= render.predicate({"point_light"})
	M.spot_light					= render.predicate({"spot_light"})
	M.screen						= render.predicate({"screen"})
	M.text							= render.predicate({"text"})
	M.gui							= render.predicate({"gui"})
	M.debug_text					= render.predicate({"debug_text"})
end

return M
