local settings			= require("defrend.render.settings")
local post_processors	= require("defrend.render.post_processors")
local dilate			= require("defrend.render.post_processors.dilate")

return function (self)
	local uniforms_changed = false

	local changed, checked = imgui.checkbox("Enabled", settings.dilate.enabled)
	if changed then
		settings.dilate.enabled = checked
		post_processors.regenerate_active_list()
	end

	local changed, value = imgui.input_float("Min threshold", settings.dilate.min_threshold, 0.05, 0.1)
	if changed and value then
		settings.dilate.min_threshold = vmath.clamp(value, 0, settings.dilate.max_threshold - 0.05)
		uniforms_changed = true
	end

	local changed, value = imgui.input_float("Max threshold", settings.dilate.max_threshold, 0.05, 0.1)
	if changed and value then
		settings.dilate.max_threshold = vmath.clamp(value, settings.dilate.min_threshold + 0.05, 1)
		uniforms_changed = true
	end

	local changed, value = imgui.input_int("Radius", settings.dilate.radius)
	if changed and value then
		settings.dilate.radius = vmath.clamp(value, 0, 16)
		uniforms_changed = true
	end

	local changed, value = imgui.input_float("Separation", settings.dilate.separation, 0.5, 1.0)
	if changed and value then
		settings.dilate.separation = vmath.clamp(value, 1, 16)
		uniforms_changed = true
	end

	if uniforms_changed then
		dilate.init()
        uniforms_changed = false
	end

	imgui.spacing()
end
