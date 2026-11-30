extends Node3D
## Scene 10: THE EYE, then credits and the unanswered phone.

const CH := 24.0
const START := Vector3(12, 0.2, 12)

var halls: Halls
var rig: Node3D
var spin_a: Node3D
var spin_b: Node3D
var plane: MeshInstance3D
var masses: Array = []
var ring_eyes: Array = []
var cover: MeshInstance3D
var eye_pos: Vector3
var veins: Array = []
var tendrils: Array = []
var lids: Array = []
var irisg: Node3D
var pupil: MeshInstance3D
var pupil_x: Array = []
var split := 0.0
var t_all := 0.0
var sacc_t := 3.5
var sacc_on := false


# ---------------------------------------------------------------- red halls (simplified streamer)
class Halls extends Node3D:
	var chunk := 24.0
	var view := 2
	var stone := Color(0.55, 0.12, 0.1)
	var stone2 := Color(0.4, 0.07, 0.06)
	var water := Color(0.3, 0.03, 0.03)
	var _chunks := {}
	var _cur := Vector2i(99999, 99999)

	func _process(_d: float) -> void:
		var p: Vector3 = G.player.global_position
		var c := Vector2i(floori(p.x / chunk), floori(p.z / chunk))
		if c != _cur:
			_cur = c
			var keep := {}
			for x in range(-view, view + 1):
				for z in range(-view, view + 1):
					var k := Vector2i(c.x + x, c.y + z)
					keep[k] = true
					if not _chunks.has(k):
						_chunks[k] = _make(k)
			for k in _chunks.keys():
				if not keep.has(k):
					_chunks[k].queue_free()
					_chunks.erase(k)

	func _piece(n: Node3D, pos: Vector3, grp := "piece") -> Node3D:
		var w := Node3D.new()
		w.position = pos
		n.add_child(w)
		w.add_to_group(grp)
		if Vector2(pos.x - 12.0, pos.z - 12.0).length() < 40.0:
			w.visible = false          # keep the sky above the player clear
		return w

	func _make(k: Vector2i) -> Node3D:
		var n := Node3D.new()
		add_child(n)
		var o := Vector3(k.x * chunk, 0, k.y * chunk)
		var rng := RandomNumberGenerator.new()
		rng.seed = hash(Vector3i(k.x, k.y, 77))
		var fl := B.box(n, Vector3(chunk, 1, chunk), o + Vector3(chunk / 2, -0.5, chunk / 2), water)
		fl.material_override = B.mat(water, null, Color(0.28, 0.02, 0.02), 0.04)
		var kind := rng.randi() % 5
		if k.x * k.x + k.y * k.y <= 1 and kind == 3:
			kind = 0          # never a solid staircase around the spawn
		match kind:
			0, 1:
				for i in 4:
					for j in 4:
						if rng.randf() < 0.25:
							continue
						var h := rng.randf_range(14, 22)
						var w := _piece(n, o + Vector3(3 + 6 * i, 0, 3 + 6 * j))
						B.cyl(w, 1.1, h, Vector3(0, h / 2, 0), stone, false, 8, 1.0)
						B.box(w, Vector3(3, 0.9, 3), Vector3(0, h + 0.45, 0), stone2, false)
			2:
				for z in [5.0, 19.0]:
					for i in 6:
						var w := _piece(n, o + Vector3(2 + 4 * i, 0, z))
						B.cyl(w, 1.0, 15, Vector3(0, 7.5, 0), stone, false, 8, 0.9)
					var lt := _piece(n, o + Vector3(chunk / 2, 0, z))
					B.box(lt, Vector3(chunk, 1.8, 2.6), Vector3(0, 15.9, 0), stone2, false)
			3:
				var w := _piece(n, o + Vector3(2, 0, 12), "rise")
				for i in 22:
					var hh := 14.0 * (i + 1) / 22.0
					B.box(w, Vector3(1.0, hh, 6.0), Vector3(20.0 * (i + 0.5) / 22, hh / 2, 0), stone2, false)
			4:
				for i in 2:
					for j in 2:
						var w := _piece(n, o + Vector3(5 + 14 * i, 0, 5 + 14 * j))
						B.box(w, Vector3(2.4, 1.4, 2.4), Vector3(0, 0.7, 0), stone2, false)
						var g := Color(0.5, 0.1, 0.09)
						var s := B.person(w, Vector3(0, 1.4, 0), {"face": "june", "skin": Color(0.96, 0.8, 0.78), "shirt": g, "pants": g.darkened(0.1), "hair": g.darkened(0.4), "long_hair": true})
						s.scale = Vector3.ONE * 3.6
						s.rotation_degrees.y = rng.randf() * 360
		return n


