package main

import "core:fmt"
import "core:math"
import sdl "vendor:sdl3"

WINDOW_WIDTH :: 640
WINDOW_HEIGHT :: 480

NUM_POINTS :: 500
MIN_PIXELS_PER_SECOND :: 30
MAX_PIXELS_PER_SECOND :: 60

main :: proc() {
	meta_ok := sdl.SetAppMetadata("Example Walkthrough", "1.0", "com.example.walkthrough")

	init_ok := sdl.Init({.VIDEO})
	defer sdl.Quit()

	if !meta_ok || !init_ok {
		fmt.eprintln("Failed to initialize")
		return
	}

	window: ^sdl.Window
	renderer: ^sdl.Renderer

	points: [NUM_POINTS]sdl.FPoint
	point_speeds: [NUM_POINTS]f32

	scale := sdl.GetDisplayContentScale(sdl.GetPrimaryDisplay())
	size := [2]i32{i32(WINDOW_WIDTH * scale), i32(WINDOW_HEIGHT * scale)}

	window_and_renderer_ok := sdl.CreateWindowAndRenderer(
		"Example Walkthrough",
		size.x,
		size.y,
		{.RESIZABLE},
		&window,
		&renderer,
	)

	if !window_and_renderer_ok {
		// sdl.Log("Couldn't create window/renderer: %s", sdl.GetError())
		fmt.eprintfln("Couldn't create window/renderer: %s", sdl.GetError())
		return
	}

	sdl.SetRenderLogicalPresentation(renderer, WINDOW_WIDTH, WINDOW_HEIGHT, .LETTERBOX)

	defer sdl.DestroyWindow(window)
	defer sdl.DestroyRenderer(renderer)

	for &point, index in points {
		point.x = sdl.randf() * f32(WINDOW_WIDTH)
		point.y = sdl.randf() * f32(WINDOW_HEIGHT)
		point_speeds[index] =
			MIN_PIXELS_PER_SECOND + (sdl.randf() * (MAX_PIXELS_PER_SECOND - MIN_PIXELS_PER_SECOND))
	}

	last_time := sdl.GetTicks()

	main_loop: for {
		// free_all(context.temp_allocator)

		for e: sdl.Event; sdl.PollEvent(&e); {
			#partial switch e.type {
			case .QUIT:
				break main_loop
			}
		}

		now := sdl.GetTicks()
		elapsed := f32(now - last_time) / 1000.0

		for &point, index in points {
			distance := elapsed * point_speeds[index]
			point.x += distance
			point.y += distance

			if (point.x >= WINDOW_WIDTH) || (point.y >= WINDOW_HEIGHT) {
				if sdl.rand(2) == 1 {
					point.x = sdl.randf() * f32(WINDOW_WIDTH)
					point.y = 0
				} else {
					point.x = 0
					point.y = sdl.randf() * f32(WINDOW_HEIGHT)
				}
			}

			point_speeds[index] =
				MIN_PIXELS_PER_SECOND +
				(sdl.randf() * (MAX_PIXELS_PER_SECOND - MIN_PIXELS_PER_SECOND))
		}

		last_time = now

		// sdl.SetRenderDrawColor(renderer, 33, 33, 33, sdl.ALPHA_OPAQUE)
		sdl.SetRenderDrawColor(renderer, 0, 0, 0, sdl.ALPHA_OPAQUE)
		sdl.RenderClear(renderer)

		sdl.SetRenderDrawColor(renderer, 255, 255, 255, sdl.ALPHA_OPAQUE) /* white, full alpha */
		sdl.RenderPoints(renderer, raw_data(points[:]), len(points)) /* draw all the points! */

		/* You can also draw single points with sdl.RenderPoint(), but it's
       cheaper (sometimes significantly so) to do them all at once. */

		sdl.RenderPresent(renderer)
	}
}
