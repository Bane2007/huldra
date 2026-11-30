extends Node3D
## Scene 9: THE INFINITE HOUSE. Endless Piranesi halls, regenerating behind the player.

const CH := 24.0

var halls: Halls
var sky: Node3D
var sun: DirectionalLight3D
var stalker: Node3D = null
var stalk_t := 14.0
var stalk_age := 0.0
var stalk_on := true
var red_k := 0.0       # 0 grey .. 1 red (tweened)


# ---------------------------------------------------------------- streamer
class Halls extends Node3D:
	var chunk := 24.0
	var view := 2
	var open := false
	var stone := Color(0.62, 0.6, 0.58)
	var stone2 := Color(0.48, 0.47, 0.47)
	var water := Color(0.16, 0.2, 0.25)
	var water_e := Color(0.05, 0.08, 0.12)
	var mirror := Color(0.78, 0.84, 0.9)
	var mirror_e := Color(0.35, 0.4, 0.45)
	var first := true
	var redk := 0.0
	var _chunks := {}
	var _seeds := {}
	var _cur := Vector2i(99999, 99999)

	func _process(_d: float) -> void:
		var p: Vector3 = G.player.global_position
		if p.y < -3.0:      # fell into the fog: put the player back on the water
			G.player.global_position = Vector3(p.x, 0.2, p.z)
			G.player.velocity = Vector3.ZERO
		var c := Vector2i(floori(p.x / chunk), floori(p.z / chunk))
		if c != _cur:
			_cur = c
			_update()

	func chunk_at(p: Vector3) -> Vector2i:
		return Vector2i(floori(p.x / chunk), floori(p.z / chunk))

	func regen(k: Vector2i) -> void:
		if _chunks.has(k):
			_chunks[k].queue_free()
			_seeds[k] = randi()
			_chunks[k] = _make(k)

	func regen_all() -> void:
		for k in _chunks.keys():
			_chunks[k].queue_free()
			_seeds[k] = randi()
			_chunks[k] = _make(k)

	func recolor(stone_c: Color, water_c: Color, water_em: Color) -> void:
		stone = stone_c
		stone2 = stone_c.darkened(0.2)
		water = water_c
		water_e = water_em

	func _update() -> void:
		var keep := {}
		for x in range(-view, view + 1):
			for z in range(-view, view + 1):
				var k := Vector2i(_cur.x + x, _cur.y + z)
				keep[k] = true
				if not _chunks.has(k):
					_chunks[k] = _make(k)
		for k in _chunks.keys():
			if not keep.has(k):
				_chunks[k].queue_free()
				_chunks.erase(k)
				_seeds[k] = randi()      # the place behind you becomes somewhere else

	func _col(n: Node3D, pos: Vector3, h: float, r: float) -> void:
		B.cyl(n, r, h, pos + Vector3(0, h / 2, 0), stone, true, 8, r * 0.92)
		B.box(n, Vector3(r * 2.7, 0.8, r * 2.7), pos + Vector3(0, 0.4, 0), stone2, false)
		B.box(n, Vector3(r * 2.7, 0.9, r * 2.7), pos + Vector3(0, h + 0.45, 0), stone2, false)

	func _statue(n: Node3D, pos: Vector3, rng: RandomNumberGenerator) -> void:
		B.box(n, Vector3(2.4, 1.4, 2.4), pos + Vector3(0, 0.7, 0), stone2)
		var g := stone.darkened(0.15)
		var s := B.person(n, pos + Vector3(0, 1.4, 0), {"face": "june", "skin": Color(0.9, 0.88, 0.86), "shirt": g, "pants": g.darkened(0.1), "hair": g.darkened(0.35), "long_hair": true})
		s.scale = Vector3.ONE * rng.randf_range(3.2, 4.4)
		s.rotation_degrees.y = rng.randf_range(0, 360)
		s.add_to_group("statue")

	func _mirror(n: Node3D, pos: Vector3, yaw: float) -> void:
		var m := Node3D.new()
		m.position = pos
		m.rotation_degrees.y = yaw
		n.add_child(m)
		B.box(m, Vector3(4.8, 8.0, 0.5), Vector3(0, 4, 0), stone2)
		var g := B.box(m, Vector3(4.0, 7.2, 0.12), Vector3(0, 4, -0.3), mirror, false)
		g.material_override = B.mat(mirror, null, mirror_e, 0.02)
		var g2 := B.box(m, Vector3(4.0, 7.2, 0.12), Vector3(0, 4, 0.3), mirror, false)
		g2.material_override = g.material_override
		if randi() % 2 == 0:        # someone standing in the glass, behind where you stand
			var dk := Color(0.1, 0.08, 0.04)
			var fx := randf_range(-1.0, 1.0)
			for sd in [-0.38, 0.38]:
				B.box(m, Vector3(0.8, 2.0, 0.03), Vector3(fx, 2.2, sd), dk, false)
				B.box(m, Vector3(0.5, 0.55, 0.03), Vector3(fx, 3.5, sd), dk, false)

	# ---------- the demon's world bleeding in: fake, senseless buildings ----------
	func _fm(c: Color, e := 0.25) -> ShaderMaterial:
		return B.mat(c, null, c * e, 0.1)

	## stretched dark-red flesh segment from a to b (parent local space)
	func _seg(parent: Node3D, a: Vector3, b: Vector3, th: float) -> void:
		var d := b - a
		if d.length() < 0.05:
			return
		var c := Color(0.3, 0.02, 0.03)
		var mi := B.cyl(parent, th, d.length(), (a + b) / 2, c, false, 5, th * 0.7)
		mi.basis = Basis(Quaternion(Vector3.UP, d.normalized()))
		mi.material_override = _fm(c, 0.45)

	func _blob(parent: Node3D, p: Vector3, r: float) -> void:
		var c := Color(0.36, 0.03, 0.04)
		var s := B.sphere(parent, r, p, c, 7)
		s.material_override = _fm(c, 0.4)

	## a vein crawling from `a` along `dir`, wobbling, ending in a bulb
	func _vein(parent: Node3D, a: Vector3, dir: Vector3, length: float, th: float, rng: RandomNumberGenerator) -> void:
		var p := a
		var d := dir.normalized()
		var steps := int(length / 1.6) + 1
		for i in steps:
			d = (d + Vector3(rng.randf_range(-0.5, 0.5), rng.randf_range(-0.3, 0.3), rng.randf_range(-0.5, 0.5))).normalized()
			var q := p + d * 1.6
			_seg(parent, p, q, th * (1.0 - 0.6 * i / steps))
			if rng.randf() < 0.25:
				_blob(parent, q, th * 1.8)
			p = q
		_blob(parent, p, th * 2.2)

	func _floor_veins(n: Node3D, o: Vector3, rng: RandomNumberGenerator, cnt: int) -> void:
		for i in cnt:
			var p := o + Vector3(rng.randf() * chunk, 0.25, rng.randf() * chunk)
			var a := rng.randf() * TAU
			_vein(n, p, Vector3(cos(a), 0.0, sin(a)), rng.randf_range(6, 18), rng.randf_range(0.12, 0.4) * (1.0 + redk), rng)

	func _watch(e: Node3D) -> void:
		e.add_to_group("watch")

	func _tint(c: Color) -> Color:
		return c.lerp(Color(0.55, 0.12, 0.1), redk * 0.8)

	## Facade house with no insides. Front faces local -Z. Returns the holder.
	func _house(n: Node3D, pos: Vector3, sc: float, rng: RandomNumberGenerator, col: bool) -> Node3D:
		var h := Node3D.new()
		h.position = pos
		h.scale = Vector3.ONE * sc
		h.rotation_degrees.y = rng.randf() * 360
		n.add_child(h)
		var pal := [Color(0.72, 0.68, 0.6), Color(0.5, 0.36, 0.26), Color(0.62, 0.64, 0.68), Color(0.78, 0.7, 0.45), Color(0.4, 0.42, 0.4)]
		var c := _tint(pal[rng.randi() % pal.size()])
		var w := rng.randf_range(6, 12)
		var ht := rng.randf_range(5, 9)
		var d := rng.randf_range(4, 8)
		B.box(h, Vector3(w, ht, 0.5), Vector3(0, ht / 2, -d / 2), c, col)
		B.box(h, Vector3(w, ht, 0.5), Vector3(0, ht / 2, d / 2), c.darkened(0.2), false)
		B.box(h, Vector3(0.5, ht, d), Vector3(-w / 2, ht / 2, 0), c.darkened(0.1), false)
		B.box(h, Vector3(0.5, ht, d), Vector3(w / 2, ht / 2, 0), c.darkened(0.1), false)
		var roof := B.cyl(h, w * 0.78, 3.5, Vector3(0, ht + 1.75, 0), _tint(Color(0.3, 0.2, 0.18)), false, 4, 0.0)
		roof.rotation_degrees.y = 45
		B.box(h, Vector3(1.3, 2.4, 0.2), Vector3(rng.randf_range(-w / 3, w / 3), 1.2, -d / 2 - 0.3), Color(0.12, 0.08, 0.06), false)
		var nw := 2 + rng.randi() % 3
		for i in nw:
			var wx := -w / 2 + (i + 0.5) * w / nw
			var wy := ht * rng.randf_range(0.5, 0.75)
			var win := B.box(h, Vector3(1.1, 1.4, 0.15), Vector3(wx, wy, -d / 2 - 0.3), Color(0.02, 0.02, 0.03), false)
			win.material_override = B.mat(Color(0.02, 0.02, 0.03), null, Color(0.03, 0.0, 0.0), 0.0)
			if rng.randf() < 0.2 + redk * 0.5:
				var e := B.angel_eye(h, Vector3(wx, wy, -d / 2 + 0.1), 0.38)
				_watch(e)
		if redk > 0.0 or rng.randf() < 0.3:
			for i in 1 + int(redk * 4.0):
				_vein(h, Vector3(rng.randf_range(-w / 2, w / 2), 0.3, -d / 2 - 0.4), Vector3(rng.randf_range(-0.3, 0.3), 1, 0), rng.randf_range(4, ht + 2), rng.randf_range(0.12, 0.3), rng)
		return h

	func _cabin(n: Node3D, pos: Vector3, sc: float, rng: RandomNumberGenerator, col: bool) -> Node3D:
		var h := Node3D.new()
		h.position = pos
		h.scale = Vector3.ONE * sc
		h.rotation_degrees.y = rng.randf() * 360
		n.add_child(h)
		B.box(h, Vector3(9, 3.6, 7), Vector3(0, 1.8, 0), _tint(B.WOOD), col)
		for s in [-1.0, 1.0]:
			B.box(h, Vector3(5.6, 0.4, 8), Vector3(s * 2.2, 4.4, 0), _tint(B.WOOD_DARK), false, Vector3(0, 0, -s * 38))
		B.box(h, Vector3(3.6, 0.2, 2.0), Vector3(-1.5, 0.1, -4.6), _tint(B.WOOD_DARK), false)
		B.box(h, Vector3(1.0, 2.1, 0.12), Vector3(-1.5, 1.05, -3.55), Color(0.1, 0.07, 0.05), false)
		for x in [1.8, 3.4]:
			var win := B.box(h, Vector3(0.9, 0.9, 0.1), Vector3(x, 1.9, -3.55), Color(1, 0.6, 0.3), false)
			win.material_override = B.mat(Color(1, 0.6, 0.3), null, Color(0.9, 0.5, 0.2), 0.0)
		return h

	func _shed(n: Node3D, pos: Vector3, sc: float, yaw: float) -> void:
		var h := Node3D.new()
		h.position = pos
		h.scale = Vector3.ONE * sc
		h.rotation_degrees.y = yaw
		n.add_child(h)
		B.box(h, Vector3(4, 3, 3), Vector3(0, 1.5, 0), _tint(B.WOOD_DARK), false)
		B.box(h, Vector3(4.4, 0.3, 3.6), Vector3(0, 3.2, 0), _tint(Color(0.2, 0.17, 0.15)), false, Vector3(8, 0, 0))
		B.box(h, Vector3(0.9, 2.0, 0.1), Vector3(0.6, 1.0, -1.55), Color(0.07, 0.05, 0.04), false)

	func _room(n: Node3D, pos: Vector3, rng: RandomNumberGenerator) -> void:
		var r := Node3D.new()
		r.position = pos
		r.rotation_degrees = Vector3(rng.randf_range(-20, 20), rng.randf() * 360, rng.randf_range(-20, 20))
		n.add_child(r)
		var c := _tint(Color(0.55, 0.5, 0.42))
		var s := rng.randf_range(5, 10)
		B.box(r, Vector3(s, 0.4, s), Vector3(0, 0, 0), c.darkened(0.2), false)
		B.box(r, Vector3(s, 4, 0.4), Vector3(0, 2, -s / 2), c, false)
		B.box(r, Vector3(s, 4, 0.4), Vector3(0, 2, s / 2), c, false)
		B.box(r, Vector3(0.4, 4, s), Vector3(-s / 2, 2, 0), c, false)
		B.box(r, Vector3(s * 0.4, 1.0, 0.8), Vector3(0, 0.7, 0), B.WOOD, false)       # a table, nothing else
		var e := B.angel_eye(r, Vector3(0, 2.2, s / 2 - 0.4), 0.5)
		e.rotation_degrees.y = 180
		_watch(e)

	func _feature(n: Node3D, o: Vector3, rng: RandomNumberGenerator) -> void:
		var p := o + Vector3(rng.randf_range(3, 21), 0, rng.randf_range(3, 21))
		var scs := [0.12, 0.3, 0.7, 1.0, 1.0, 1.6, 2.6, 4.0]
		var sc: float = scs[rng.randi() % scs.size()]
		var col := rng.randf() < 0.5
		match rng.randi() % 14:
			0:       # facade standing in the water
				_house(n, p, sc, rng, col)
			1:       # whole building hanging upside down from nothing
				var h := _house(n, p + Vector3(0, rng.randf_range(16, 40), 0), maxf(sc, 0.8), rng, false)
				h.rotation_degrees.x = 180
			2:       # tilted, sinking
				var h := _house(n, p + Vector3(0, -rng.randf_range(0.5, 3), 0), sc, rng, col)
				h.rotation_degrees.z = rng.randf_range(-35, 35) + 20
			3:       # two buildings cutting through each other at wrong angles
				var a := _house(n, p, maxf(sc, 0.8), rng, col)
				var b := _house(n, p + Vector3(rng.randf_range(-3, 3), 1.5, rng.randf_range(-3, 3)), maxf(sc, 0.8) * 1.2, rng, false)
				b.rotation_degrees += Vector3(rng.randf_range(-25, 25), 0, rng.randf_range(-40, 40))
			4:       # floating rooms
				for i in 1 + rng.randi() % 3:
					_room(n, p + Vector3(rng.randf_range(-6, 6), rng.randf_range(6, 26), rng.randf_range(-6, 6)), rng)
			5:       # doors alone in the water
				for i in 1 + rng.randi() % 4:
					var dp := p + Vector3(rng.randf_range(-6, 6), 0, rng.randf_range(-6, 6))
					var fr := Node3D.new()
					fr.position = dp
					fr.rotation_degrees.y = rng.randf() * 360
					fr.scale = Vector3.ONE * (1.0 if rng.randf() < 0.7 else rng.randf_range(2.5, 5.0))
					n.add_child(fr)
					B.box(fr, Vector3(0.25, 2.6, 0.4), Vector3(-0.65, 1.3, 0), B.WOOD_DARK, false)
					B.box(fr, Vector3(0.25, 2.6, 0.4), Vector3(0.65, 1.3, 0), B.WOOD_DARK, false)
					B.box(fr, Vector3(1.55, 0.25, 0.4), Vector3(0, 2.65, 0), B.WOOD_DARK, false)
					var dr := B.door(fr, Vector3(-0.55, 0, 0), 1.1, 2.5, rng.randf_range(0, 80))
			6:       # the cabin, duplicated, half-merged into stone
				var c1 := _cabin(n, p, 1.0, rng, col)
				c1.rotation_degrees.z = rng.randf_range(-15, 15)
				var blk := B.box(n, Vector3(10, 9, 8), p + Vector3(2, 2, 1), _tint(B.STONE), false, Vector3(0, rng.randf() * 90, 0))
				var c2 := _cabin(n, p + Vector3(rng.randf_range(8, 14), -2.0, rng.randf_range(-6, 6)), 1.0, rng, false)
				c2.rotation_degrees.x = rng.randf_range(20, 70)
			7:       # pieces of Wade's car embedded in a wall
				var wl := Node3D.new()
				wl.position = p
				wl.rotation_degrees.y = rng.randf() * 360
				n.add_child(wl)
				B.box(wl, Vector3(12, 12, 2), Vector3(0, 6, 0), _tint(B.STONE), col)
				var car := Node3D.new()
				car.position = Vector3(rng.randf_range(-3, 3), rng.randf_range(2, 7), -1.8)
				car.rotation_degrees = Vector3(rng.randf_range(-50, 50), 0, rng.randf_range(-60, 60))
				wl.add_child(car)
				B.box(car, Vector3(4.2, 1.2, 1.9), Vector3(0, 0, -1), Color(0.2, 0.26, 0.34), false)
				B.box(car, Vector3(2.2, 0.9, 1.7), Vector3(-0.4, 0.9, -1), Color(0.14, 0.18, 0.24), false)
				for wx in [-1.4, 1.4]:
					var wh := B.cyl(car, 0.5, 0.3, Vector3(wx, -0.55, -2.0), Color(0.05, 0.05, 0.05), false, 8)
					wh.rotation_degrees.z = 90
				var hl := B.box(car, Vector3(0.4, 0.3, 0.1), Vector3(2.1, 0.1, -1), Color(1, 0.9, 0.6), false)
				hl.material_override = B.mat(Color(1, 0.9, 0.6), null, Color(0.9, 0.8, 0.5), 0.0)
			8:       # trees growing sideways out of a facade, others hanging upside down
				var h := _house(n, p, maxf(sc, 1.0), rng, col)
				for i in 3:
					var t := B.tree(h, Vector3(rng.randf_range(-3, 3), rng.randf_range(2, 6), -2.5), rng.randf_range(5, 9))
					t.rotation_degrees.x = -90
				for i in 3:
					var t2 := B.tree(n, p + Vector3(rng.randf_range(-8, 8), rng.randf_range(22, 40), rng.randf_range(-8, 8)), rng.randf_range(6, 12))
					t2.rotation_degrees.x = 180
			9:       # giant Ben's Beans can
				var cn := B.can(n, p)
				cn.scale = Vector3.ONE * rng.randf_range(60, 110)
				cn.rotation_degrees = Vector3(0, rng.randf() * 360, rng.randf_range(-30, 30))
			10:      # the shed, repeated, getting smaller
				var dirv := Vector3(cos(rng.randf() * TAU), 0, sin(rng.randf() * TAU))
				var yw := rng.randf() * 360
				for i in 7:
					_shed(n, o + Vector3(12, 0, 12) + dirv * (i * 4.5 - 12) * (1.0 + i * 0.05), 1.5 * pow(0.7, i), yw)
			11:      # stairs that end in a ceiling or a wall
				var a := p
				var ln := rng.randf_range(14, 22)
				var top := rng.randf_range(10, 16)
				B.stairs(n, a, a + Vector3(ln, top, 0), 4.0, _tint(B.STONE), 22)
				for i in 22:
					var hh := top * (i + 1) / 22.0
					B.box(n, Vector3(ln / 22.0 + 0.05, hh, 4.0), a + Vector3(ln * (i + 0.5) / 22, hh / 2, 0), _tint(B.STONE).darkened(0.2), false)
				if rng.randf() < 0.5:
					B.box(n, Vector3(9, 1.0, 7), a + Vector3(ln + 2, top + 2.8, 0), _tint(B.STONE), false)   # ceiling
				else:
					B.box(n, Vector3(1.5, top + 10, 12), a + Vector3(ln + 1.5, top / 2 + 3, 0), _tint(B.STONE), true)   # wall
			12:      # dollhouse beside the colossal
				_house(n, p, 0.12, rng, false)
				var g := _house(n, p + Vector3(rng.randf_range(-8, 8), 0, rng.randf_range(-8, 8)), 3.4, rng, false)
			13:      # a lump of the demon itself
				var cnt := 4 + rng.randi() % 5
				for i in cnt:
					_blob(n, p + Vector3(rng.randf_range(-3, 3), rng.randf_range(0.5, 3), rng.randf_range(-3, 3)), rng.randf_range(1.0, 3.2))
				for i in 4:
					var a := rng.randf() * TAU
					_vein(n, p + Vector3(0, 1, 0), Vector3(cos(a), rng.randf_range(0.2, 1.2), sin(a)), rng.randf_range(6, 16), rng.randf_range(0.2, 0.5), rng)
				var e := B.angel_eye(n, p + Vector3(0, 3.6, -1.0), 1.1)
				_watch(e)

	func _make(k: Vector2i) -> Node3D:
		var n := Node3D.new()
		add_child(n)
		var o := Vector3(k.x * chunk, 0, k.y * chunk)
		var rng := RandomNumberGenerator.new()
		rng.seed = hash(Vector3i(k.x, k.y, _seeds.get(k, 0)))
		# still shallow water
		var fl := B.box(n, Vector3(chunk, 1, chunk), o + Vector3(chunk / 2, -0.5, chunk / 2), water)
		fl.material_override = B.mat(water, null, water_e, 0.04)
		# low stone slabs scattered on the water
		for i in 3:
			B.box(n, Vector3(rng.randf_range(3, 7), 0.12, rng.randf_range(3, 7)), o + Vector3(rng.randf() * chunk, 0.05, rng.randf() * chunk), stone2, false, Vector3(0, rng.randf() * 90, 0))
		var kind := rng.randi() % 8
		var safe := false
		if first and k == Vector2i(0, 0):
			kind = 0
			first = false
			safe = true
		if open:
			_floor_veins(n, o, rng, 10)
			for i in 3:
				var p := o + Vector3(rng.randf_range(2, 22), 0, rng.randf_range(2, 22))
				if rng.randf() < 0.5:
					_col(n, p, rng.randf_range(2, 9), 1.0)           # broken stumps
				else:
					B.box(n, Vector3(3, rng.randf_range(1, 3), 3), p + Vector3(0, 0.8, 0), stone2, false, Vector3(0, rng.randf() * 90, 0))
			return n
		if not safe:
			for i in 2 + rng.randi() % 3:
				_feature(n, o, rng)
			_floor_veins(n, o, rng, int(redk * 6.0) + rng.randi() % 2)
			if rng.randf() > 0.3:
				return n
		match kind:
			0, 1:       # column grid
				for i in 4:
					for j in 4:
						if rng.randf() < 0.22:
							continue
						_col(n, o + Vector3(3 + 6 * i, 0, 3 + 6 * j), rng.randf_range(16, 24), rng.randf_range(0.9, 1.3))
			2:          # colonnade with lintel
				for row in [5.0, 19.0]:
					for i in 6:
						_col(n, o + Vector3(2 + 4 * i, 0, row), 15, 1.0)
					B.box(n, Vector3(chunk, 1.8, 2.6), o + Vector3(chunk / 2, 15.9, row), stone2, false)
				B.box(n, Vector3(chunk, 0.9, 14), o + Vector3(chunk / 2, 18.0, 12), stone2, false)
			3:          # staircase climbing into fog
				var a := o + Vector3(2, 0, 12)
				var t := o + Vector3(22, 16, 12)
				B.stairs(n, a, t, 6.0, stone, 26)
				for i in 26:
					var hh := 16.0 * (i + 1) / 26.0
					B.box(n, Vector3(20.0 / 26 + 0.05, hh, 6.0), a + Vector3(20.0 * (i + 0.5) / 26, hh / 2 - 0.05, 0), stone2, false)
				for s in [-3.1, 3.1]:
					var rl := B.box(n, Vector3(25.6, 1.1, 0.4), a + Vector3(10, 8.4, s), stone, false, Vector3(0, 0, rad_to_deg(atan2(16.0, 20.0))))
					rl.position.y = 8.4 + 0.5
				_col(n, o + Vector3(12, 0, 6), 14, 1.1)
				_col(n, o + Vector3(12, 0, 18), 14, 1.1)
			4:          # arches
				for z in [6.0, 18.0]:
					B.box(n, Vector3(4, 16, 3), o + Vector3(3, 8, z), stone)
					B.box(n, Vector3(4, 16, 3), o + Vector3(21, 8, z), stone)
					B.box(n, Vector3(22, 4, 3), o + Vector3(12, 15.5, z), stone2, false)
					B.box(n, Vector3(10, 2.5, 3), o + Vector3(12, 12.8, z), stone2, false, Vector3(0, 0, 0))
					B.box(n, Vector3(22, 10, 2.4), o + Vector3(12, 22.5, z), stone2, false)
			5:          # statue hall
				for i in 2:
					for j in 2:
						_statue(n, o + Vector3(5 + 14 * i, 0, 5 + 14 * j), rng)
				_col(n, o + Vector3(12, 0, 12), 20, 1.4)
			6:          # mirrors
				for i in 3:
					_mirror(n, o + Vector3(rng.randf_range(3, 21), 0, rng.randf_range(3, 21)), rng.randf_range(0, 180))
				_statue(n, o + Vector3(12, 0, 12), rng)
			7:          # huge wall with doorways
				var gaps := [[6.0, 5.0, 9.0], [17.0, 5.0, 9.0]]
				B.wall(n, o + Vector3(0, 0, 12), o + Vector3(chunk, 0, 12), 0.0, 20.0, stone, gaps, 2.0)
				_mirror(n, o + Vector3(11.5, 0, 9.5), 0)
				_col(n, o + Vector3(3, 0, 4), 18, 1.0)
		return n


