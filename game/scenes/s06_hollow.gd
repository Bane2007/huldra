extends Node3D
## Scene 6: the hollow woman. Own small bare-wood room, chair, many eyes.

const HW := "THE HOLLOW WOMAN"
var room: Node3D
var pivot: Node3D
var woman: Node3D
var eyes: Array = []
var eye_root: Node3D


func _ready() -> void:
	room = Node3D.new()
	add_child(room)
	var wd := Color(0.2, 0.14, 0.09)
	B.box(room, Vector3(6, 0.2, 7.2), Vector3(0, -0.1, -0.4), wd)
	B.box(room, Vector3(6, 0.2, 7.2), Vector3(0, 3.1, -0.4), wd)
	B.box(room, Vector3(6.4, 3, 0.2), Vector3(0, 1.5, -4.1), B.WOOD)
	B.box(room, Vector3(6.4, 3, 0.2), Vector3(0, 1.5, 3.3), B.WOOD)
	B.box(room, Vector3(0.2, 3, 7.2), Vector3(-3.1, 1.5, -0.4), B.WOOD)
	B.box(room, Vector3(0.2, 3, 7.2), Vector3(3.1, 1.5, -0.4), B.WOOD)
	eye_root = Node3D.new()
	add_child(eye_root)

	pivot = Node3D.new()
	pivot.position = Vector3(0, 0, -2)
	add_child(pivot)
	var cw := B.WOOD_DARK
	B.box(pivot, Vector3(0.5, 0.08, 0.5), Vector3(0, 0.45, 0), cw)
	B.box(pivot, Vector3(0.5, 0.7, 0.06), Vector3(0, 0.82, 0.22), cw, false)
	for sx in [-0.21, 0.21]:
		for sz in [-0.21, 0.21]:
			B.box(pivot, Vector3(0.05, 0.45, 0.05), Vector3(sx, 0.22, sz), cw, false)
	woman = B.person(pivot, Vector3(0, -0.3, 0), {"name": "Woman", "face": "hollow", "shirt": Color(0.85, 0.68, 0.2), "skin": Color(0.96, 0.93, 0.9),
		"pants": Color(0.85, 0.82, 0.78), "hair": Color(0.1, 0.07, 0.05), "long_hair": true})
	B.pose_sit(woman)
	_hollow_back()

	var under := OmniLight3D.new()   # cold light from below her face
	under.position = Vector3(0, 0.15, -1.1)
	under.light_color = Color(0.55, 0.7, 1.0)
	under.light_energy = 1.5
	under.omni_range = 5.0
	add_child(under)
	var top := OmniLight3D.new()     # faint cold wash so her back reads in the dark
	top.position = Vector3(0, 2.6, 0.3)
	top.light_color = Color(0.6, 0.7, 0.9)
	top.light_energy = 2.5
	top.omni_range = 7.0
	add_child(top)
	G.player.spawn(Vector3(0, 0, 2.4), 0)
	G.player.step_kind = "step_wood"
	G.set_env(Color(0, 0, 0), Color(0.22, 0.2, 0.2), 1.0, Color(0.02, 0.015, 0.015), 0.04)


## The huldra's back: a rotted hollow of bark through the cardigan, dark inside, one eye waiting in it.
var back_eye: Node3D

func _hollow_back() -> void:
	var t: Node3D = woman.get_node("Torso")
	var bark := Color(0.24, 0.16, 0.1)
	B.box(t, Vector3(0.19, 0.44, 0.03), Vector3(0, 0.03, 0.112), Color(0.008, 0.006, 0.006), false)
	for i in 12:
		var a := TAU * i / 12.0
		B.box(t, Vector3(0.05, 0.13, 0.05), Vector3(cos(a) * 0.115, 0.03 + sin(a) * 0.24, 0.125), bark, false,
			Vector3(randf_range(-25, 25), 0, rad_to_deg(a)))
	for i in 6:
		B.box(t, Vector3(0.018, randf_range(0.1, 0.26), 0.03), Vector3(randf_range(-0.08, 0.08), randf_range(-0.14, 0.2), 0.13),
			bark.darkened(0.35), false, Vector3(0, 0, randf_range(-18, 18)))
	back_eye = B.angel_eye(t, Vector3(0, 0.1, 0.1), 0.045)
	back_eye.rotation_degrees.y = 180


func _w(t: float) -> void:
	await G.wait(0.05 if G.auto else t)


