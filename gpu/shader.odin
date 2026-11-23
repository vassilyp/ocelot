package gpu

import sdl "vendor:sdl3"

Error :: enum {
	None,
	No_GPU_Format,
}

ShaderStage :: sdl.GPUShaderStage

load_shader :: proc(
	device: ^sdl.GPUDevice,
	shader_contents: string,
	shader_stage: ShaderStage,
	sampler_count: u32,
	uniform_buffer_count: u32,
	storage_buffer_count: u32,
	storage_texture_count: u32,
) -> (
	^sdl.GPUShader,
	Error,
) {

	formats := sdl.GetGPUShaderFormats(device)
	format := sdl.GPUShaderFormat{.PRIVATE}
	entrypoint := ""
	switch {
	case .SPIRV in formats:
		format = {.SPIRV}
		entrypoint = "main"
	case .MSL in formats:
		format = {.MSL}
		entrypoint = "main0"
	case .DXIL in formats:
		format = {.DXIL}
		entrypoint = "main"
	case:
		return nil, .No_GPU_Format
	}

	shader_info := sdl.GPUShaderCreateInfo {
		code                 = raw_data(shader_contents),
		code_size            = len(shader_contents),
		format               = format,
		stage                = shader_stage,
		num_samplers         = sampler_count,
		num_storage_textures = storage_texture_count,
		num_storage_buffers  = storage_buffer_count,
		num_uniform_buffers  = uniform_buffer_count,
	}

	shader := sdl.CreateGPUShader(device, shader_info)

	free_all(context.temp_allocator)

	return shader, nil
}
