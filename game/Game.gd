extends Node
## Autoload "G". Owns player, UI, post-process, environment, audio, scene flow.
## Each story scene is res://game/scenes/<name>.gd (extends Node3D): builds its world in
## _ready() and runs `func story()` as one linear coroutine, ending with G.goto(next).
##
## Debug (user args after `--`):  --scene=N  --auto (auto-play everything fast)
##                                --shot [--shotwait=S]  (save shots/sNN.png then quit)

signal interacted(node)

const SCENES := ["_test", "s01_car", "s02_forest", "s03_dream", "s04_house", "s05_basement",
	"s06_hollow", "s07_hammer", "s08_walk", "s09_infinite", "s10_eye"]

const COLORS := {
	"EZRA": Color(0.62, 0.74, 0.86),
	"WADE": Color(0.92, 0.7, 0.32),
	"JUNE": Color(1.0, 0.86, 0.5),
	"THE HOLLOW WOMAN": Color(1.0, 0.86, 0.5),
}
const BEEPS := {"EZRA": "beep_ezra", "WADE": "beep_wade", "JUNE": "beep_june", "THE HOLLOW WOMAN": "beep_june"}

var auto := false
var auto_speed := 4.0
var shot := false
var shot_wait := 4.0
var shots: Array = []
var start_scene := 1
var busy := false          # dialogue / minigame / choice on screen
var busy_move := false     # true = block walking (set by scenes when needed)
var current := 0

var ui
var player
var post: ShaderMaterial
var env: Environment
var world_env: WorldEnvironment
var scene: Node3D
var _ch := {}
var _cache := {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--scene="):
			start_scene = int(a.split("=")[1])
		elif a == "--auto":
			auto = true
		elif a.begins_with("--speed="):
			auto_speed = float(a.split("=")[1])
		elif a == "--shot":
			shot = true
		elif a.begins_with("--shots="):
			shot = true
			for v in a.split("=")[1].split(","):
				shots.append(float(v))
		elif a.begins_with("--shotwait="):
			shot_wait = float(a.split("=")[1])
	if auto:
		Engine.time_scale = auto_speed
	env = Environment.new()
	world_env = WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)
	set_env()
	var pl := CanvasLayer.new()
	pl.layer = 4
	add_child(pl)
	var pr := ColorRect.new()
	pr.size = Vector2(426, 240)
	pr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	post = ShaderMaterial.new()
	post.shader = preload("res://game/post.gdshader")
	pr.material = post
	pl.add_child(pr)
	ui = preload("res://game/UI.gd").new()
	add_child(ui)
	player = preload("res://game/Player.gd").new()
	add_child(player)
	goto.call_deferred(start_scene)


# ---------------- flow ----------------
func goto(n: int) -> void:
	if n >= SCENES.size():
		print("THE END")
		if auto or shot:
			get_tree().quit()
		return
	if scene:
		scene.queue_free()
		scene = null
		await get_tree().process_frame
	stop_all()
	ui.reset()
	reset_post()
	set_env()
	busy = false
	busy_move = false
	player.unseat()
	player.set_lighter(false)
	player.can_look = true
	player.step_kind = "step"
	for c in player.get_children():
		if c is GPUParticles3D:
			c.queue_free()
	current = n
	print("SCENE ", n, " ", SCENES[n])
	var s := Node3D.new()
	s.name = SCENES[n]
	s.set_script(load("res://game/scenes/%s.gd" % SCENES[n]))
	scene = s
	add_child(s)
	if shot:
		_shot(n)
	s.story()


func _shot(n: int) -> void:
	if shots.size() > 0:
		# --shots=a,b,c : save shots/m_<scene-at-that-time>_<t>.png at each real-time second, then quit
		if n != start_scene:
			return
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://shots"))
		var last := 0.0
		for ts in shots:
			await get_tree().create_timer(ts - last, true, false, true).timeout
			last = ts
			get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://shots/m_%02d_%s.png" % [current, str(ts)]))
			print("SHOT ", current, " @", ts, " pos=", player.global_position, " black=", ui.fade.color.a, " dark=", post.get_shader_parameter("dark"))
		get_tree().quit()
		return
	await get_tree().create_timer(shot_wait, true, false, true).timeout
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://shots"))
	var img := get_viewport().get_texture().get_image()
	img.save_png(ProjectSettings.globalize_path("res://shots/s%02d.png" % n))
	print("SHOT ", n)
	get_tree().quit()


func wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout


# ---------------- UI pass-throughs ----------------
func say(lines: Array) -> void:
	await ui.say(lines)

func smash(text: String, dur := 1.6, shake := false) -> void:
	await ui.smash(text, dur, shake)

func task(text: String) -> void:
	ui.task(text)

func choice(label: String) -> void:
	await ui.choice(label)

func green_bar(need := 3, on_pass := Callable(), freeze_first := Callable()) -> void:
	await ui.green_bar(need, on_pass, freeze_first)

func can_circle() -> void:
	await ui.can_circle()

func hold(label: String, secs := 2.0) -> void:
	await ui.hold(label, secs)

func credits(text: String, dur := 40.0) -> void:
	await ui.credits(text, dur)

func fade_out(t := 1.0) -> void:
	await ui.fade_to(1.0, t)

func fade_in(t := 1.0) -> void:
	await ui.fade_to(0.0, t)

func black(on: bool) -> void:
	ui.fade.color.a = 1.0 if on else 0.0


# ---------------- world waits ----------------
## Wait until the player presses E while looking at node. Adds the interact marker.
func interact(node: Node3D, label := "Interact", size := Vector3(0.8, 0.8, 0.8), offset := Vector3.ZERO) -> void:
	B.interactable(node, label, size, offset)
	if auto:
		await wait(0.05)
	else:
		while true:
			var n = await interacted
			if n == node:
				break
	B.not_interactable(node)


## Wait until any node in `nodes` is interacted with; returns it (marker removed from it only).
func interact_any(nodes: Array, label := "Interact", size := Vector3(0.8, 0.8, 0.8)) -> Node3D:
	for n in nodes:
		B.interactable(n, label, size)
	var hit: Node3D = nodes[0]
	if auto:
		await wait(0.05)
	else:
		while true:
			var n = await interacted
			if n in nodes:
				hit = n
				break
	B.not_interactable(hit)
	return hit


## Wait until the player is within r metres (XZ) of pos.
func reach(pos: Vector3, r := 2.0) -> void:
	if auto:
		player.global_position = Vector3(pos.x, player.global_position.y, pos.z)
		await wait(0.05)
		return
	while Vector2(player.global_position.x - pos.x, player.global_position.z - pos.z).length() > r:
		await get_tree().process_frame


## Wait for `sec` seconds of the player actually walking.
func wander(sec: float) -> void:
	if auto:
		await wait(0.1)
		return
	var t := 0.0
	while t < sec:
		await get_tree().process_frame
		if player.moving:
			t += get_process_delta_time()


# ---------------- scare kit ----------------
var _flicker_t := 0.0

func _process(_d: float) -> void:
	# lamps lit via B.lamp_on are in group "flicker": constant subtle unstable flame,
	# violent stutter (sometimes fully off) while flicker() is active.
	var now := Time.get_ticks_msec() / 1000.0
	if _flicker_t > 0:
		_flicker_t -= _d
	for l in get_tree().get_nodes_in_group("flicker"):
		var base: float = l.get_meta("base", 1.0)
		var e := base * (0.82 + 0.18 * sin(now * 13.0 + l.get_instance_id()) * sin(now * 7.3))
		if _flicker_t > 0:
			e = base * (0.0 if randf() < 0.45 else randf_range(0.2, 1.3))
		l.light_energy = e


## Lights stutter and cut out for dur seconds.
func flicker(dur := 1.5) -> void:
	_flicker_t = dur
	sfx("click", -14, 0.6)


## Screen tears + chromatic blast for dur seconds.
func glitch(dur := 0.25, strength := 1.0) -> void:
	post.set_shader_parameter("glitch", strength)
	await get_tree().create_timer(dur).timeout
	post.set_shader_parameter("glitch", 0.0)


## Subliminal: a giant face fills the screen for a few frames. kind: "hollow","june","wade_scared","wade","ezra"
func subliminal(kind := "hollow", dur := 0.09, loud := true) -> void:
	if kind == "hollow":
		kind = "hollow_void"   # flashes always show her true face
	ui.flash_face(B.face_tex(kind, Color(0.92, 0.88, 0.84) if kind.begins_with("hollow") else B.SKIN))
	if loud:
		sfx("stinger", -2)
	glitch(dur + 0.1, 1.0)
	cam_shake(0.08, 0.3)
	await get_tree().create_timer(dur).timeout
	ui.flash_face(null)


