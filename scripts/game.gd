class_name Game
extends Control
## Phase 1: wake, find the loose wall, dig through, dig up into one grave, feed.

const BUILD_INFO := "res://build_info.txt"
const SWING_TIME := 0.56
const PIXEL := 2

var player := Player.new()
var wall := DigSite.new()
var grave_soil := DigSite.new()
var grave := Grave.new()
var controls := Controls.new()
var voice := Monologue.new()
var started := false
var ended := false

var _world := Node3D.new()
var _screen := ShaderMaterial.new()
var _title := Label.new()
var _build := Label.new()
var _hint := Label.new()
var _swing := 0.0
var _clock := 0.0
var _sounds := {}
var _above := AudioStreamPlayer3D.new()
var _drone := AudioStreamPlayer.new()
var _above_next := 5.0
var _steps_left := 0
var _dirt := CPUParticles3D.new()


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_view()
	_build_world()
	_build_ui()
	print("Hungry Sorrow: project boots, ", _build.text)


func _build_view() -> void:
	var frame := SubViewportContainer.new()
	frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	frame.stretch = true
	frame.stretch_shrink = PIXEL
	frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_screen.shader = load("res://shaders/screen.gdshader")
	frame.material = _screen
	add_child(frame)
	var view := SubViewport.new()
	view.audio_listener_enable_3d = true
	view.handle_input_locally = false
	view.positional_shadow_atlas_size = 1024
	frame.add_child(view)
	view.add_child(_world)


func _build_world() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color.BLACK
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(1, 1, 0.9)
	env.ambient_light_energy = 0.03
	var holder := WorldEnvironment.new()
	holder.environment = env
	_world.add_child(holder)

	var grit: Texture2D = load("res://assets/textures/grit.png")
	var soil := _material(grit, Color(0.47, 0.45, 0.33), 0.8, 0.45, false)
	var bone := _material(grit, Color(0.8, 0.77, 0.6), 1.7, 0.0, true)
	var root := _material(grit, Color(0.34, 0.29, 0.2), 2.0, 0.1, true)
	var stone := _material(grit, Color(0.52, 0.52, 0.45), 0.9, 0.3, true)
	var wood := _material(grit, Color(0.66, 0.54, 0.36), 0.8, 0.0, true)
	var cloth := _material(grit, Color(0.85, 0.83, 0.72), 1.4, 0.0, true)
	var skin := _material(grit, Color(0.72, 0.7, 0.56), 2.2, 0.5, true)

	var mesh: ArrayMesh = load("res://assets/world/soil.res")
	MeshKit.instance(mesh, soil, _world)
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var faces := ConcavePolygonShape3D.new()
	faces.backface_collision = true
	faces.set_faces(mesh.get_faces())
	shape.shape = faces
	body.add_child(shape)
	_world.add_child(body)

	for pair: Array in [["wall", wall], ["grave", grave_soil]]:
		_world.add_child(pair[1])
		pair[1].setup(pair[0], soil)
		pair[1].swung.connect(_on_soil_swung)
	wall.finished.connect(func() -> void: _play("crumble", wall.focus(), 0.0); voice.say("through"))
	grave_soil.finished.connect(func() -> void: grave.uncover(); voice.say("wood"))
	_world.add_child(grave)
	grave.setup(wood, cloth, skin)
	grave.swung.connect(func(at: Vector3) -> void: _play("wood_%d" % randi_range(0, 1), at, 2.0); player.shake(0.8); _spill(at, 14))
	grave.opened.connect(func() -> void: _play("crumble", grave.focus(), -4.0); voice.say("open"))
	grave.bitten.connect(func(_left: int) -> void: _play("feed_%d" % randi_range(0, 1), grave.focus(), 0.0); player.shake(0.25))
	grave.finished.connect(_on_fed)

	_dress(bone, root, stone)
	_light(Vector3(2.3, 0.35, -1.3), 0.8, 4.6, true)
	_light(Vector3(6.6, 0.7, -5.9), 0.35, 3.4, false)
	_light(Vector3(6.9, 0.8, -9.8), 0.4, 3.2, false)
	_light(Vector3(12.3, 0.85, -5.2), 0.6, 3.6, false)
	_light(Vector3(0.6, 1.9, -15.6), 0.25, 3.2, false)
	_light(Vector3(-4.6, 2.2, -13.2), 0.65, 4.0, true)

	_world.add_child(player)
	player.position = Layout.START
	player.rotation.y = -1.15
	player.frozen = true
	player.stepped.connect(func() -> void: _play("crawl_%d" % randi_range(0, 1), player.position, -10.0))
	# How the creature sees: a few metres of dim shape, never a torch.
	var sight := OmniLight3D.new()
	sight.light_energy = 0.62
	sight.omni_range = 4.8
	sight.omni_attenuation = 1.3
	sight.light_specular = 0.25
	sight.position = Vector3(0.12, 0.05, 0.1)
	player.camera.add_child(sight)

	_above.position = Layout.COFFIN + Vector3(0, 1.6, 0)
	_above.unit_size = 9.0
	_above.max_distance = 60.0
	_world.add_child(_above)
	add_child(_drone)
	var loop: AudioStreamWAV = load("res://assets/audio/under_loop.wav").duplicate()
	loop.loop_mode = AudioStreamWAV.LOOP_FORWARD
	loop.loop_end = int(loop.get_length() * loop.mix_rate)
	_drone.stream = loop
	_drone.volume_db = -9.0

	_dirt.emitting = false
	_dirt.one_shot = true
	_dirt.explosiveness = 0.75
	_dirt.lifetime = 0.9
	_dirt.amount = 26
	_dirt.direction = Vector3.UP
	_dirt.spread = 75.0
	_dirt.initial_velocity_min = 0.3
	_dirt.initial_velocity_max = 1.5
	_dirt.gravity = Vector3(0, -6.5, 0)
	_dirt.scale_amount_min = 0.4
	_dirt.scale_amount_max = 1.8
	var clod := BoxMesh.new()
	clod.size = Vector3(0.045, 0.035, 0.04)
	clod.material = stone
	_dirt.mesh = clod
	_dirt.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	_dirt.emission_sphere_radius = 0.45
	_world.add_child(_dirt)


