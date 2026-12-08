package gpu

import "core:fmt"
import sdl "vendor:sdl3"

Frame :: struct {
	command_buffer:    ^sdl.GPUCommandBuffer,
	swapchain_texture: ^sdl.GPUTexture,
	render_pass:       ^sdl.GPURenderPass,
}

frame_begin :: proc(
	renderer: ^Renderer,
	pipeline: ^Pipeline,
	clear_color: Color = {0.0, 0.0, 0.0, 1.0},
) -> Frame {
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

frame_end :: proc(frame: ^Frame) {
	sdl.EndGPURenderPass(frame.render_pass)
	fmt.assertf(
		sdl.SubmitGPUCommandBuffer(frame.command_buffer),
		"SubmitGPUCommandBuffer failed: %s",
		sdl.GetError(),
	)
}

buffer_draw :: proc(frame: ^Frame, vertex_buffer: ^Buffer) {
	bindings := []sdl.GPUBufferBinding{{buffer = vertex_buffer.buffer, offset = 0}}
	sdl.BindGPUVertexBuffers(frame.render_pass, 0, raw_data(bindings), u32(len(bindings)))

	sdl.DrawGPUPrimitives(frame.render_pass, vertex_buffer.num_points, 1, 0, 0)
}

sprite_draw :: proc(
	frame: ^Frame,
	vertex_buffer: ^Buffer,
	index_buffer: ^Buffer,
	texture: ^Texture,
) {
	sampler_binding := []sdl.GPUTextureSamplerBinding {
		{texture = texture.texture, sampler = texture.sampler},
	}

	bindings := []sdl.GPUBufferBinding{{buffer = vertex_buffer.buffer, offset = 0}}
	sdl.BindGPUVertexBuffers(frame.render_pass, 0, raw_data(bindings), u32(len(sampler_binding)))

	index_binding := sdl.GPUBufferBinding {
		buffer = index_buffer.buffer,
		offset = 0,
	}
	sdl.BindGPUIndexBuffer(frame.render_pass, index_binding, ._16BIT)

	sdl.BindGPUFragmentSamplers(
		frame.render_pass,
		0,
		raw_data(sampler_binding),
		u32(len(bindings)),
	)

	sdl.DrawGPUIndexedPrimitives(frame.render_pass, index_buffer.num_points, 1, 0, 0, 0)
}