# ---------------------------------------------------------------- scene
func _ready() -> void:
	halls = Halls.new()
	halls.chunk = CH
	add_child(halls)
	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, 35, 0)
	sun.light_energy = 0.9
	sun.light_color = Color(0.85, 0.9, 1.0)
	sun.shadow_enabled = false
	add_child(sun)
	sky = Node3D.new()
	add_child(sky)
	sky.visible = false
	for i in 7:
		var c := Color(0.5 - i * 0.04, 0.03, 0.03)
		var pv := Node3D.new()
		pv.position.y = 60 + i * 9
		pv.rotation_degrees.y = i * 51
		pv.set_meta("spd", (0.015 + i * 0.012) * (1 if i % 2 == 0 else -1))
		sky.add_child(pv)
		var s := B.box(pv, Vector3(230 - i * 20, 3, 36), Vector3(55 + i * 6, 0, 0), c, false)
		s.material_override = B.mat(c, null, c * 0.9, 0.0)
	# cracks in the sky (static, bright seams that split the slabs)
	for i in 16:
		var cp := Vector3(randf_range(-90, 90), 50 + randf() * 70, randf_range(-90, 90))
		var cl := randf_range(20, 60)
		var cr := B.box(sky, Vector3(cl, 0.5, 0.5), cp, Color(1, 0.5, 0.3), false, Vector3(randf() * 20, randf() * 360, randf() * 20))
		cr.material_override = B.mat(Color(1, 0.5, 0.3), null, Color(1, 0.45, 0.25), 0.0)
		for j in 3:
			var cr2 := B.box(sky, Vector3(cl * 0.4, 0.4, 0.4), cp + Vector3(randf_range(-8, 8), randf_range(-3, 3), randf_range(-8, 8)), Color(1, 0.5, 0.3), false, Vector3(randf() * 30, randf() * 360, randf() * 30))
			cr2.material_override = cr.material_override
	G.set_env(Color(0.5, 0.52, 0.56), Color(0.55, 0.57, 0.62), 1.0, Color(0.5, 0.52, 0.56), 0.02)
	G.player.spawn(Vector3(12, 0.2, 12), 0)
	G.player.speed = 3.0
	G.post_fx("tint", Color(5, 5, 5))