## Bones, roots, stones and the worm. Seeded, so the place is always the same.
func _dress(bone: Material, root: Material, stone: Material) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 19
	var spots := [[Vector3(-1.7, -0.62, -1.2), 0.3], [Vector3(1.0, -0.64, 1.5), 0.18], [Vector3(4.2, -0.72, -3.3), 0.16],
		[Vector3(7.9, -0.5, -5.9), 0.22], [Vector3(6.1, -0.35, -9.6), 0.2], [Vector3(11.0, -0.62, -7.3), 0.24],
		[Vector3(1.4, 0.3, -14.4), 0.17], [Vector3(-4.3, 1.75, -15.6), 0.27], [Vector3(-6.9, 1.75, -13.6), 0.2]]
	for s: Array in spots:
		var size := Vector3(rng.randf_range(0.9, 1.4), rng.randf_range(0.6, 0.9), rng.randf_range(0.8, 1.2)) * float(s[1])
		MeshKit.instance(MeshKit.rock(size, rng), stone, _world, s[0])

	for at: Vector3 in [Vector3(3.6, 0.85, -2.1), Vector3(5.6, 0.85, -4.3), Vector3(7.0, 1.0, -8.7), Vector3(6.7, 1.05, -9.9),
			Vector3(2.2, 1.55, -14.4), Vector3(-1.2, 2.45, -15.2), Vector3(-2.6, 2.85, -15.1), Vector3(-6.7, 3.4, -13.7)]:
		for n in rng.randi_range(2, 4):
			var points := [Vector3(0, 0.3, 0)]
			var radii := [0.028]
			for k in 4:
				points.append(points[-1] + Vector3(rng.randf_range(-0.12, 0.12), rng.randf_range(-0.2, -0.1), rng.randf_range(-0.12, 0.12)))
				radii.append(0.024 - k * 0.005)
			var spread := Vector3(rng.randf_range(-0.4, 0.4), 0, rng.randf_range(-0.4, 0.4))
			MeshKit.instance(MeshKit.tube(points, radii, 4), root, _world, at + spread)

	# Something large died in the alcove long ago and sank halfway into the floor.
	var carcass := Node3D.new()
	carcass.position = Vector3(12.2, -0.68, -6.9)
	carcass.rotation = Vector3(0.12, 0.5, 0.1)
	_world.add_child(carcass)
	MeshKit.instance(MeshKit.tube([Vector3(-0.8, 0.5, 0), Vector3(-0.2, 0.62, 0), Vector3(0.5, 0.52, 0), Vector3(0.95, 0.2, 0.05)], [0.05, 0.06, 0.05, 0.035], 5), bone, carcass)
	for i in 6:
		var x := -0.65 + i * 0.25
		var h := 0.58 - absf(i - 2.0) * 0.05
		for side: float in [-1.0, 1.0]:
			if i == 4 and side > 0:
				continue
			var rib := [Vector3(x, h, 0), Vector3(x + 0.03, h * 0.95, side * 0.26), Vector3(x + 0.06, h * 0.45, side * 0.4), Vector3(x + 0.1, -0.05, side * 0.3)]
			MeshKit.instance(MeshKit.tube(rib, [0.03, 0.032, 0.026, 0.014], 4), bone, carcass)

	var worm_mat := ShaderMaterial.new()
	worm_mat.shader = load("res://shaders/worm.gdshader")
	var points := []
	var radii := []
	for i in 25:
		var t := i / 24.0
		points.append(Vector3(-1.5 + 3.0 * t, 0, 0))
		radii.append(0.13 * sqrt(maxf(sin(PI * clampf(t, 0.02, 0.98)), 0.0)) + 0.015)
	var worm := MeshKit.instance(MeshKit.tube(points, radii, 7), worm_mat, _world, Vector3(11.2, -0.55, -5.6))
	worm.rotation.y = 0.35


