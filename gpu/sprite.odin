package gpu

Sprite :: struct {
	// TODO: keep rectangle, buffer is private??
	vertex_buffer: Buffer,
	texture:       Texture,
	bounding_box:  Rectangle,
}

sprite_create :: proc(renderer: Renderer, bounding_box: Rectangle, texture: Texture) -> Sprite {
	vertices := rectangle_to_quad(renderer.window_dimensions, bounding_box)

	vertex_buffer := buffer_vertex_create(renderer, vertices[:])

	sprite := Sprite {
		vertex_buffer = vertex_buffer,
		texture       = texture,
	}

	return sprite
}

sprite_destroy :: proc(renderer: Renderer, sprite: Sprite) {
	buffer_destroy(renderer, sprite.vertex_buffer)
}

// TODO: this is more of a sprite thing + ndc will be in the shader!
// Convert a game rectangle into a vertex buffer quad
rectangle_to_quad :: proc(window_dimensions: Vector2, rectangle: Rectangle) -> [4]Vertex {

	top_left := Vector3 {
		x = f32(rectangle.x),
		y = f32(rectangle.y),
	}
	ndc1 := position_to_ndc(window_dimensions, top_left)
	uv1 := Vector2 {
		x = 0.0,
		y = 0.0,
	}

	top_right := Vector3 {
		x = f32(rectangle.x + rectangle.width),
		y = f32(rectangle.y),
	}
	ndc2 := position_to_ndc(window_dimensions, top_right)
	uv2 := Vector2 {
		x = 1.0,
		y = 0.0,
	}

	bottom_left := Vector3 {
		x = f32(rectangle.x),
		y = f32(rectangle.y + rectangle.height),
	}
	ndc3 := position_to_ndc(window_dimensions, bottom_left)
	uv3 := Vector2 {
		x = 0.0,
		y = 1.0,
	}

	bottom_right := Vector3 {
		x = f32(rectangle.x + rectangle.width),
		y = f32(rectangle.y + rectangle.height),
	}
	ndc4 := position_to_ndc(window_dimensions, bottom_right)
	uv4 := Vector2 {
		x = 1.0,
		y = 1.0,
	}

	return [4]Vertex{{ndc1, uv1}, {ndc2, uv2}, {ndc3, uv3}, {ndc4, uv4}}
}
