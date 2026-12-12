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

	renderer := gpu.create_renderer()
	defer gpu.destroy_renderer(renderer)

	image_pipeline := gpu.create_pipeline(
		renderer,
		image_vertex_file,
		image_fragment_file,
		gpu.ShaderInfo{},
		gpu.ShaderInfo{1, 0, 0, 0},
	)
	defer gpu.destroy_pipeline(renderer, image_pipeline)

	sprite_box := gpu.Rectangle {
		x      = 0,
		y      = 0,
		width  = 800,
		height = 600,
	}

	test_sprite := gpu.create_sprite(renderer, "./images/test.png", sprite_box)
	defer gpu.sprite_destroy(renderer, test_sprite)

	game_loop: for {
		// NOTE: this call is needed to flush events
		if !gpu.is_running() {
			break game_loop
		}

		if gpu.is_key_down(.ESCAPE) {
			break game_loop
		} else if gpu.is_key_down(.LEFT) {
			test_sprite.bounding_box.x -= 1
		} else if gpu.is_key_down(.RIGHT) {
			test_sprite.bounding_box.x += 1
		}

		frame := gpu.begin_frame(renderer, image_pipeline)
		gpu.sprite_draw(renderer, frame, test_sprite)
		gpu.end_frame(frame)
	}
}
