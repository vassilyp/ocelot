package gpu

import "core:fmt"
import sdl "vendor:sdl3"


Pipeline :: struct {
	pipeline: ^sdl.GPUGraphicsPipeline,
}

pipeline_init :: proc(renderer: ^Renderer, vertex_file, fragment_file: string) -> Pipeline {
	vertex_shader, vert_err := shader_create(renderer.device, vertex_file, .VERTEX, 0, 0, 0, 0)
	fmt.assertf(vert_err == Error.None, "Load shader failed: %v", vert_err)

	fragment_shader, frag_err := shader_create(
		renderer.device,
		fragment_file,
		.FRAGMENT,
		0,
		0,
		0,
		0,
	)
	fmt.assertf(frag_err == Error.None, "Load shader failed: %v", frag_err)

	vertex_buffer_description := []sdl.GPUVertexBufferDescription {
		{slot = 0, pitch = size_of(Vertex), input_rate = .VERTEX},
	}
	vertex_attributes := []sdl.GPUVertexAttribute {
		{location = 0, buffer_slot = 0, format = .FLOAT3, offset = 0},
		{location = 1, buffer_slot = 0, format = .FLOAT2, offset = size_of(Vector3)},
	}
	color_target_descriptions := []sdl.GPUColorTargetDescription {
		{format = sdl.GetGPUSwapchainTextureFormat(renderer.device, renderer.window)},
	}

	pipeline_create_info := sdl.GPUGraphicsPipelineCreateInfo {
		vertex_shader = vertex_shader,
		fragment_shader = fragment_shader,
		vertex_input_state = {
			vertex_buffer_descriptions = raw_data(vertex_buffer_description),
			num_vertex_buffers = 1,
			vertex_attributes = raw_data(vertex_attributes),
			num_vertex_attributes = 2,
		},
		primitive_type = .TRIANGLELIST,
		rasterizer_state = {fill_mode = sdl.GPUFillMode.FILL},
		target_info = sdl.GPUGraphicsPipelineTargetInfo {
			num_color_targets = 1,
			color_target_descriptions = raw_data(color_target_descriptions),
		},
	}

	pipeline := sdl.CreateGPUGraphicsPipeline(renderer.device, pipeline_create_info)
	fmt.assertf(pipeline != nil, "Couldn't create pipeline: %s", sdl.GetError())

	sdl.ReleaseGPUShader(renderer.device, vertex_shader)
	sdl.ReleaseGPUShader(renderer.device, fragment_shader)

	return Pipeline{pipeline = pipeline}
}


pipeline_destroy :: proc(renderer: ^Renderer, pipeline: ^Pipeline) {
	sdl.ReleaseGPUGraphicsPipeline(renderer.device, pipeline.pipeline)
}