# ---------------------------------------------------------------- scene
func _ready() -> void:
	G.black(true)
	halls = Halls.new()
	halls.chunk = CH
	add_child(halls)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 20, 0)
	sun.light_energy = 0.8
	sun.light_color = Color(1.0, 0.3, 0.2)
	sun.shadow_enabled = false
	add_child(sun)
	G.set_env(Color(0.3, 0.02, 0.02), Color(0.7, 0.15, 0.12), 0.8, Color(0.3, 0.03, 0.03), 0.0)
	G.post_fx("redness", 0.3)
	G.post_fx("tint", Color(1.0, 0.85, 0.8))
	G.player.cam.far = 400
	G.player.spawn(START, 0, 10)
	G.player.speed = 2.0
	eye_pos = Vector3(START.x, 125, START.z - 105)
	_build_eye()
	# red ground that will rise, follows the player in xz
	plane = B.box(self, Vector3(500, 1, 500), Vector3(START.x, -1.6, START.z), Color(0.5, 0.02, 0.02), false)
	plane.material_override = B.mat(Color(0.5, 0.02, 0.02), null, Color(0.45, 0.01, 0.01), 0.05)
	# red that closes over the screen from the bottom
	cover = B.box(G.player.cam, Vector3(3, 2, 0.01), Vector3(0, -1.5, -0.3), Color(0.4, 0.0, 0.0), false)
	cover.material_override = B.mat(Color(0.4, 0, 0), null, Color(0.35, 0, 0), 0.0)
	# heavy masses waiting outside the view
	for i in 8:
		var a := i * TAU / 8.0
		var m := B.box(self, Vector3(34, 26, 30), START + Vector3(cos(a), 0, sin(a)) * 90 + Vector3(0, 8, 0), Color(0.45, 0.06, 0.05), false, Vector3(0, rad_to_deg(-a), 0))
		m.material_override = B.mat(Color(0.45, 0.06, 0.05), null, Color(0.18, 0.01, 0.01), 0.1)
		masses.append(m)