func _build_ui() -> void:
	controls.player = player
	add_child(controls)
	add_child(voice)
	_label(_title, 60, Color(0.46, 0.49, 0.14))
	_title.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_title.text = "HUNGRY SORROW"
	_label(_hint, 24, Color(0.36, 0.38, 0.13))
	_hint.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hint.offset_top = 130
	_label(_build, 16, Color(0.3, 0.32, 0.1))
	_build.position = Vector2(16, 12)
	var build := "dev"
	if FileAccess.file_exists(BUILD_INFO):
		build = FileAccess.get_file_as_string(BUILD_INFO).strip_edges()
	_build.text = "build " + build


func _label(label: Label, font_size: int, color: Color) -> void:
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(label)


func _input(event: InputEvent) -> void:
	if started:
		return
	var tapped: bool = (event is InputEventScreenTouch and not event.pressed) \
		or (event is InputEventMouseButton and not event.pressed) \
		or (event is InputEventKey and event.pressed)
	if tapped:
		start()


func start() -> void:
	started = true
	player.frozen = false
	controls.enabled = true
	_drone.play()
	voice.say("wake")
	var tween := create_tween().set_parallel()
	for label: Label in [_title, _hint]:
		tween.tween_property(label, "modulate:a", 0.0, 1.6)


func _process(delta: float) -> void:
	_clock += delta
	if not started:
		_hint.text = "turn your phone sideways" if size.y > size.x else "tap to wake"
		_screen.set_shader_parameter("lift", 0.5)
		return
	_screen.set_shader_parameter("lift", move_toward(_screen.get_shader_parameter("lift"), 1.0, delta * 0.3))
	_act(delta)
	_listen_above(delta)
	_notice()


## What the claws can reach and the eyes are on.
func _target() -> Node:
	for t: Node in [wall, grave_soil, grave]:
		if t.is_done():
			continue
		var eye := player.camera.global_position
		var to: Vector3 = t.focus() - eye
		if to.length() < t.reach() and to.normalized().dot(-player.camera.global_basis.z) > 0.62:
			return t
	return null


