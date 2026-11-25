package gpu

import "core:fmt"
import "core:mem"
import sdl "vendor:sdl3"

Buffer :: struct {
	buffer:       ^sdl.GPUBuffer,
	num_vertices: u32,
}

buffer_upload :: proc(renderer: ^Renderer, vertices: []Vertex) -> Buffer {
	num_vertices := len(vertices)

	vertices_size := u32(num_vertices * size_of(Vertex))

	vertex_buffer := sdl.CreateGPUBuffer(
		renderer.device,
		{usage = {.VERTEX}, size = vertices_size},
	)
	fmt.assertf(vertex_buffer != nil, "couldn't create gpu buffer: %s", sdl.GetError())
	defer sdl.ReleaseGPUBuffer(renderer.device, vertex_buffer)

	transfer_buffer := sdl.CreateGPUTransferBuffer(
		renderer.device,
		{usage = .UPLOAD, size = vertices_size},
	)
	fmt.assertf(transfer_buffer != nil, "couldn't create transfer buffer: %s", sdl.GetError())

	transfer_buffer_address := sdl.MapGPUTransferBuffer(renderer.device, transfer_buffer, false)
	fmt.assertf(transfer_buffer_address != nil, "couldn't map transfer buffer: %s", sdl.GetError())

	mem.copy(transfer_buffer_address, raw_data(vertices), int(vertices_size))
	sdl.UnmapGPUTransferBuffer(renderer.device, transfer_buffer)

	command_buffer := sdl.AcquireGPUCommandBuffer(renderer.device)
	fmt.assertf(command_buffer != nil, "couldn't acquire command buffer: %s", sdl.GetError())

	copy_pass := sdl.BeginGPUCopyPass(command_buffer)
	fmt.assertf(copy_pass != nil, "couldn't begin copy pass: %s", sdl.GetError())

	sdl.UploadToGPUBuffer(
		copy_pass,
		{transfer_buffer = transfer_buffer, offset = 0},
		{buffer = vertex_buffer, offset = 0, size = vertices_size},
		false,
	)
	sdl.EndGPUCopyPass(copy_pass)
	fmt.assertf(
		sdl.SubmitGPUCommandBuffer(command_buffer),
		"couldn't submit command buffer: %s",
		sdl.GetError(),
	)

	sdl.ReleaseGPUTransferBuffer(renderer.device, transfer_buffer)

	return Buffer{buffer = vertex_buffer, num_vertices = u32(num_vertices)}
}

buffer_destroy :: proc(renderer: ^Renderer, buffer: ^Buffer) {
	sdl.ReleaseGPUBuffer(renderer.device, buffer.buffer)
}