func _build_eye() -> void:
	rig = Node3D.new()
	rig.position = eye_pos
	add_child(rig)
	rig.look_at(START + Vector3(0, 1.6, 0), Vector3.UP)     # -Z faces the player
	rig.scale = Vector3.ONE * 1.8
	var white := Color(0.95, 0.82, 0.78)
	# sclera (flattened disc) with a raw red-pink rim behind it
	var flat := Node3D.new()
	flat.scale = Vector3(1, 0.72, 1)
	rig.add_child(flat)
	var rim := B.cyl(flat, 112, 3, Vector3(0, 0, 3), Color(0.85, 0.18, 0.22), false, 40)
	rim.rotation_degrees.x = 90
	rim.material_override = B.mat(Color(0.85, 0.18, 0.22), null, Color(0.7, 0.08, 0.12), 0.0)
	var sc := B.cyl(flat, 100, 4, Vector3.ZERO, white, false, 40)
	sc.rotation_degrees.x = 90
	sc.material_override = B.mat(white, null, Color(0.8, 0.55, 0.52), 0.0)
	# wet sheen: a pale glossy lens that shifts
	var sheen := B.cyl(flat, 62, 0.5, Vector3(-30, 24, -2.4), Color(1, 0.95, 0.92), false, 20)
	sheen.rotation_degrees.x = 90
	sheen.material_override = B.mat(Color(1, 0.95, 0.92), null, Color(0.9, 0.8, 0.78), 0.0)
	# thick bloodshot veins that branch and pulse
	var vm := B.mat(Color(0.62, 0.02, 0.04), null, Color(0.75, 0.02, 0.03), 0.0)
	for i in 22:
		var a := i * TAU / 22.0 + randf_range(-0.1, 0.1)
		var p0 := Vector3(cos(a) * 99, sin(a) * 99, -2.4)
		var dir := Vector3(-cos(a), -sin(a), 0)
		var p := p0
		var th := 2.4
		for s in 7:
			var dd := (dir + Vector3(randf_range(-0.45, 0.45), randf_range(-0.45, 0.45), 0)).normalized()
			var q := p + dd * 9.0
			var seg := Node3D.new()
			flat.add_child(seg)
			var mi := B.box(seg, Vector3(th, 9.4, th * 0.5), Vector3.ZERO, Color.WHITE, false)
			mi.material_override = vm
			seg.position = (p + q) / 2
			seg.rotation.z = atan2(dd.y, dd.x) - PI / 2
			veins.append([seg, randf() * TAU, th])
			if s == 2 or s == 4:    # fork
				var fq := q + Vector3(dd.y, -dd.x, 0) * 14.0 * (1.0 if s == 2 else -1.0)
				var fs := Node3D.new()
				flat.add_child(fs)
				var fm := B.box(fs, Vector3(th * 0.6, (fq - q).length(), th * 0.3), Vector3.ZERO, Color.WHITE, false)
				fm.material_override = vm
				fs.position = (q + fq) / 2
				var fd := fq - q
				fs.rotation.z = atan2(fd.y, fd.x) - PI / 2
			p = q
			th *= 0.8
	# iris group: contracts and dilates
	irisg = Node3D.new()
	rig.add_child(irisg)
	var rings := [[58, Color(0.55, 0.3, 0.02)], [54, Color(0.95, 0.7, 0.1)], [47, Color(0.7, 0.38, 0.03)], [40, Color(1.0, 0.78, 0.15)],
		[33, Color(0.75, 0.42, 0.04)], [26, Color(1.0, 0.82, 0.2)], [19, Color(0.8, 0.5, 0.06)]]
	var z := -3.0
	for r in rings:
		var d := B.cyl(irisg, r[0], 1.0, Vector3(0, 0, z), r[1], false, 40)
		d.rotation_degrees.x = 90
		d.material_override = B.mat(r[1], null, r[1] * 0.85, 0.0)
		z -= 1.4
	pupil = B.cyl(rig, 13, 1.0, Vector3(0, 0, z - 1), Color.BLACK, false, 32)
	pupil.rotation_degrees.x = 90
	pupil.material_override = B.mat(Color.BLACK, null, Color.BLACK, 0.0)
	for i in 3:        # spare pupils, hidden in the first until it splits
		var pe := B.cyl(rig, 8, 1.0, Vector3(0, 0, z - 2.2), Color.BLACK, false, 24)
		pe.rotation_degrees.x = 90
		pe.material_override = pupil.material_override
		pupil_x.append(pe)
	# spirals of smaller eyes, smaller towards the centre
	spin_a = Node3D.new()
	spin_a.position.z = z - 2
	rig.add_child(spin_a)
	spin_b = Node3D.new()
	spin_b.position.z = z - 4
	rig.add_child(spin_b)
	# symmetric concentric rings of seraph eyes, closed until the waves open them
	for ri in 6:
		var r := 17.0 + ri * 7.0
		var cnt := 10 + ri * 6
		var sz := 1.5 + ri * 0.55
		var host: Node3D = spin_a if ri % 2 == 0 else spin_b
		var ring := []
		for i in cnt:
			var a := TAU * i / cnt
			var e := B.angel_eye(host, Vector3(cos(a) * r, sin(a) * r, 0), sz)
			e.rotation.z = a
			ring.append(e)
		ring_eyes.append(ring)
	# eyelids that slowly peel back
	for s in [-1, 1]:
		var lid := B.box(rig, Vector3(330, 60, 14), Vector3(0, s * 98, -4), Color(0.42, 0.06, 0.07), false, Vector3(0, 0, s * -3))
		lid.material_override = B.mat(Color(0.42, 0.06, 0.07), null, Color(0.3, 0.02, 0.03), 0.1)
		lids.append(lid)
		var edge := B.box(lid, Vector3(330, 4, 4), Vector3(0, -s * 30, -6), Color(0.9, 0.2, 0.25), false)
		edge.material_override = B.mat(Color(0.9, 0.2, 0.25), null, Color(0.7, 0.08, 0.1), 0.0)
	var lt := create_tween().set_parallel(true)
	lt.tween_property(lids[0], "position:y", -140.0, 45.0).set_trans(Tween.TRANS_SINE)
	lt.tween_property(lids[1], "position:y", 140.0, 45.0).set_trans(Tween.TRANS_SINE)
	# blood tears from the lower lid, growing downward
	for i in 9:
		var tx := -70.0 + i * 17.0 + randf_range(-4, 4)
		var h := Node3D.new()
		h.position = Vector3(tx, -62.0, -3.5)
		h.scale = Vector3(1, 0.001, 1)
		rig.add_child(h)
		var ln := randf_range(70, 130)
		var tm := B.cyl(h, randf_range(0.9, 1.8), ln, Vector3(0, -ln / 2, 0), Color(0.3, 0.0, 0.02), false, 6, 0.6)
		tm.material_override = B.mat(Color(0.3, 0.0, 0.02), null, Color(0.2, 0.0, 0.01), 0.0)
		var tt := create_tween()
		tt.tween_interval(3.0 + i * 1.7)
		tt.tween_property(h, "scale:y", 1.0, randf_range(22, 34)).set_trans(Tween.TRANS_SINE)
	# tendrils from the rim across the sky
	for i in 16:
		var a := i * TAU / 16.0 + 0.1
		_tendril(rig, Vector3(cos(a) * 95, sin(a) * 68, 2), Vector3(cos(a), sin(a), 0.05), randf_range(110, 200), randf_range(1.2, 2.6))
	# long veins reaching down from the sky into the ruins
	for i in 14:
		var a := randf() * TAU
		var r := randf_range(30, 90)
		var gp := START + Vector3(cos(a) * r, 0, sin(a) * r)
		var top := eye_pos + Vector3(randf_range(-90, 90), randf_range(-30, 40), randf_range(-20, 20))
		_hang(top, gp, randf_range(0.8, 2.2))


