extends SceneTree
## Draws the app icon from the game's own art, so both change together.
##
##   godot --path GameProject --script res://tests/render_icon.gd -- <output file>

const SIZE: int = 1024


func _initialize() -> void:
	await process_frame
	root.unfocusable = true
	root.mouse_passthrough = true
	var viewport := SubViewport.new()
	viewport.size = Vector2i(SIZE, SIZE)
	viewport.msaa_2d = Viewport.MSAA_8X
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	viewport.add_child(Scenery.new())
	var bike: Motorcycle = load("res://scenes/bike/motorcycle.tscn").instantiate()
	bike.process_mode = Node.PROCESS_MODE_DISABLED
	bike.transform = Transform2D(-0.36, Vector2.ONE * 4.3, 0.0, Vector2(500, 560))
	viewport.add_child(bike)
	for i: int in 10:
		await process_frame
	await RenderingServer.frame_post_draw
	var image: Image = viewport.get_texture().get_image()
	# The App Store rejects icons with transparency.
	image.convert(Image.FORMAT_RGB8)
	image.save_png(OS.get_cmdline_user_args()[0])
	quit()


class Scenery:
	extends Node2D

	func _draw() -> void:
		var sky: SkyPalette = load("res://resources/skies/late.tres")
		draw_polygon([Vector2.ZERO, Vector2(1024, 0), Vector2(1024, 1024), Vector2(0, 1024)],
				[sky.top, sky.top, sky.horizon, sky.horizon])
		# More points than draw_circle uses, because this one is very large.
		var disc: PackedVector2Array = []
		for i: int in 256:
			disc.append(Vector2(560, 430) + Vector2.from_angle(TAU * i / 256.0) * 330.0)
		draw_colored_polygon(disc, sky.sun)
		draw_colored_polygon([Vector2(0, 640), Vector2(220, 520), Vector2(420, 650),
				Vector2(760, 470), Vector2(1024, 610), Vector2(1024, 1024), Vector2(0, 1024)],
				sky.ridges[1])
		var slope: float = tan(0.36)
		draw_colored_polygon([Vector2(0, 890 + slope * 500.0), Vector2(1024, 890 - slope * 524.0),
				Vector2(1024, 1024), Vector2(0, 1024 + 60)], Terrain.GROUND)