func story() -> void:
	G.player.set_lighter(true)
	if "--dbg" in OS.get_cmdline_user_args():
		pivot.rotation_degrees.y = 180
		G.player.spawn(Vector3(0, 0, -0.2), 0)
		G.player.cam.position.y = 0.85
		G.busy_move = true
		G.player.look_toward(woman.global_position + Vector3(0, 1.45, 0), 0.01)
		G.play("music", "choir", -16)
		for k in ["shoulder", "halo", "wings", "veil", "rings_a", "rings_b"]:
			_stage(k)
		return
	await _w(2.5)
	await G.reach(Vector3(0, 0, 0.4), 0.8)
	# her back is hollow, and something in it opens first
	G.busy_move = true
	await G.player.look_toward(woman.get_node("Torso").global_position + Vector3(0, 0.1, 0), 1.2)
	await _w(1.5)
	B.eye_open(back_eye, 2.2)
	G.sfx("breath", -18)
	await _w(3.0)
	B.eye_close(back_eye, 0.6)
	await _w(1.0)
	G.busy_move = false
	var tw := create_tween().set_trans(Tween.TRANS_SINE)
	tw.tween_property(pivot, "rotation_degrees:y", 180.0, 3.0)
	await _w(3.2)
	await G.reach(Vector3(0, 0, -0.2), 0.5)
	G.busy_move = true
	await _w(0.8)
	await G.say([[HW, "You found me.", "wavy"], ["EZRA", "June?", "shake"],
		[HW, "You always find me eventually.", "wavy"], ["EZRA", "You're dead. I watched them..."],
		[HW, "Shh. Sit with me. You've been cold for so long.", "wavy"]])
	# view lowers as if kneeling
	if G.auto:
		G.player.cam.position.y = 0.85
	else:
		create_tween().tween_property(G.player.cam, "position:y", 0.85, 2.5).set_trans(Tween.TRANS_SINE)
	await _w(2.8)
	G.player.look_toward(woman.global_position + Vector3(0, 1.45, 0), 0.8)
	await _w(1.0)
	_stage("shoulder")
	G.play("music", "choir", -30, true, 4.0)
	await _w(0.8)
	await G.say([[HW, "He talks a lot, doesn't he?", "wavy"], ["EZRA", "Wade?"],
		[HW, "\"Your mother still thinks we're close.\"", "wavy"]])
	await G.say([[HW, "\"I don't know why your mother kept insisting.\"", "wavy"]])
	_stage("halo")
	G.vol("music", -26, 6.0)
	await G.say([[HW, "\"Maybe it should've been you in that car.\"", "wavy"], ["EZRA", "He said he didn't mean it."],
		[HW, "Do you remember what he said in the car? The part you didn't hear?", "wavy"],
		[HW, "He thinks you're a fucking", "wavy"]])
	await _w(1.5)
	G.glitch(0.4, 1.0)
	await G.smash("BURDEN.", 2.0)
	G.subliminal("hollow", 0.09, true)
	_stage("wings")
	G.vol("music", -22, 6.0)
	await G.say([[HW, "He came for you because he felt guilty. Not because he loves you.", "wavy"]])
	_stage("veil")
	G.vol("music", -19, 6.0)
	await G.say([[HW, "He packed your things before your mother even asked. Did you notice?", "wavy"],
		[HW, "He was taking you somewhere you wouldn't come back from.", "wavy"], ["EZRA", "That's not..."],
		[HW, "\"Not a big deal.\"", "wavy"]])
	_stage("rings_a")
	G.vol("music", -16, 6.0)
	await G.say([[HW, "He ate first. He didn't look for you. He said my name like it was a stone in his shoe.", "wavy"],
		[HW, "He was going to tell them, Ezra. About that night. About what I said on the phone.", "wavy"],
		["EZRA", "What did you say on the phone?", "shake"], [HW, "You know what I said.", "wavy"]])
	_stage("rings_b")
	G.vol("music", -13, 6.0)
	_ripple()
	G.flicker(2.0)
	G.breathe(true, -14)
	await _w(1.5)
	await G.say([[HW, "The forest won't let you go while he's here. Can't you feel it?", "wavy"],
		[HW, "Every word he says makes the trees grow closer.", "wavy"],
		[HW, "Make him quiet, and the road comes back. And I come back.", "wavy"], ["EZRA", "..."],
		[HW, "You already grabbed the wheel once tonight.", "wavy"]])
	await _w(2.0)
	await G.say([[HW, "It wasn't the first wheel you've grabbed, was it, love?", "wavy"]])
	G.breathe(false)
	await _w(3.0)
	G.play("music", "resolve", -4, false)
	await G.say([[HW, "Kill him.", "wavy"]])
	await G.say([[HW, "There's a hammer in the shed. You saw it.", "wavy"], [HW, "I'll be waiting.", "wavy"]])
	for e in eyes:
		if is_instance_valid(e):
			e.queue_free()
	G.player.set_lighter(false)
	G.black(true)
	await _w(2.5)
	G.goto(7)