## veins in the node space, wobbling away from `a`
func _tendril(parent: Node3D, a: Vector3, dir: Vector3, length: float, th: float) -> void:
	var p := a
	var d := dir.normalized()
	var steps := int(length / 8.0)
	for i in steps:
		d = (d + Vector3(randf_range(-0.35, 0.35), randf_range(-0.35, 0.35), randf_range(-0.12, 0.12))).normalized()
		var q := p + d * 8.0
		_seg(parent, p, q, th * (1.0 - 0.7 * i / steps))
		p = q


## sagging vein from a sky point down to the ground
func _hang(top: Vector3, gp: Vector3, th: float) -> void:
	var prev := top
	var n := 12
	for i in range(1, n + 1):
		var f := float(i) / n
		var q := top.lerp(gp, f) + Vector3(randf_range(-4, 4), 0, randf_range(-4, 4)) * sin(f * PI)
		_seg(self, prev, q, th * (1.0 - 0.5 * f))
		prev = q
	_blob(gp, th * 3.0)


func _blob(p: Vector3, r: float) -> void:
	var c := Color(0.36, 0.03, 0.04)
	var s := B.sphere(self, r, p, c, 7)
	s.material_override = B.mat(c, null, c * 0.5, 0.1)


func _seg(parent: Node3D, a: Vector3, b: Vector3, th: float) -> void:
	var d := b - a
	if d.length() < 0.05:
		return
	var c := Color(0.45, 0.03, 0.05)
	var mi := B.cyl(parent, th, d.length(), (a + b) / 2, c, false, 5, th * 0.75)
	mi.basis = Basis(Quaternion(Vector3.UP, d.normalized()))
	mi.material_override = B.mat(c, null, c * 0.6, 0.0)
	tendrils.append([mi, mi.basis, randf() * TAU])


