package gpu

import "core:testing"

@(test)
test_position_to_ndc :: proc(t: ^testing.T) {
	Testcase :: struct {
		input:  Vector3,
		output: Vector3,
	}

	window_dimensions := Vector2 {
		x = 100,
		y = 250,
	}

	cases := []Testcase {
		{input = {x = 0, y = 0}, output = {x = -1, y = 1}}, // top left
		{input = {x = 100, y = 250}, output = {x = 1, y = -1}}, // bottom right
		{input = {x = 50, y = 125}, output = {x = 0, y = 0}},
	}

	for test in cases {
		testing.expect(
			t,
			abs(test.output.x - convert_position_to_ndc(window_dimensions, test.input).x) < 0.001,
			"incorrect u",
		)
		testing.expect(
			t,
			abs(test.output.y - convert_position_to_ndc(window_dimensions, test.input).y) < 0.001,
			"incorrect v",
		)
	}
}
