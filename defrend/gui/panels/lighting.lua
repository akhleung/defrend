local settings			= require("defrend.render.settings")
local apply_lighting	= require("defrend.render.screen.apply_lighting")

return function (self)
	local uniforms_changed = false

	-- AMBIENT LIGHT COLOR
	local new_ambient_color = vmath.vector4(settings.apply_lighting.ambient_color)
	imgui.color_edit4("Ambient color", new_ambient_color, imgui.COLOREDITFLAGS_ALPHABAR)
	if new_ambient_color ~= settings.apply_lighting.ambient_color then
		settings.apply_lighting.ambient_color = new_ambient_color
		uniforms_changed = true
	end

	local changed, checked = imgui.checkbox("SSAO occludes direct light", settings.apply_lighting.ssao_occludes_direct_light)
	if changed then
		settings.apply_lighting.ssao_occludes_direct_light = checked
		uniforms_changed = true
	end

	-- FOG SETTINGS
	local new_fog_color = vmath.vector4(settings.apply_lighting.fog_color)
	imgui.color_edit4("Fog color", new_fog_color, imgui.COLOREDITFLAGS_ALPHABAR)
	if new_fog_color ~= settings.apply_lighting.fog_color then
		settings.apply_lighting.fog_color = new_fog_color
		uniforms_changed = true
	end

	local changed, value = imgui.input_int("Fog start distance", settings.apply_lighting.fog_near)
	if changed and value then
		settings.apply_lighting.fog_near = value
		uniforms_changed = true
	end

	local changed, value = imgui.input_int("Fog full distance", settings.apply_lighting.fog_far)
	if changed and value then
		settings.apply_lighting.fog_far = value
		uniforms_changed = true
	end

	if uniforms_changed then
		apply_lighting.init()
        uniforms_changed = false
	end

	imgui.spacing()
end
