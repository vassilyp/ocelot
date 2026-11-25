package gpu

import sdl "vendor:sdl3"

Event :: sdl.Event

event_poll :: proc(event: ^Event) -> bool {
	return sdl.PollEvent(event)
}
