package gpu

import sdl "vendor:sdl3"

is_running :: proc() -> bool {
	event := sdl.Event{}
	for sdl.PollEvent(&event) {
		if event.type == .QUIT {
			return false
		}
	}
	return true
}

Scancode :: sdl.Scancode

is_key_down :: proc(code: Scancode) -> bool {
	keyboard_state := sdl.GetKeyboardState(nil)
	return keyboard_state[int(code)]
}