func _process(d: float) -> void:
	if sky.visible:
		sky.global_position = Vector3(G.player.global_position.x, 0, G.player.global_position.z)
		for pv in sky.get_children():
			if pv.has_meta("spd"):
				pv.rotation.y += pv.get_meta("spd") * d
	halls.redk = red_k
	# window eyes open as you pass
	for e in get_tree().get_nodes_in_group("watch"):
		if not e.has_meta("op") and e.global_position.distance_to(G.player.global_position) < 22.0:
			e.set_meta("op", true)
			B.eye_open(e, 2.2)
	# the red creeps in: stone, water, fog, light
	if red_k > 0.0:
		var k := red_k
		halls.recolor(Color(0.62, 0.6, 0.58).lerp(Color(0.62, 0.16, 0.12), k), Color(0.16, 0.2, 0.25).lerp(Color(0.35, 0.03, 0.03), k), Color(0.05, 0.08, 0.12).lerp(Color(0.3, 0.02, 0.02), k))
		sun.light_color = Color(0.85, 0.9, 1.0).lerp(Color(1.0, 0.25, 0.15), k)
		var fog := Color(0.5, 0.52, 0.56).lerp(Color(0.38, 0.05, 0.04), k)
		G.set_env(fog.darkened(0.2 * k), Color(0.55, 0.57, 0.62).lerp(Color(0.8, 0.2, 0.15), k), 1.0, fog, lerpf(0.02, 0.026, k) if not halls.open else 0.01)
	_stalker(d)
	# statues turn to face you while your back is turned
	var cam: Camera3D = G.player.cam
	var fwd := -cam.global_transform.basis.z
	fwd.y = 0
	fwd = fwd.normalized()
	for s in get_tree().get_nodes_in_group("statue"):
		var to: Vector3 = s.global_position - cam.global_position
		to.y = 0
		if to.length() < 45.0 and to.normalized().dot(fwd) < -0.2:
			s.look_at(Vector3(cam.global_position.x, s.global_position.y, cam.global_position.z), Vector3.UP)


