package gpu

import "core:fmt"
import sdl "vendor:sdl3"

Frame :: struct {
	command_buffer:    ^sdl.GPUCommandBuffer,
	swapchain_texture: ^sdl.GPUTexture,
	render_pass:       ^sdl.GPURenderPass,
}

begin_frame :: proc(renderer: ^Renderer, pipeline: ^Pipeline, clear_color: Color) -> Frame {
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

	color_target_info := sdl.GPUColorTargetInfo {
		texture     = swapchain_texture,
		clear_color = sdl.FColor(clear_color),
		load_op     = .CLEAR,
		store_op    = .STORE,
	}
	render_pass := sdl.BeginGPURenderPass(command_buffer, &color_target_info, 1, nil)

	sdl.BindGPUGraphicsPipeline(render_pass, pipeline.pipeline)

	return Frame {
		swapchain_texture = swapchain_texture,
		command_buffer = command_buffer,
		render_pass = render_pass,
	}
}

draw_buffer :: proc(frame: ^Frame, vertex_buffer: ^Buffer) {
	bindings := []sdl.GPUBufferBinding{{buffer = vertex_buffer.buffer, offset = 0}}
	sdl.BindGPUVertexBuffers(frame.render_pass, 0, raw_data(bindings), 1)

	sdl.DrawGPUPrimitives(frame.render_pass, vertex_buffer.num_vertices, 1, 0, 0)
}

end_frame :: proc(frame: ^Frame) {
	sdl.EndGPURenderPass(frame.render_pass)
	fmt.assertf(
		sdl.SubmitGPUCommandBuffer(frame.command_buffer),
		"SubmitGPUCommandBuffer failed: %s",
		sdl.GetError(),
	)
}
