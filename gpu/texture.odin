package gpu

import "core:fmt"
import "core:mem"
import "core:strings"
import sdl "vendor:sdl3"

Texture :: struct {
	gpu_texture: ^sdl.GPUTexture,
	gpu_sampler: ^sdl.GPUSampler,
	width:       u32,
	height:      u32,
}

@(private)
create_texture :: proc(renderer: Renderer, filename: string) -> Texture {
	surface := sdl.LoadPNG(strings.clone_to_cstring(filename, context.temp_allocator))
	fmt.assertf(surface != nil, "couldn't create surface: %s", sdl.GetError())

	width := u32(surface.w)
	height := u32(surface.h)

	texture := sdl.CreateGPUTexture(
	renderer.device,
	{
		type                 = .D2, /**< The base dimensionality of the texture. */
		format               = .R8G8B8A8_UNORM, /**< The pixel format of the texture. */
		usage                = {
			.SAMPLER,
		}, /**< How the texture is intended to be used by the client. */
		width                = width, /**< The width of the texture. */
		height               = height, /**< The height of the texture. */
		layer_count_or_depth = 1, /**< This value is treated as a layer count on 2D array textures, and as a depth value on 3D textures. */
		num_levels           = 1, /**< The number of mip levels in the texture. */
	},
	)
	fmt.assertf(texture != nil, "couldn't create texture: %s", sdl.GetError())

	transfer_buffer := sdl.CreateGPUTransferBuffer(
		renderer.device,
		{usage = .UPLOAD, size = width * height * 4},
	)
	fmt.assertf(transfer_buffer != nil, "couldn't create transfer buffer: %s", sdl.GetError())

	transfer_buffer_address := sdl.MapGPUTransferBuffer(renderer.device, transfer_buffer, false)
	fmt.assertf(transfer_buffer_address != nil, "couldn't map transfer buffer: %s", sdl.GetError())

	mem.copy(transfer_buffer_address, surface.pixels, int(width * height * 4))

	sdl.UnmapGPUTransferBuffer(renderer.device, transfer_buffer)

	command_buffer := sdl.AcquireGPUCommandBuffer(renderer.device)
	fmt.assertf(command_buffer != nil, "couldn't acquire command buffer: %s", sdl.GetError())

	copy_pass := sdl.BeginGPUCopyPass(command_buffer)
	fmt.assertf(copy_pass != nil, "couldn't begin copy pass: %s", sdl.GetError())

	sdl.UploadToGPUTexture(
		copy_pass,
		{
			transfer_buffer = transfer_buffer, /**< The transfer buffer used in the transfer operation. */
			pixels_per_row  = width, /**< The number of pixels from one row to the next. */
			rows_per_layer  = height, /**< The number of rows from one layer/depth-slice to the next. */
		},
		{
			texture   = texture, /**< The texture used in the copy operation. */
			mip_level = 0, /**< The mip level index to transfer. */
			w         = width, /**< The width of the region. */
			h         = height, /**< The height of the region. */
			d         = 1, /**< The depth of the region. DO NOT LEAVE 0 */
		},
		false, // cycling optimization -> leave false
	)

	sdl.EndGPUCopyPass(copy_pass)

	fmt.assertf(
		sdl.SubmitGPUCommandBuffer(command_buffer),
		"couldn't submit command buffer: %s",
		sdl.GetError(),
	)

	sdl.ReleaseGPUTransferBuffer(renderer.device, transfer_buffer)
	sdl.DestroySurface(surface)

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

	return Texture{gpu_texture = texture, gpu_sampler = sampler, width = width, height = height}
}

@(private)
destroy_texture :: proc(renderer: Renderer, texture: Texture) {
	sdl.ReleaseGPUTexture(renderer.device, texture.gpu_texture)
	sdl.ReleaseGPUSampler(renderer.device, texture.gpu_sampler)
}
