package main

import "core:mem"
import "gpu"

// triangle_vertex_file :: string(#load("shaders/compiled/triangle.vert.msl"))
// triangle_fragment_file :: string(#load("shaders/compiled/triangle.frag.msl"))

image_vertex_file :: string(#load("shaders/compiled/dog.vert.msl"))
image_fragment_file :: string(#load("shaders/compiled/dog.frag.msl"))

main :: proc() {
	when ODIN_DEBUG {
		track: mem.Tracking_Allocator
		mem.tracking_allocator_init(&track, context.allocator)
		defer mem.tracking_allocator_destroy(&track)

		context.allocator = mem.tracking_allocator(&track)
		defer report_leaks(track)
	}

	renderer := gpu.renderer_init()
	defer gpu.renderer_destroy(&renderer)

	// IMAGE STUFF

	texture := gpu.texture_upload(&renderer, "./images/test.png")
	defer gpu.texture_destroy(&renderer, &texture)

	image_pipeline := gpu.pipeline_init(
		&renderer,
		image_vertex_file,
		image_fragment_file,
		gpu.ShaderInfo{},
		gpu.ShaderInfo{1, 0, 0, 0},
	)
	defer gpu.pipeline_destroy(&renderer, &image_pipeline)

	clear_color := gpu.Color{0.0, 0.0, 0.0, 1.0}

	vertices := [6]gpu.Vertex {
		// bottom left triangle
		{position = {x = -1.0, y = -1.0, z = 0.0}, uv = {x = 0, y = 1}}, // BL
		{position = {x = -1.0, y = 1.0, z = 0.0}, uv = {x = 0, y = 0}}, // TL
		{position = {x = 1.0, y = -1.0, z = 0.0}, uv = {x = 1, y = 1}}, // BR
		// top right triangle
		{position = {x = 1.0, y = -1.0, z = 0.0}, uv = {x = 1, y = 1}}, // BR
		{position = {x = -1.0, y = 1.0, z = 0.0}, uv = {x = 0, y = 0}}, // TL
		{position = {x = 1.0, y = 1.0, z = 0.0}, uv = {x = 1, y = 0}}, // TR
	}
	vertex_buffer := gpu.buffer_upload(&renderer, vertices[:], &texture)
	defer gpu.buffer_destroy(&renderer, &vertex_buffer)

	game_loop: for {
		if !gpu.is_running() {
			break game_loop
		}

		if gpu.is_key_down(.UP) {
			clear_color = gpu.Color{1.0, 0.0, 0.0, 1.0}
		} else {
			clear_color = gpu.Color{0.0, 0.0, 0.0, 1.0}
		}

		if gpu.is_key_down(.ESCAPE) {
			break game_loop
		}

		frame := gpu.frame_begin(&renderer, &image_pipeline, clear_color)
		gpu.sprite_draw(&frame, &vertex_buffer, &texture)
		gpu.frame_end(&frame)
	}
}
