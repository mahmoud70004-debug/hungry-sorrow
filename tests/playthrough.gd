extends SceneTree
## Plays Phase 1 through the real controls and physics, start to end. Run:
##   tools/godot.sh --path . --fixed-fps 60 --script res://tests/playthrough.gd
## Add "-- --shots=DIR" (with a display) to save pictures on the way.

const LIMIT := 60 * 240
var game: Game
var shots := ""
var frames := 0


func _init() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shots="):
			shots = arg.trim_prefix("--shots=")
	# Draw only around pictures: software rendering is slow. This needs --fixed-fps,
	# and must go if the game ever uses GPU particles.
	RenderingServer.render_loop_enabled = false
	_run.call_deferred()


func _run() -> void:
	game = load("res://scenes/main/main.tscn").instantiate()
	root.add_child(game)
	await _wait(20)
	await _shot("00_title")
	_check(game.controls.size == game.size, "the controls cover the screen")
	game.start()
	game.controls.set_process(false)
	await _wait(200)
	await _shot("01_wake")

	# The loose wall must really block the way.
	await _go([Vector3(1.8, 0, -1.0), Vector3(5, 0, -3.2)])
	await _shot("02_tunnel")
	await _go([Vector3(7.4, 0, -6.8), Vector3(10.6, 0, -6.4)])
	_face(Vector3(12.0, -0.4, -6.6))
	await _wait(30)
	await _shot("03_alcove")
	await _go([Vector3(7.6, 0, -7.0), Vector3(6.6, 0, -10.6)])
	_face(game.wall.focus())
	await _wait(20)
	await _shot("04_wall")
	game.player.move_input = Vector2(0, 1)
	await _wait(180)
	_check(game.player.position.z > -12.4, "the wall blocks the way before digging")

	await _hold(game.wall, "05_digging", 6)
	_check(game.wall.is_done(), "the wall is dug through")
	await _go([Vector3(5.0, 0, -12.4), Vector3(3.4, 0, -13.6)])
	await _shot("06_through")
	await _go([Vector3(0, 0, -15.5), Vector3(-3.4, 0, -15.0), Vector3(-4.9, 0, -14.7)])
	_face(game.grave_soil.focus())
	await _wait(20)
	await _shot("07_grave_room")
	await _hold(game.grave_soil, "08_dig_up", 5)
	_check(game.grave.stage == Grave.Stage.PLANKS, "the coffin is uncovered")
	await _shot("09_coffin")
	await _hold(game.grave, "10_break", 3)
	_check(game.ended, "the creature has fed")
	await _shot("12_after")
	await _wait(60 * 30)
	_check(game.voice.has_said("end"), "the last line is said")

	# The way home stays open.
	await _go([Vector3(-3.4, 0, -15.0), Vector3(0, 0, -15.5), Vector3(3.4, 0, -13.6), Vector3(5.0, 0, -12.4), Vector3(6.6, 0, -10.6), Vector3(7.4, 0, -7.0), Vector3(5, 0, -3.2), Vector3(1.8, 0, -1.0), Vector3(-0.5, 0, 0.3)])
	print("PASS: Phase 1 plays from start to end in ", frames / 60, " game seconds")
	quit(0)


func _hold(target: Node, shot: String, at: int) -> void:
	var swings := [0]
	target.swung.connect(func(_p: Vector3) -> void: swings[0] += 1)
	var last := -1
	var body_shot := false
	while not target.is_done():
		_face(target.focus())
		game.controls.action_held = true
		var far: bool = game.player.camera.global_position.distance_to(target.focus()) > 1.5
		game.player.move_input = Vector2(0, 1.0 if far and target == game.wall else 0.0)
		await _wait(1)
		if swings[0] == at and last != at:
			await _shot(shot)
		if target == game.grave and game.grave.stage == Grave.Stage.BODY and not body_shot:
			body_shot = true
			game.controls.action_held = false
			await _wait(75)
			await _shot("11_open")
		last = swings[0]
	game.controls.action_held = false
	game.player.move_input = Vector2.ZERO


func _go(points: Array) -> void:
	for p: Vector3 in points:
		var tries := 0
		while Vector2(p.x - game.player.position.x, p.z - game.player.position.z).length() > 0.35:
			_face(Vector3(p.x, game.player.camera.global_position.y, p.z))
			game.player.move_input = Vector2(0, 1)
			await _wait(1)
			tries += 1
			if tries > 60 * 12:
				_check(false, "can crawl to %s, stuck at %s" % [p, game.player.position])
				return
	game.player.move_input = Vector2.ZERO


func _face(at: Vector3) -> void:
	var to := at - game.player.camera.global_position
	game.player.rotation.y = atan2(-to.x, -to.z)
	game.player._pitch = atan2(to.y, Vector2(to.x, to.z).length())


func _wait(count: int) -> void:
	for i in count:
		await physics_frame
		frames += 1
		if frames > LIMIT:
			_check(false, "finishes in time")
			return


func _shot(id: String) -> void:
	if shots == "":
		return
	RenderingServer.render_loop_enabled = true
	game.controls.queue_redraw()
	for i in 5:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [shots, id])
	RenderingServer.render_loop_enabled = false


func _check(ok: bool, what: String) -> void:
	print("ok: " if ok else "FAIL: ", what)
	if not ok:
		quit(1)