func _set_red(k: float) -> void:
	red_k = k


func _stalker(d: float) -> void:
	if not stalk_on:
		return
	var cam: Camera3D = G.player.cam
	var fwd := -cam.global_transform.basis.z
	fwd.y = 0
	fwd = fwd.normalized()
	if stalker:
		stalk_age += d
		var dir := stalker.global_position - cam.global_position
		dir.y = 0
		dir = dir.normalized()
		if dir.dot(fwd) > cos(deg_to_rad(40)):      # looked at it: it is gone, and so is the place
			var k := halls.chunk_at(stalker.global_position)
			stalker.queue_free()
			stalker = null
			stalk_t = randf_range(12, 22)
			halls.regen(k)
		elif stalk_age > 14.0:
			stalker.queue_free()
			stalker = null
			stalk_t = 6.0
		return
	if not G.player.moving:
		return
	stalk_t -= d
	if stalk_t > 0:
		return
	var side := 1.0 if randf() < 0.5 else -1.0
	var ang := deg_to_rad(randf_range(52, 62)) * side
	var dirv := fwd.rotated(Vector3.UP, ang)
	var pos := Vector3(cam.global_position.x, 0, cam.global_position.z) + dirv * randf_range(9, 13)
	if randf() < 0.55:
		stalker = B.person(self, pos, {"face": "june", "skin": Color(0.96, 0.93, 0.9), "shirt": Color(0.85, 0.68, 0.2), "pants": Color(0.12, 0.1, 0.1), "hair": Color(0.1, 0.07, 0.05), "long_hair": true})
	else:
		stalker = B.person(self, pos, {"face": "wade", "bandage": true, "jacket": Color(0.24, 0.27, 0.2), "shirt": Color(0.5, 0.48, 0.42)})
		stalker.get_node("ArmL").rotation_degrees.x = -75        # holding his left hand
		stalker.get_node("ArmR").rotation_degrees.x = -60
	for c in stalker.find_children("*", "CollisionShape3D", true, false):
		c.disabled = true
	stalker.look_at(Vector3(cam.global_position.x, 0, cam.global_position.z), Vector3.UP)
	stalk_age = 0.0


