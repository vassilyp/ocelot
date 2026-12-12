package gpu

import sdl "vendor:sdl3"

Sprite :: struct {
	texture:      Texture,
	bounding_box: Rectangle, // world position
}

create_sprite :: proc(renderer: Renderer, image_path: string, bounding_box: Rectangle) -> Sprite {
	texture := create_texture(renderer, "./images/test.png")
	sprite := Sprite {
		texture      = texture,
		bounding_box = bounding_box,
	}

	return sprite
}

sprite_destroy :: proc(renderer: Renderer, sprite: Sprite) {
	destroy_texture(renderer, sprite.texture)
}

sprite_draw :: proc(renderer: Renderer, frame: Frame, sprite: Sprite) {
	vertices := convert_rectangle_to_quad(renderer.window_dimensions, sprite.bounding_box)
	// TODO: only one command buffer submit!
	update_gpu_buffer(renderer, renderer.sprite_buffer, vertices[:])

	sampler_binding := []sdl.GPUTextureSamplerBinding {
		{texture = sprite.texture.gpu_texture, sampler = sprite.texture.gpu_sampler},
	}

	bindings := []sdl.GPUBufferBinding{{buffer = renderer.sprite_buffer.gpu_buffer, offset = 0}}
	sdl.BindGPUVertexBuffers(frame.render_pass, 0, raw_data(bindings), u32(len(bindings)))

	sdl.BindGPUFragmentSamplers(
		frame.render_pass,
		0,
		raw_data(sampler_binding),
		u32(len(sampler_binding)),
	)
	sdl.DrawGPUPrimitives(frame.render_pass, renderer.sprite_buffer.num_vertices, 1, 0, 0)
}

// TODO: this is more of a sprite thing + ndc will be in the shader!
// Convert a game rectangle into a vertex buffer quad
convert_rectangle_to_quad :: proc(window_dimensions: Vector2, rectangle: Rectangle) -> [4]Vertex {
	top_left := Vector3 {
		x = f32(rectangle.x),
		y = f32(rectangle.y),
	}
	ndc1 := convert_position_to_ndc(window_dimensions, top_left)
	uv1 := Vector2 {
		x = 0.0,
		y = 0.0,
	}

	top_right := Vector3 {
		x = f32(rectangle.x + rectangle.width),
		y = f32(rectangle.y),
	}
	ndc2 := convert_position_to_ndc(window_dimensions, top_right)
	uv2 := Vector2 {
		x = 1.0,
		y = 0.0,
	}

	bottom_left := Vector3 {
		x = f32(rectangle.x),
		y = f32(rectangle.y + rectangle.height),
	}
	ndc3 := convert_position_to_ndc(window_dimensions, bottom_left)
	uv3 := Vector2 {
		x = 0.0,
		y = 1.0,
	}

	bottom_right := Vector3 {
		x = f32(rectangle.x + rectangle.width),
		y = f32(rectangle.y + rectangle.height),
	}
	ndc4 := convert_position_to_ndc(window_dimensions, bottom_right)
	uv4 := Vector2 {
		x = 1.0,
		y = 1.0,
	}

	return [4]Vertex{{ndc1, uv1}, {ndc2, uv2}, {ndc3, uv3}, {ndc4, uv4}}
}
