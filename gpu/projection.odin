package gpu

// TODO: use a matrix in the shader instead
position_to_ndc :: proc(window_dimensions: Vector2, position: Vector3) -> Vector2 {
	u: f32 = ((position.x / f32(window_dimensions.x)) - 0.5) * 2

	// flipped because v goes bottom up whereas y goes top down
	v: f32 = -1 * ((position.y / f32(window_dimensions.y)) - 0.5) * 2

	return Vector2{x = u, y = v}
}