func story() -> void:
	G.black(false)
	await G.wait(0.4)
	G.post_fx("tint", Color.WHITE, 5.0)
	if G.auto:
		G.post_fx("tint", Color.WHITE)
	await G.wait(1.0 if G.auto else 5.0)
	G.task("TASK: Find June")
	await G.wander(14)

	G.sfx("whisper_l", -8)
	await G.say([["JUNE", "Over here, love.", "wavy"]])
	await G.wander(18)

	G.play("extra", "jingle", -24, false, 4.0)
	await G.wander(22)

	G.sfx("whisper_lr", -8, 1.3)
	G.flicker(1.5)
	await G.say([["JUNE", "You're getting closer.", "wavy"]])
	await G.wander(18)

	G.sfx("whisper_lr", -8, 0.8)
	await G.subliminal("june", 0.08, false)
	await G.say([["JUNE", "Don't look back. You never look back.", "wavy"]])
	await G.wander(16)

	G.sfx("whisper_r", -14, 0.9)
	await G.say([["WADE", "...Maisie...", "whisper"]])
	await G.wander(14)

	# minute two: it turns red
	var tw := create_tween()
	tw.tween_method(_set_red, 0.0, 1.0, 1.0 if G.auto else 45.0)
	G.post_fx("redness", 0.85, 40)
	G.post_fx("tint", Color(1.0, 0.75, 0.7), 40)
	G.sfx("whisper_l", -8, 0.85)
	G.glitch(0.6, 0.8)
	await G.subliminal("hollow", 0.09, true)
	await G.say([["JUNE", "We can stay here forever. Nobody will ever call you again.", "wavy"]])
	await G.wander(32)

	# the halls open out
	stalk_on = false
	if stalker:
		stalker.queue_free()
		stalker = null
	halls.open = true
	halls.view = 3
	halls.regen_all()
	sky.visible = true
	G.set_env(Color(0.35, 0.03, 0.03), Color(0.8, 0.2, 0.15), 1.0, Color(0.38, 0.05, 0.04), 0.01)
	var yw: float = G.player.yaw
	await G.player.look_toward(G.player.cam.global_position + Vector3(-sin(yw) * 30, 40, -cos(yw) * 30), 3.0)
	await G.wander(10)
	await G.fade_out(2.5)
	G.goto(10)
