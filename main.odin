package main

import "core:mem"
import "gpu"
import sdl "vendor:sdl3"

vertex_file :: string(#load("shaders/compiled/triangle.vert.msl"))
fragment_file :: string(#load("shaders/compiled/triangle.frag.msl"))

main :: proc() {
	when ODIN_DEBUG {
		track: mem.Tracking_Allocator
		mem.tracking_allocator_init(&track, context.allocator)
		defer mem.tracking_allocator_destroy(&track)

		context.allocator = mem.tracking_allocator(&track)
		defer report_leaks(track)
	}

	renderer := gpu.init_renderer()
	defer gpu.destroy_renderer(&renderer)

	pipeline := gpu.init_pipeline(&renderer, vertex_file, fragment_file)
	defer gpu.destroy_pipeline(&renderer, &pipeline)

	// "GAME CODE"

	event: sdl.Event

	clear_color := gpu.Color{0.0, 0.0, 0.0, 1.0}

	vertices := [3]gpu.Vertex {
		{position = {x = -1.0, y = -1.0, z = 0.0}},
		{position = {x = 0.0, y = 1.0, z = 0.0}},
		{position = {x = 1.0, y = -1.0, z = 0.0}},
	}

	vertex_buffer := gpu.upload_buffer(&renderer, vertices[:])

	game_loop: for {
		for sdl.PollEvent(&event) {
			if event.type == .QUIT {
				break game_loop
			}

			if event.type == .KEY_DOWN {
				#partial switch event.key.scancode {
				case .ESCAPE:
					break game_loop
				case .UP:
					clear_color = gpu.Color{1.0, 0.0, 0.0, 1.0}
				}
			} else if event.type == .KEY_UP {
				#partial switch event.key.scancode {
				case .UP:
					clear_color = gpu.Color{0.0, 0.0, 0.0, 1.0}
				}
			}
		}

		frame := gpu.begin_frame(&renderer, &pipeline, clear_color)

		gpu.draw_buffer(&frame, &vertex_buffer)

		gpu.end_frame(&frame)
	}
}