# ---------------- eyes (deliberate, symmetric, opened in slow waves) ----------------
func _aim(e: Node3D) -> void:
	var d: Vector3 = (G.player.cam.global_position - e.global_position).normalized()
	e.look_at(G.player.cam.global_position, Vector3.FORWARD if absf(d.y) > 0.95 else Vector3.UP)


func _open(list: Array, step: float, t := 1.8, delay := 0.0) -> void:
	for e in list:
		eyes.append(e)
		_aim(e)
	if delay > 0.0 and not G.auto:
		await get_tree().create_timer(delay).timeout
	for e in list:
		if not is_instance_valid(e):
			return
		B.eye_open(e, 0.3 if G.auto else t)
		if not G.auto:
			await get_tree().create_timer(step).timeout


func _stage(kind: String) -> void:
	var head := Vector3(0, 1.75, 0)
	match kind:
		"shoulder":
			var e := B.angel_eye(woman, Vector3(0.3, 1.47, -0.1), 0.08)
			_open([e], 0.0, 2.5)
		"halo":
			var l := B.eye_formation(woman, head, "halo", 14, 0.5, 0.06)
			_open(l, 0.12, 1.8)
		"wings":
			var l := B.eye_formation(woman, Vector3(0, 1.2, 0.1), "wings", 36, 0.9, 0.07)
			_open(l, 0.07, 1.8)
		"veil":
			var l := B.eye_formation(woman, Vector3(0, 1.4, -0.12), "veil", 28, 0.5, 0.045)
			_open(l, 0.06, 1.6)
		"rings_a":
			_rings(Vector3(0, 1.5, -3.97), "z", [0.7, 1.3, 1.9, 2.5], 8, 0.1)
			_rings(Vector3(0, 2.98, -2.0), "y", [0.7, 1.4, 2.1], 8, 0.1)
		"rings_b":
			_rings(Vector3(0, 0.04, -2.0), "y", [0.7, 1.4, 2.1], 8, 0.1)
			_rings(Vector3(-2.97, 1.5, -2.0), "x", [0.7, 1.4], 8, 0.1)
			_rings(Vector3(2.97, 1.5, -2.0), "x", [0.7, 1.4], 8, 0.1)
			_rings(Vector3(0, 1.5, 3.17), "z", [0.8, 1.6], 8, 0.1)


## concentric rings of eyes on a surface whose normal axis is `axis`; inner rings open first
func _rings(c: Vector3, axis: String, radii: Array, per: int, size: float) -> void:
	var all: Array = []
	for r in radii:
		var ring: Array = []
		for i in per * (radii.find(r) + 1):
			var a := TAU * i / float(per * (radii.find(r) + 1))
			var off := Vector3.ZERO
			match axis:
				"z": off = Vector3(cos(a) * r, sin(a) * r, 0)
				"y": off = Vector3(cos(a) * r, 0, sin(a) * r)
				"x": off = Vector3(0, sin(a) * r, cos(a) * r)
			ring.append(B.angel_eye(eye_root, c + off, size))
		all.append_array(ring)
	_open(all, 0.025, 2.0)


## slow blink ripples spreading out from her
func _ripple() -> void:
	while is_inside_tree():
		await get_tree().create_timer(6.0).timeout
		if not is_inside_tree():
			return
		var origin: Vector3 = woman.global_position + Vector3(0, 1.4, 0)
		var live: Array = eyes.filter(func(x): return is_instance_valid(x))
		live.sort_custom(func(a, b): return a.global_position.distance_to(origin) < b.global_position.distance_to(origin))
		for k in live.size():
			B.eye_blink(live[k])
			if k % 4 == 3:
				await get_tree().create_timer(0.08).timeout
			if not is_inside_tree():
				return
