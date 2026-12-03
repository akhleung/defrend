local settings = require("defrend.render.settings").blend_transparent

return function (self)
	local changed, checked = imgui.checkbox("Enabled", settings.enabled)
	if changed then
		settings.enabled = checked
	end
    imgui.spacing()
end