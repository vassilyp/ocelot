package gpu

Sprite :: struct {
	texture:      Texture,
	bounding_box: Rectangle, // world position
	buffer:       Buffer, // vertex buffer; contains position
}

create_sprite :: proc(renderer: Renderer, image_path: string, bounding_box: Rectangle) -> Sprite {
	texture := create_texture(renderer, "./images/test.png")
	buffer := create_vertex_buffer(renderer, bounding_box)

	sprite := Sprite {
		texture      = texture,
		bounding_box = bounding_box,
		buffer       = buffer,
	}

	return sprite
}

destroy_sprite :: proc(renderer: Renderer, sprite: Sprite) {
	destroy_texture(renderer, sprite.texture)
}
