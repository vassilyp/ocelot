package gpu

import "core:fmt"
import "core:slice"
import sdl "vendor:sdl3"

Buffer :: struct {
	gpu_buffer:      ^sdl.GPUBuffer,
	num_vertices:    u32,
	transfer_buffer: ^sdl.GPUTransferBuffer, // used to update the gpu buffer
}

@(private)
create_vertex_buffer :: proc(renderer: Renderer, bounding_box: Rectangle) -> Buffer {
	vertices := convert_rectangle_to_vertices(renderer.window_dimensions, bounding_box)
	buffer_bytes, buffer_size, buffer_length := convert_vertices_to_bytes(vertices[:])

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

	return buffer
}

// TODO:  ndc will be in the shader! also move to buffer
// Convert a game rectangle into a vertex buffer quad
convert_rectangle_to_vertices :: proc(
	window_dimensions: Vector2,
	rectangle: Rectangle,
) -> [4]Vertex {
	top_left := Vector3 {
		x = f32(rectangle.x),
		y = f32(rectangle.y),
	}
	ndc1 := convert_position_to_ndc(window_dimensions, top_left)
	uv1 := Vector2 {
		x = 0.0,
		y = 0.0,
	}

	top_right := Vector3 {
		x = f32(rectangle.x + rectangle.width),
		y = f32(rectangle.y),
	}
	ndc2 := convert_position_to_ndc(window_dimensions, top_right)
	uv2 := Vector2 {
		x = 1.0,
		y = 0.0,
	}

	bottom_left := Vector3 {
		x = f32(rectangle.x),
		y = f32(rectangle.y + rectangle.height),
	}
	ndc3 := convert_position_to_ndc(window_dimensions, bottom_left)
	uv3 := Vector2 {
		x = 0.0,
		y = 1.0,
	}

	bottom_right := Vector3 {
		x = f32(rectangle.x + rectangle.width),
		y = f32(rectangle.y + rectangle.height),
	}
	ndc4 := convert_position_to_ndc(window_dimensions, bottom_right)
	uv4 := Vector2 {
		x = 1.0,
		y = 1.0,
	}

	return [4]Vertex{{ndc1, uv1}, {ndc2, uv2}, {ndc3, uv3}, {ndc4, uv4}}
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
destroy_buffer :: proc(renderer: Renderer, buffer: Buffer) {
	sdl.ReleaseGPUBuffer(renderer.device, buffer.gpu_buffer)
	sdl.ReleaseGPUTransferBuffer(renderer.device, buffer.transfer_buffer)
}
