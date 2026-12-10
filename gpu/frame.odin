package gpu

import "core:fmt"
import sdl "vendor:sdl3"

Frame :: struct {
	command_buffer:    ^sdl.GPUCommandBuffer,
	swapchain_texture: ^sdl.GPUTexture,
}

frame_begin :: proc(renderer: Renderer) -> Frame {
	command_buffer := sdl.AcquireGPUCommandBuffer(renderer.device)
	fmt.assertf(command_buffer != nil, "AcquireGPUCommandBuffer failed: %s", sdl.GetError())

	swapchain_texture: ^sdl.GPUTexture
	fmt.assertf(
		sdl.WaitAndAcquireGPUSwapchainTexture(
			command_buffer,
			renderer.window,
			&swapchain_texture,
			nil,
			nil,
		),
		"WaitAndAcquireGPUSwapchainTexture failed: %s",
		sdl.GetError(),
	)

	return Frame{swapchain_texture = swapchain_texture, command_buffer = command_buffer}
}

frame_end :: proc(
	frame: Frame,
	pipeline: Pipeline,
	sprite_queue: []Sprite,
	clear_color: Color = {0.0, 0.0, 0.0, 1.0},
) {
	color_target_info := sdl.GPUColorTargetInfo {
		texture     = frame.swapchain_texture,
		clear_color = sdl.FColor(clear_color),
		load_op     = .CLEAR,
		store_op    = .STORE,
	}
	render_pass := sdl.BeginGPURenderPass(frame.command_buffer, &color_target_info, 1, nil)

	sdl.BindGPUGraphicsPipeline(render_pass, pipeline.gpu_pipeline)

	for sprite in sprite_queue {
		sprite_draw(frame, render_pass, sprite)
	}

	sdl.EndGPURenderPass(render_pass)
	fmt.assertf(
		sdl.SubmitGPUCommandBuffer(frame.command_buffer),
		"SubmitGPUCommandBuffer failed: %s",
		sdl.GetError(),
	)
}

@(private)
sprite_draw :: proc(frame: Frame, render_pass: ^sdl.GPURenderPass, sprite: Sprite) {
	sampler_binding := []sdl.GPUTextureSamplerBinding {
		{texture = sprite.texture.gpu_texture, sampler = sprite.texture.gpu_sampler},
	}

	bindings := []sdl.GPUBufferBinding{{buffer = sprite.vertex_buffer.gpu_buffer, offset = 0}}
	sdl.BindGPUVertexBuffers(render_pass, 0, raw_data(bindings), u32(len(bindings)))

	sdl.BindGPUFragmentSamplers(
		render_pass,
		0,
		raw_data(sampler_binding),
		u32(len(sampler_binding)),
	)
	sdl.DrawGPUPrimitives(render_pass, sprite.vertex_buffer.buffer_length, 1, 0, 0)
}
