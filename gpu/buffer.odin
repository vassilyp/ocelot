package gpu

import "core:fmt"
import "core:mem"
import "core:slice"
import sdl "vendor:sdl3"

Buffer :: struct {
	gpu_buffer:      ^sdl.GPUBuffer,
	num_vertices:    u32,
	transfer_buffer: ^sdl.GPUTransferBuffer, // used to update the gpu buffer
}

@(private)
create_buffer :: proc(renderer: Renderer, vertices: []Vertex) -> Buffer {
	buffer_bytes, buffer_size, buffer_length := convert_vertices_to_bytes(vertices)

	gpu_buffer := sdl.CreateGPUBuffer(renderer.device, {usage = {.VERTEX}, size = buffer_size})
	fmt.assertf(gpu_buffer != nil, "couldn't create gpu buffer: %s", sdl.GetError())

	transfer_buffer := sdl.CreateGPUTransferBuffer(
		renderer.device,
		{usage = .UPLOAD, size = buffer_size},
	)
	fmt.assertf(transfer_buffer != nil, "couldn't create transfer buffer: %s", sdl.GetError())

	buffer := Buffer {
		gpu_buffer      = gpu_buffer,
		num_vertices    = u32(len(vertices)),
		transfer_buffer = transfer_buffer,
	}

	update_gpu_buffer(renderer, buffer, vertices)

	return buffer
}

@(private)
// helper to get byte information from non-empty []Vertex type
convert_vertices_to_bytes :: proc(
	vertices: []Vertex,
) -> (
	buffer_bytes: []byte,
	buffer_size: u32,
	buffer_length: int,
) {
	buffer_bytes = slice.to_bytes(vertices)
	buffer_length = len(buffer_bytes)
	fmt.assertf(buffer_length > 0, "buffer length is 0")
	buffer_size = u32(buffer_length / size_of(buffer_bytes[0]))

	return buffer_bytes, buffer_size, buffer_length
}

@(private)
update_gpu_buffer :: proc(renderer: Renderer, buffer: Buffer, vertices: []Vertex) {
	buffer_bytes, buffer_size, buffer_length := convert_vertices_to_bytes(vertices)

	transfer_buffer_address := sdl.MapGPUTransferBuffer(
		renderer.device,
		buffer.transfer_buffer,
		false,
	)
	fmt.assertf(transfer_buffer_address != nil, "couldn't map transfer buffer: %s", sdl.GetError())

	mem.copy(transfer_buffer_address, raw_data(buffer_bytes), int(buffer_size))
	sdl.UnmapGPUTransferBuffer(renderer.device, buffer.transfer_buffer)

	command_buffer := sdl.AcquireGPUCommandBuffer(renderer.device)
	fmt.assertf(command_buffer != nil, "couldn't acquire command buffer: %s", sdl.GetError())

	copy_pass := sdl.BeginGPUCopyPass(command_buffer)
	fmt.assertf(copy_pass != nil, "couldn't begin copy pass: %s", sdl.GetError())

	sdl.UploadToGPUBuffer(
		copy_pass,
		{transfer_buffer = buffer.transfer_buffer, offset = 0},
		{buffer = buffer.gpu_buffer, offset = 0, size = buffer_size},
		false,
	)
	sdl.EndGPUCopyPass(copy_pass)

	fmt.assertf(
		sdl.SubmitGPUCommandBuffer(command_buffer),
		"couldn't submit command buffer: %s",
		sdl.GetError(),
	)
}

@(private)
destroy_buffer :: proc(renderer: Renderer, buffer: Buffer) {
	sdl.ReleaseGPUBuffer(renderer.device, buffer.gpu_buffer)
	sdl.ReleaseGPUTransferBuffer(renderer.device, buffer.transfer_buffer)
}
