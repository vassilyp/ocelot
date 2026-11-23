package gpu

Color :: distinct [4]f32

Vector3 :: struct {
	x, y, z: f32,
}

Vertex :: struct {
	position: Vector3,
}
