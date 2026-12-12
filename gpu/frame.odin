package gpu

import "core:fmt"
import "core:mem"
import sdl "vendor:sdl3"

draw_frame :: proc(
	renderer: Renderer,
	pipeline: Pipeline,
	sprite_array: []Sprite,
	clear_color: Color = {0.0, 0.0, 0.0, 1.0},
) {
	command_buffer := sdl.AcquireGPUCommandBuffer(renderer.device)
	fmt.assertf(command_buffer != nil, "AcquireGPUCommandBuffer failed: %s", sdl.GetError())

	copy_pass := sdl.BeginGPUCopyPass(command_buffer)
	fmt.assertf(copy_pass != nil, "couldn't begin copy pass: %s", sdl.GetError())

	// update vertex buffer

	for sprite in sprite_array {
		vertices := convert_rectangle_to_vertices(renderer.window_dimensions, sprite.bounding_box)
		buffer_bytes, buffer_size, buffer_length := convert_vertices_to_bytes(vertices[:])

		transfer_buffer_address := sdl.MapGPUTransferBuffer(
			renderer.device,
			sprite.buffer.transfer_buffer,
			true,
		)
		fmt.assertf(
			transfer_buffer_address != nil,
			"couldn't map transfer buffer: %s",
			sdl.GetError(),
		)

		mem.copy(transfer_buffer_address, raw_data(buffer_bytes), int(buffer_size))
		sdl.UnmapGPUTransferBuffer(renderer.device, sprite.buffer.transfer_buffer)

		sdl.UploadToGPUBuffer(
			copy_pass,
			{transfer_buffer = sprite.buffer.transfer_buffer, offset = 0},
			{buffer = sprite.buffer.gpu_buffer, offset = 0, size = buffer_size},
			true, // cycle since we are doing multiple sprites
		)
	}

	sdl.EndGPUCopyPass(copy_pass)

	// draw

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

	// skip render if no swapchain texture
	if swapchain_texture == nil {
		fmt.assertf(
			sdl.SubmitGPUCommandBuffer(command_buffer),
			"SubmitGPUCommandBuffer failed: %s",
			sdl.GetError(),
		)
		return
	}

	color_target_info := sdl.GPUColorTargetInfo {
		texture     = swapchain_texture,
		clear_color = sdl.FColor(clear_color),
		load_op     = .CLEAR,
		store_op    = .STORE,
	}
	render_pass := sdl.BeginGPURenderPass(command_buffer, &color_target_info, 1, nil)
	fmt.assertf(render_pass != nil, "couldn't submit render pass: %s", sdl.GetError())

	sdl.BindGPUGraphicsPipeline(render_pass, pipeline.gpu_pipeline)

	// loop

	for sprite in sprite_array {
		sampler_binding := []sdl.GPUTextureSamplerBinding {
			{texture = sprite.texture.gpu_texture, sampler = sprite.texture.gpu_sampler},
		}

		bindings := []sdl.GPUBufferBinding{{buffer = sprite.buffer.gpu_buffer, offset = 0}}
		sdl.BindGPUVertexBuffers(render_pass, 0, raw_data(bindings), u32(len(bindings)))

		sdl.BindGPUFragmentSamplers(
			render_pass,
			0,
			raw_data(sampler_binding),
			u32(len(sampler_binding)),
		)
		sdl.DrawGPUPrimitives(render_pass, sprite.buffer.num_vertices, 1, 0, 0)
	}

	sdl.EndGPURenderPass(render_pass)

	fmt.assertf(
		sdl.SubmitGPUCommandBuffer(command_buffer),
		"SubmitGPUCommandBuffer failed: %s",
		sdl.GetError(),
	)
}
