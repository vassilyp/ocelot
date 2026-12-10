package main

import "core:mem"
import "gpu"

image_vertex_file :: string(#load("shaders/compiled/textured_quad.vert.msl"))
image_fragment_file :: string(#load("shaders/compiled/textured_quad.frag.msl"))

main :: proc() {
	when ODIN_DEBUG {
		track: mem.Tracking_Allocator
		mem.tracking_allocator_init(&track, context.allocator)
		defer mem.tracking_allocator_destroy(&track)

		context.allocator = mem.tracking_allocator(&track)
		defer report_leaks(track)
	}

	renderer := gpu.renderer_create()
	defer gpu.renderer_destroy(renderer)

	texture := gpu.texture_create(renderer, "./images/test.png")
	defer gpu.texture_destroy(renderer, texture)

	image_pipeline := gpu.pipeline_create(
		renderer,
		image_vertex_file,
		image_fragment_file,
		gpu.ShaderInfo{},
		gpu.ShaderInfo{1, 0, 0, 0},
	)
	defer gpu.pipeline_destroy(renderer, image_pipeline)

	texture_rectangle := gpu.Rectangle {
		x      = 0,
		y      = 0,
		width  = 800,
		height = 600,
	}

	test_sprite := gpu.sprite_create(renderer, texture_rectangle, texture)

	game_loop: for {
		// NOTE: this call is needed to flush events
		if !gpu.is_running() {
			break game_loop
		}

		if gpu.is_key_down(.ESCAPE) {
			break game_loop
		}
		//       else if gpu.is_key_down(.LEFT) {
		// 	test
		// }

		frame := gpu.frame_begin(renderer)
		sprite_queue := []gpu.Sprite{test_sprite}
		gpu.frame_end(frame, image_pipeline, sprite_queue)
	}
}
