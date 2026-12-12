package gpu

import "core:fmt"
import sdl "vendor:sdl3"

WINDOW_WIDTH :: 860
WINDOW_HEIGHT :: 480

Renderer :: struct {
	device:            ^sdl.GPUDevice,
	window:            ^sdl.Window,
	window_dimensions: Vector2,
	sprite_buffer:     Buffer,
}

renderer_create :: proc() -> Renderer {
	init_ok := sdl.Init({.VIDEO})
	fmt.assertf(init_ok, "Init failed: %s", sdl.GetError())

	metadataSet := sdl.SetAppMetadata("Ocelot", "version 0.0", "ocelot")
	fmt.assertf(metadataSet, "couldn't set metadata: %s", sdl.GetError())

	window := sdl.CreateWindow(
		"SDL Window",
		WINDOW_WIDTH,
		WINDOW_HEIGHT,
		sdl.WindowFlags{.RESIZABLE},
	)
	fmt.assertf(window != nil, "CreateWindow failed: %s", sdl.GetError())

	gpu_device := sdl.CreateGPUDevice(sdl.GPUShaderFormat{.SPIRV, .MSL, .METALLIB}, true, nil)
	fmt.assertf(gpu_device != nil, "CreateGPUDevice failed: %s", sdl.GetError())

	window_claimed := sdl.ClaimWindowForGPUDevice(gpu_device, window)
	fmt.assertf(window_claimed, "ClaimWindowForGPUDevice failed: %s", sdl.GetError())

	renderer := Renderer {
		device            = gpu_device,
		window            = window,
		window_dimensions = {WINDOW_WIDTH, WINDOW_HEIGHT},
	}

	// create sprite buffer for all 2D sprites to share
	empty_vertices := [4]Vertex{}
	buffer := create_buffer(renderer, empty_vertices[:])
	renderer.sprite_buffer = buffer

	return renderer
}

renderer_destroy :: proc(renderer: Renderer) {
	sdl.ReleaseWindowFromGPUDevice(renderer.device, renderer.window)
	sdl.DestroyGPUDevice(renderer.device)
	sdl.DestroyWindow(renderer.window)
	sdl.Quit()
}
