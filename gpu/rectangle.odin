package gpu

// TODO: figure out this abstraction

Rectangle :: struct {
	x:      int,
	y:      int,
	width:  int,
	height: int,
}

rectangle_to_quad :: proc(
	window_dimensions: Vector2,
	x_start, y_start, width, height: int,
) -> [4]Vertex {

	tl := Vector3 {
		x = f32(x_start),
		y = f32(y_start),
	}
	uv1 := position_to_ndc(window_dimensions, tl)

	tr := Vector3 {
		x = f32(x_start + width),
		y = f32(y_start),
	}
	uv2 := position_to_ndc(window_dimensions, tr)

	bl := Vector3 {
		x = f32(x_start),
		y = f32(y_start + height),
	}
	uv3 := position_to_ndc(window_dimensions, bl)

	br := Vector3 {
		x = f32(x_start + width),
		y = f32(y_start + height),
	}
	uv4 := position_to_ndc(window_dimensions, br)


	return [4]Vertex{{tl, uv1}, {tr, uv2}, {bl, uv3}, {br, uv4}}
}
