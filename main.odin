package main

import _ "core:image/png"
import "core:mem"
import "gpu"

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

	renderer := gpu.renderer_init()
	defer gpu.renderer_destroy(&renderer)

	pipeline := gpu.pipeline_init(&renderer, vertex_file, fragment_file)
	defer gpu.pipeline_destroy(&renderer, &pipeline)

	vertices := [3]gpu.Vertex {
		{position = {x = -1.0, y = -1.0, z = 0.0}},
		{position = {x = 0.0, y = 1.0, z = 0.0}},
		{position = {x = 1.0, y = -1.0, z = 0.0}},
	}
	vertex_buffer := gpu.buffer_upload(&renderer, vertices[:])
	defer gpu.buffer_destroy(&renderer, &vertex_buffer)

	// do image stuff

	filepath := "./images/test.png"
	texture := gpu.texture_create(&renderer, filepath)
	defer gpu.texture_destroy(&renderer, &texture)

	clear_color := gpu.Color{0.0, 0.0, 0.0, 1.0}
	event: gpu.Event

	game_loop: for {
		// TODO use getkeyboardstate instead
		for gpu.event_poll(&event) {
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

		frame := gpu.frame_begin(&renderer, &pipeline, clear_color)
		gpu.buffer_draw(&frame, &vertex_buffer)
		gpu.frame_end(&frame)
	}
}
