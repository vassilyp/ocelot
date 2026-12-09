package gpu

Color :: distinct [4]f32

Vector3 :: struct {
	x, y, z: f32,
}

Vector2 :: struct {
	x, y: f32,
}

Vertex :: struct {
	position: Vector3,
	uv:       Vector2,
}

Rectangle :: struct {
	x:      int,
	y:      int,
	width:  int,
	height: int,
}
