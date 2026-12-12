package gpu

import "core:fmt"
import sdl "vendor:sdl3"


Pipeline :: struct {
	gpu_pipeline: ^sdl.GPUGraphicsPipeline,
}

ShaderInfo :: struct {
	sampler_count:         u32,
	uniform_buffer_count:  u32,
	storage_buffer_count:  u32,
	storage_texture_count: u32,
}

create_pipeline :: proc(
	renderer: Renderer,
	vertex_file, fragment_file: string,
	vertex_shader_info: ShaderInfo,
	fragment_shader_info: ShaderInfo,
) -> Pipeline {
	vertex_shader, vert_err := create_shader(
		renderer.device,
		vertex_file,
		.VERTEX,
		vertex_shader_info.sampler_count,
		vertex_shader_info.uniform_buffer_count,
		vertex_shader_info.storage_buffer_count,
		vertex_shader_info.storage_texture_count,
	)
	fmt.assertf(vert_err == Error.None, "Load shader failed: %v", vert_err)

	fragment_shader, frag_err := create_shader(
		renderer.device,
		fragment_file,
		.FRAGMENT,
		fragment_shader_info.sampler_count,
		fragment_shader_info.uniform_buffer_count,
		fragment_shader_info.storage_buffer_count,
		fragment_shader_info.storage_texture_count,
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
		{
			format = sdl.GetGPUSwapchainTextureFormat(renderer.device, renderer.window),
			blend_state = {
				enable_blend          = true,
				// out.rgb = (src.rgb * [src_color_factor]) [color_blend_op] (dst.rgb * dst_color_factor)
				src_color_blendfactor = .SRC_ALPHA,
				dst_color_blendfactor = .ONE_MINUS_SRC_ALPHA,
				color_blend_op        = .ADD,
				// out.a = (src.a * [src_alpha_factor]) [alpha_blend_op] (dst.a * dst_alpha_factor)
				src_alpha_blendfactor = .ONE,
				dst_alpha_blendfactor = .ONE_MINUS_SRC_ALPHA,
				alpha_blend_op        = .ADD,
			},
		},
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
		primitive_type = .TRIANGLESTRIP,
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

	return Pipeline{gpu_pipeline = pipeline}
}


destroy_pipeline :: proc(renderer: Renderer, pipeline: Pipeline) {
	sdl.ReleaseGPUGraphicsPipeline(renderer.device, pipeline.gpu_pipeline)
}
