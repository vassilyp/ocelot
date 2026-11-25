package gpu

import "core:fmt"
import "core:strings"
import sdl "vendor:sdl3"
import sdlimg "vendor:sdl3/image"

Texture :: struct {
	texture: ^sdl.GPUTexture,
	sampler: ^sdl.GPUSampler,
}

texture_create :: proc(renderer: ^Renderer, filename: string) -> Texture {
	command_buffer := sdl.AcquireGPUCommandBuffer(renderer.device)
	fmt.assertf(command_buffer != nil, "couldn't acquire command buffer: %s", sdl.GetError())

	copy_pass := sdl.BeginGPUCopyPass(command_buffer)
	fmt.assertf(copy_pass != nil, "couldn't begin copy pass: %s", sdl.GetError())
	// TODO defer delete

	// sdl.LoadPNG

	image_width, image_height: i32 = 0, 0
	texture := sdlimg.LoadGPUTexture(
		renderer.device,
		copy_pass,
		strings.clone_to_cstring(filename, context.temp_allocator),
		&image_width,
		&image_height,
	)
	fmt.assertf(texture != nil, "couldn't load gpu texture: %s", sdl.GetError())

	sampler := sdl.CreateGPUSampler(
	renderer.device,
	sdl.GPUSamplerCreateInfo {
		min_filter     = .LINEAR,
		mag_filter     = .LINEAR,
		address_mode_u = .CLAMP_TO_EDGE,
		address_mode_v = .CLAMP_TO_EDGE,
		address_mode_w = .CLAMP_TO_EDGE, // doesn't matter except for 3D
	},
	)

	return Texture{texture = texture, sampler = sampler}
}

texture_destroy :: proc(renderer: ^Renderer, texture: ^Texture) {
	sdl.ReleaseGPUTexture(renderer.device, texture.texture)
}