func _process(d: float) -> void:
	if not is_instance_valid(spin_a) or not is_instance_valid(plane):
		return
	t_all += d
	spin_a.rotation.z += 0.07 * d
	spin_b.rotation.z -= 0.11 * d
	# pulsing veins and tendrils
	for v in veins:
		var s: float = 1.0 + 0.45 * sin(t_all * 2.4 + v[1])
		v[0].scale = Vector3(s, 1, s)
	for tn in tendrils:
		if is_instance_valid(tn[0]):
			var s2: float = 1.0 + 0.3 * sin(t_all * 1.6 + tn[2])
			tn[0].basis = tn[1].scaled(Vector3(s2, 1, s2))
	# iris contracts and dilates, pupil answers
	var br := sin(t_all * 0.9)
	irisg.scale = Vector3(1.0 - 0.1 * br, 1.0 - 0.1 * br, 1)
	pupil.scale = Vector3((1.0 + 0.35 * br) * (1.0 - 0.45 * split), 1, (1.0 + 0.35 * br) * (1.0 - 0.45 * split))
	for i in pupil_x.size():
		var ang := TAU * i / 3.0 + t_all * 0.2
		pupil_x[i].position.x = cos(ang) * 17.0 * split
		pupil_x[i].position.y = sin(ang) * 17.0 * split
		var ps := 0.01 + split
		pupil_x[i].scale = Vector3(ps, 1, ps)
	# saccades: sudden jumps that always snap back onto the player
	if sacc_on:
		sacc_t -= d
		if sacc_t <= 0.0:
			sacc_t = randf_range(2.5, 5.0)
			_saccade()
	var pp: Vector3 = G.player.global_position
	plane.position.x = pp.x
	plane.position.z = pp.z


func _saccade() -> void:
	var tgt: Vector3 = G.player.cam.global_position
	rig.position = eye_pos + Vector3(randf_range(-9, 9), randf_range(-6, 6), randf_range(-5, 5))
	rig.look_at(tgt + Vector3(randf_range(-6, 6), randf_range(-4, 4), 0), Vector3.UP)
	G.glitch(0.25, 1.0)
	G.cam_shake(0.012, 0.2)
	var tw := create_tween()
	tw.tween_interval(0.18)
	tw.tween_callback(func():
		if is_instance_valid(rig):
			rig.position = eye_pos
			rig.look_at(tgt, Vector3.UP))


func _blink_all() -> void:
	for ring in ring_eyes:
		for e in ring:
			B.eye_blink(e)


func _crumble() -> void:
	var pp: Vector3 = G.player.global_position
	for p in get_tree().get_nodes_in_group("piece"):
		var to := Vector3(pp.x - p.global_position.x, 0, pp.z - p.global_position.z)
		if to.length() < 1.0:
			continue
		var inward := to.normalized()
		var axis := Vector3.UP.cross(inward).normalized()
		var tw: Tween = p.create_tween()
		tw.tween_interval(randf_range(0.0, 8.0))
		tw.set_parallel(true)
		var dur := randf_range(4.0, 7.0)
		var base: Vector3 = p.position
		tw.tween_method(func(a): p.basis = Basis(axis, a), 0.0, randf_range(1.35, 1.7), dur).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.tween_property(p, "position", base + inward * to.length() * 0.35 + Vector3(0, -2, 0), dur).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.chain().tween_property(p, "position:y", -14.0, 4.0)
	for p in get_tree().get_nodes_in_group("rise"):
		var tw: Tween = p.create_tween()
		tw.tween_interval(randf_range(0.0, 4.0))
		tw.tween_property(p, "position:y", 260.0, 16.0).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	for m in masses:
		var dirn: Vector3 = (m.position - Vector3(START.x, 0, START.z))
		dirn.y = 0
		var tw: Tween = m.create_tween()
		tw.tween_interval(randf_range(0.0, 4.0))
		tw.tween_property(m, "position", Vector3(START.x, 4, START.z) + dirn.normalized() * 36.0, 14.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)


