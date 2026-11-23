package gpu

import sdl "vendor:sdl3"

Event :: sdl.Event

PollEvent :: proc(event: ^Event) -> bool {
	return sdl.PollEvent(event)
}
