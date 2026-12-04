local render_state		= require("defrend.render.render_state")
local render_targets	= require("defrend.render.resources.render_targets")
local predicates		= require("defrend.render.resources.predicates")
local settings			= require("defrend.render.settings").dof

local M = {}

local g_buffer
local coc_options = {}
local blur_options = {}

function M.init()
	---@class DoF_CoC_Constants
	---@field focal_depth number
	---@field blur_start number
	---@field blur_full number
	coc_options.constants = render.constant_buffer() --[[@as DoF_CoC_Constants]]

	---@class DoF_Blur_Constants
	---@field blur_samples number
	---@field blur_radius number
	---@field coc_threshold number
	---@field coc_visualization number
	blur_options.constants = render.constant_buffer() --[[@as DoF_Blur_Constants]]

	g_buffer = render_targets.get_g_buffer()

	local dof_coc_params = vmath.vector4()
	dof_coc_params.x = settings.focal_depth
	dof_coc_params.y = settings.blur_start
	dof_coc_params.z = settings.blur_full

	local dof_blur_params = vmath.vector4()
	dof_blur_params.x = settings.blur_samples
	dof_blur_params.y = settings.blur_radius
	dof_blur_params.z = settings.coc_threshold
	dof_blur_params.w = settings.coc_visualization

	coc_options.constants.params = dof_coc_params
	blur_options.constants.params = dof_blur_params
end

function M.update()
	coc_options.constants.frustum_terms = render_state.frustum_terms
	blur_options.constants.frustum_terms = render_state.frustum_terms
	local params = coc_options.constants.params
	params.x = settings.focal_depth
	coc_options.constants.params = params
	-- pack the focused render into the spare buffer with CoCs
	render.set_render_target(render_targets.get_spare())
	render.enable_material("dof_pack_coc_material")
	render.enable_texture("input_sampler", render_targets.get_post_source(), render_targets.POST_COLOR)
	render.enable_texture("depth_buffer", g_buffer, render_targets.G_BUFFER_DEPTH)
	render.draw(predicates.screen, coc_options)
	render.disable_texture("input_sampler")
	render.disable_texture("depth_buffer")
	-- downsample the render with CoCs
	render_targets.ping_pong_spare() -- swap the focused render with CoCs into the postprocessing source buffer
	local downsamples = settings.downsamples
	for _ = 1, downsamples do
		render_targets.downsample_source()
	end
	-- blur the render and dilate the CoCs
	render.set_render_target(render_targets.get_post_target())
	render.enable_material("dof_blur_material")
	render.enable_texture("input_sampler", render_targets.get_post_source(), render_targets.POST_COLOR)
	render.draw(predicates.screen, blur_options)
	render.disable_texture("input_sampler")
	-- resolve focused and blurred renders using the dilated CoCs
	local downsampled_target = render_targets.get_post_target() -- save a handle to the blurred, downsampled target
	render_targets.reset() -- skip the upsampling and reset the target back to the full-resolution textur
	render.set_render_target(render_targets.get_post_target())
	render.enable_material("dof_resolve_material")
	render.enable_texture("focused_sampler", render_targets.get_post_source(), render_targets.POST_COLOR)
	render.enable_texture("blurred_sampler", downsampled_target, render_targets.POST_COLOR)
	render.draw(predicates.screen, blur_options)
	render.disable_texture("focused_sampler")
	render.disable_texture("blurred_sampler")
	render_targets.ping_pong_spare() -- swap the spare target back where it should be
end

return M
