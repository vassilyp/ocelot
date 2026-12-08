package gpu

import "core:fmt"
import "core:mem"
import "core:slice"
import sdl "vendor:sdl3"

Buffer :: struct {
	buffer:        ^sdl.GPUBuffer,
	buffer_length: u32,
}

BufferUsage :: sdl.GPUBufferUsageFlag

buffer_vertex_upload :: proc(renderer: ^Renderer, vertices: []Vertex) -> Buffer {
	buffer_bytes := slice.to_bytes(vertices)
	buffer := buffer_upload(renderer, buffer_bytes, .VERTEX)
	buffer.buffer_length = u32(len(vertices))
	return buffer
}

buffer_index_upload :: proc(renderer: ^Renderer, indices: []u16) -> Buffer {
	buffer_bytes := slice.to_bytes(indices)
	buffer := buffer_upload(renderer, buffer_bytes, .INDEX)
	buffer.buffer_length = u32(len(indices))
	return buffer
}

@(private)
buffer_upload :: proc(
	renderer: ^Renderer,
	buffer_bytes: []byte,
	buffer_usage: BufferUsage,
) -> Buffer {
	buffer_length := len(buffer_bytes)
	fmt.assertf(buffer_length > 0, "buffer length is 0")

	points_size := u32(buffer_length / size_of(buffer_bytes[0]))

	buffer := sdl.CreateGPUBuffer(renderer.device, {usage = {buffer_usage}, size = points_size})
	fmt.assertf(buffer != nil, "couldn't create gpu buffer: %s", sdl.GetError())

	transfer_buffer := sdl.CreateGPUTransferBuffer(
		renderer.device,
		{usage = .UPLOAD, size = points_size},
	)
	fmt.assertf(transfer_buffer != nil, "couldn't create transfer buffer: %s", sdl.GetError())

	transfer_buffer_address := sdl.MapGPUTransferBuffer(renderer.device, transfer_buffer, false)
	fmt.assertf(transfer_buffer_address != nil, "couldn't map transfer buffer: %s", sdl.GetError())

	mem.copy(transfer_buffer_address, raw_data(buffer_bytes), int(points_size))
	sdl.UnmapGPUTransferBuffer(renderer.device, transfer_buffer)

	command_buffer := sdl.AcquireGPUCommandBuffer(renderer.device)
	fmt.assertf(command_buffer != nil, "couldn't acquire command buffer: %s", sdl.GetError())

	copy_pass := sdl.BeginGPUCopyPass(command_buffer)
	fmt.assertf(copy_pass != nil, "couldn't begin copy pass: %s", sdl.GetError())

	sdl.UploadToGPUBuffer(
		copy_pass,
		{transfer_buffer = transfer_buffer, offset = 0},
		{buffer = buffer, offset = 0, size = points_size},
		false,
	)
	sdl.EndGPUCopyPass(copy_pass)
	fmt.assertf(
		sdl.SubmitGPUCommandBuffer(command_buffer),
		"couldn't submit command buffer: %s",
		sdl.GetError(),
	)

	sdl.ReleaseGPUTransferBuffer(renderer.device, transfer_buffer)

	return Buffer{buffer = buffer}
}

buffer_destroy :: proc(renderer: ^Renderer, buffer: ^Buffer) {
	sdl.ReleaseGPUBuffer(renderer.device, buffer.buffer)
}