func _act(delta: float) -> void:
	var target := _target()
	if target == null:
		controls.action = ""
		_swing = 0.0
	else:
		controls.action = "dig"
		if target == grave:
			controls.action = "feed" if grave.stage == Grave.Stage.BODY else "break"
		if controls.action_held or _swing > 0.0:
			_swing += delta / SWING_TIME
			if _swing >= 1.0:
				_swing = 0.0
				target.swing()
	controls.progress = _swing
	var dread: float = _screen.get_shader_parameter("dread") if _screen.get_shader_parameter("dread") != null else 0.0
	var near_body := grave.stage == Grave.Stage.BODY or (ended and _steps_left > 0)
	_screen.set_shader_parameter("dread", move_toward(dread, 1.0 if near_body else 0.0, delta * 0.4))


func _on_soil_swung(at: Vector3) -> void:
	_play("dig_%d" % randi_range(0, 2), at, 0.0)
	player.shake(0.55)
	_spill(at, 26)


func _on_fed() -> void:
	voice.say("fed")
	ended = true
	_steps_left = 9
	_above_next = 5.0


func _spill(at: Vector3, amount: int) -> void:
	_dirt.position = at
	_dirt.amount = amount
	_dirt.restart()


## People above are only ever heard. The burial also leads the player to the grave.
func _listen_above(delta: float) -> void:
	_above_next -= delta
	if _above_next > 0.0:
		return
	if ended:
		if _steps_left <= 0:
			return
		voice.say("above")
		_steps_left -= 1
		_above.position.x = Layout.COFFIN.x + (_steps_left - 4) * 0.8
		_above.stream = load("res://assets/audio/step_above.wav")
		_above_next = 3.5 if _steps_left == 4 else 0.75
		if _steps_left == 0:
			get_tree().create_timer(4.0).timeout.connect(_finish)
	elif grave_soil.is_done() or voice.has_said("room"):
		return
	else:
		_above.stream = load("res://assets/audio/shovel_above.wav")
		_above_next = randf_range(2.3, 3.4)
	_above.pitch_scale = randf_range(0.92, 1.06)
	_above.play()


func _finish() -> void:
	voice.say("end")
	_hint.text = "end of the first dig"
	_hint.offset_top = -500
	create_tween().tween_property(_hint, "modulate:a", 1.0, 3.0).set_delay(5.0)


func _notice() -> void:
	var p := player.position
	if _clock > 0 and p.distance_to(Layout.START) > 2.2:
		voice.say("hear")
	if p.distance_to(Vector3(12.0, 0, -6.6)) < 1.9:
		voice.say("bones")
		voice.say("worm")
	if not wall.is_done() and p.distance_to(wall.focus()) < 2.4:
		voice.say("wall")
	if wall.is_done() and p.distance_to(Vector3(0, 1.3, -15.5)) < 1.2:
		voice.say("squeeze")
	if p.distance_to(Layout.GRAVE_ROOM) < 1.9:
		voice.say("room")


func _play(sound: String, at: Vector3, volume: float) -> void:
	if not _sounds.has(sound):
		var fresh := AudioStreamPlayer3D.new()
		fresh.stream = load("res://assets/audio/%s.wav" % sound)
		fresh.unit_size = 3.0
		_world.add_child(fresh)
		_sounds[sound] = fresh
	var out: AudioStreamPlayer3D = _sounds[sound]
	out.position = at
	out.volume_db = volume
	out.pitch_scale = randf_range(0.9, 1.1)
	out.play()


func _light(at: Vector3, energy: float, reach: float, shadow: bool) -> void:
	var lamp := OmniLight3D.new()
	lamp.position = at
	lamp.light_energy = energy
	lamp.omni_range = reach
	lamp.omni_attenuation = 1.1
	lamp.light_specular = 0.4
	lamp.shadow_enabled = shadow
	_world.add_child(lamp)


func _material(grit: Texture2D, tint: Color, texture_scale: float, wet: float, object_space: bool) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/soil.gdshader")
	m.set_shader_parameter("grit", grit)
	m.set_shader_parameter("tint", tint)
	m.set_shader_parameter("scale", texture_scale)
	m.set_shader_parameter("wet", wet)
	m.set_shader_parameter("object_space", object_space)
	return m