## open the rings in slow waves, centre outward
func _open_eyes() -> void:
	for ri in ring_eyes.size():
		for i in ring_eyes[ri].size():
			var e: Node3D = ring_eyes[ri][i]
			var delay: float = ri * 1.8 + i * 0.07
			get_tree().create_timer(delay).timeout.connect(func(): if is_instance_valid(e): B.eye_open(e, 2.5))


func story() -> void:
	await G.fade_in(3.0)
	await G.wait(3.0)
	# the camera lock
	G.player.can_look = false
	G.busy_move = true
	await G.player.look_toward(eye_pos, 4.0)
	G.player.can_look = false
	await G.wait(2.5)
	G.play("music", "hum", -4, true, 4.0)
	G.play("amb", "choir", -16, true, 14.0)
	G.play("extra", "drone", -16, true, 8.0)
	_open_eyes()
	await G.smash("EZRA", 2.5)
	sacc_on = true
	G.post_fx("glitch", 0.15, 5)
	_crumble()
	await G.wait(6.0)
	# the pupil splits, then merges back
	var sp := create_tween()
	sp.tween_property(self, "split", 1.0, 3.0).set_trans(Tween.TRANS_SINE)
	sp.tween_interval(2.5)
	sp.tween_property(self, "split", 0.0, 2.5).set_trans(Tween.TRANS_SINE)
	await G.wait(5.0)
	# silence, then every eye blinks at once
	G.vol("music", -60, 0.4)
	G.vol("amb", -60, 0.4)
	G.vol("extra", -60, 0.4)
	await G.wait(1.8)
	_blink_all()
	G.glitch(0.6, 1.5)
	G.sfx("stinger", -6)
	await G.wait(0.5)
	G.vol("music", -4, 3.0)
	G.vol("amb", -12, 5.0)
	G.vol("extra", -14, 3.0)
	await G.subliminal("hollow", 0.07, false)
	await G.wait(3.0)

	# sink
	G.post_fx("glitch", 1.0, 16)
	G.post_fx("aberr", 4.0, 16)
	G.post_fx("blur", 1.2, 16)
	G.breathe(true, -10)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(plane, "position:y", 0.2, 26.0)
	tw.tween_property(G.player.cam, "position:y", -0.5, 26.0)
	await G.wait(8.0)
	G.cam_shake(0.02, 6.0)
	await G.say([["JUNE", "Home.", "wavy whisper"]])
	var cv := create_tween()
	cv.tween_method(func(f): cover.position.y = (-0.218 + f * 0.436) - 1.0, 0.0, 1.0, 7.0).set_trans(Tween.TRANS_SINE)
	await cv.finished
	await G.wait(0.8)
	G.stop("music", 0.1)
	G.breathe(false, -80)
	G.black(true)
	await G.wait(5.0)

	# credits over a clean black world
	for c in get_children():
		c.queue_free()
	G.player.cam.position.y = 1.6
	G.set_env(Color.BLACK, Color.BLACK, 0.0, Color.BLACK, 0.0)
	for kv in [["glitch", 0.0], ["aberr", 0.7], ["blur", 0.0], ["redness", 0.0], ["tint", Color.WHITE]]:
		G.post_fx(kv[0], kv[1])
	G.black(false)
	G.play("amb", "rain_light", -12, true, 3.0)
	await G.credits("HULDRA\n\n\n\n\nA game by BANE\n\nWritten by BANE\n\nMade in Godot\n\n\n\nShe keeps what she is given.\n\n\nThank you for playing", 40.0)
	G.stop("amb", 2.0)
	G.black(true)
	await G.wait(2.0)
	G.sfx("phone")
	await G.wait(12.0)
	G.goto(11)