## Full jump scare: subliminal + boom + glitch + lights out.
func scare(kind := "hollow") -> void:
	sfx("boom", 0)
	flicker(1.2)
	await subliminal(kind, 0.12)


## Heavy breathing loop on/off (player panic).
func breathe(on: bool, db := -8.0) -> void:
	if on:
		play("breath", "breath", db, true, 0.5)
	else:
		stop("breath", 1.0)


func cam_shake(amount: float, dur: float) -> void:
	player.shake(amount, dur)


# ---------------- environment & post ----------------
func set_env(bg := Color(0.0, 0.0, 0.0), ambient := Color(0.1, 0.09, 0.09), ambient_energy := 1.0, fog := Color(0.02, 0.018, 0.018), density := 0.09) -> void:
	env.background_mode = Environment.BG_COLOR
	env.background_color = bg
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = ambient
	env.ambient_light_energy = ambient_energy
	env.fog_enabled = density > 0
	env.fog_light_color = fog
	env.fog_density = density
	env.fog_sky_affect = 1.0


## Tween a post shader param: levels, dither, vignette, blur, dark, tint(Color), redness, aberr, grain.
func post_fx(param: String, value, t := 0.0) -> void:
	if t <= 0.0 or auto:
		post.set_shader_parameter(param, value)
		return
	var from = post.get_shader_parameter(param)
	var tw := create_tween()
	tw.tween_method(func(v): post.set_shader_parameter(param, v), from, value, t)


func reset_post() -> void:
	for kv in [["levels", 14.0], ["dither", 0.9], ["vignette", 0.85], ["blur", 0.0], ["dark", 0.0],
			["tint", Color.WHITE], ["redness", 0.0], ["aberr", 1.0], ["grain", 0.09], ["contrast", 1.3],
			["saturation", 0.55], ["grade", Color(0.86, 1.0, 0.9)], ["scan", 0.09], ["warp", 0.07], ["glitch", 0.0]]:
		post.set_shader_parameter(kv[0], kv[1])


# ---------------- audio ----------------
## Channels are named loops: "amb" (rain), "music", "ring", "voice", "extra". sfx() for one-shots.
func _stream(name: String, loop: bool) -> AudioStreamWAV:
	var key := name + ("#L" if loop else "")
	if not _cache.has(key):
		var s: AudioStreamWAV = load("res://game/audio/%s.wav" % name)
		if loop:
			s = s.duplicate()
			s.loop_mode = AudioStreamWAV.LOOP_FORWARD
			s.loop_begin = 0
			s.loop_end = int(s.get_length() * s.mix_rate)
		_cache[key] = s
	return _cache[key]


func _chan(ch: String) -> AudioStreamPlayer:
	if not _ch.has(ch):
		var p := AudioStreamPlayer.new()
		add_child(p)
		_ch[ch] = p
	return _ch[ch]


func play(ch: String, name: String, db := 0.0, loop := true, fade := 0.0) -> void:
	var p := _chan(ch)
	p.stream = _stream(name, loop)
	p.volume_db = -60.0 if fade > 0 else db
	p.play()
	if fade > 0:
		create_tween().tween_property(p, "volume_db", db, fade)


func vol(ch: String, db: float, t := 0.5) -> void:
	if _ch.has(ch):
		create_tween().tween_property(_ch[ch], "volume_db", db, t)


func stop(ch: String, fade := 0.0) -> void:
	if not _ch.has(ch):
		return
	var p: AudioStreamPlayer = _ch[ch]
	if fade > 0:
		var tw := create_tween()
		tw.tween_property(p, "volume_db", -60.0, fade)
		tw.tween_callback(p.stop)
	else:
		p.stop()


func stop_all() -> void:
	for ch in _ch:
		_ch[ch].stop()


func sfx(name: String, db := 0.0, pitch := 1.0) -> void:
	var p := AudioStreamPlayer.new()
	p.stream = _stream(name, false)
	p.volume_db = db
	p.pitch_scale = pitch
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)


## Tinnitus ring helper: G.ring(-20) fades it in, G.ring(-80) fades it out.
func ring(db: float, t := 1.0) -> void:
	if db <= -70:
		stop("ring", t)
	elif not _ch.has("ring") or not _ch["ring"].playing:
		play("ring", "ring", db, true, t)
	else:
		vol("ring", db, t)
