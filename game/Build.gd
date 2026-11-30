class_name B
extends RefCounted
## Geometry helpers. Everything is low-poly primitives with the PSX material.
## Convention: characters and doors face -Z (Godot forward), so look_at() works.

const SHADER = preload("res://game/psx.gdshader")
static var _mats := {}

# ---------- palette ----------
const WOOD := Color(0.30, 0.20, 0.14)
const WOOD_DARK := Color(0.18, 0.12, 0.09)
const PLASTER := Color(0.42, 0.38, 0.32)
const FOLIAGE := Color(0.07, 0.11, 0.08)
const BARK := Color(0.14, 0.10, 0.08)
const MUD := Color(0.11, 0.09, 0.07)
const STONE := Color(0.25, 0.22, 0.21)
const BLOOD := Color(0.35, 0.02, 0.02)
const SKIN := Color(0.86, 0.70, 0.58)
const LAMP_WARM := Color(1.0, 0.62, 0.32)
const LAMP_RED := Color(1.0, 0.12, 0.08)


static func mat(c: Color, tex: Texture2D = null, emit := Color.BLACK, grime := 0.18) -> ShaderMaterial:
	var key := "%s|%s|%s|%s" % [c, tex, emit, grime]
	if _mats.has(key):
		return _mats[key]
	var m := ShaderMaterial.new()
	m.shader = SHADER
	m.set_shader_parameter("color", c)
	if tex:
		m.set_shader_parameter("tex", tex)
	m.set_shader_parameter("emission", Vector3(emit.r, emit.g, emit.b))
	m.set_shader_parameter("grime", grime)
	_mats[key] = m
	return m


static func _mesh(parent: Node, mesh: Mesh, pos: Vector3, c: Color, rot_deg := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat(c)
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


static func add_col(node: Node3D, shape: Shape3D, offset := Vector3.ZERO) -> StaticBody3D:
	var sb := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	cs.shape = shape
	cs.position = offset
	sb.add_child(cs)
	node.add_child(sb)
	return sb


static func box(parent: Node, size: Vector3, pos: Vector3, c: Color, collide := true, rot_deg := Vector3.ZERO) -> MeshInstance3D:
	var bm := BoxMesh.new()
	bm.size = size
	var mi := _mesh(parent, bm, pos, c, rot_deg)
	if collide:
		var sh := BoxShape3D.new()
		sh.size = size
		add_col(mi, sh)
	return mi


static func cyl(parent: Node, r: float, h: float, pos: Vector3, c: Color, collide := false, sides := 7, top_r := -1.0) -> MeshInstance3D:
	var cm := CylinderMesh.new()
	cm.bottom_radius = r
	cm.top_radius = r if top_r < 0 else top_r
	cm.height = h
	cm.radial_segments = sides
	cm.rings = 1
	var mi := _mesh(parent, cm, pos, c)
	if collide:
		var sh := CylinderShape3D.new()
		sh.radius = r
		sh.height = h
		add_col(mi, sh)
	return mi


static func sphere(parent: Node, r: float, pos: Vector3, c: Color, segs := 8) -> MeshInstance3D:
	var sm := SphereMesh.new()
	sm.radius = r
	sm.height = r * 2
	sm.radial_segments = segs
	sm.rings = segs / 2
	return _mesh(parent, sm, pos, c)


static func quad(parent: Node, size: Vector2, pos: Vector3, tex: Texture2D, rot_deg := Vector3.ZERO, emit := Color.BLACK) -> MeshInstance3D:
	var qm := QuadMesh.new()
	qm.size = size
	var mi := _mesh(parent, qm, pos, Color.WHITE, rot_deg)
	mi.material_override = mat(Color.WHITE, tex, emit, 0.0)
	return mi


## Ramp collider (invisible) + visual steps, from bottom point a to top point b (axis-aligned run).
static func stairs(parent: Node, a: Vector3, b: Vector3, width: float, c: Color, steps := 14) -> void:
	var run := Vector3(b.x - a.x, 0, b.z - a.z)
	var rise := b.y - a.y
	var L := run.length()
	var dirn := run.normalized()
	var yaw := atan2(dirn.x, dirn.z)
	var holder := Node3D.new()
	holder.position = a
	holder.rotation.y = yaw
	parent.add_child(holder)
	for i in steps:
		var f := (i + 0.5) / steps
		box(holder, Vector3(width, 0.08, L / steps + 0.02), Vector3(0, rise * (i + 1) / steps - 0.04, L * f), c, false)
	# ramp: slanted box whose top surface spans the steps
	var ramp_len := sqrt(L * L + rise * rise)
	var ramp := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(width, 0.1, ramp_len)
	cs.shape = sh
	ramp.add_child(cs)
	ramp.position = Vector3(0, rise / 2 - 0.05, L / 2)
	ramp.rotation.x = -atan2(rise, L)
	holder.add_child(ramp)


## Axis-aligned wall from a to b (y ignored), base y0, height h, thickness t.
## gaps: Array of [offset_from_a_to_gap_centre, gap_width, gap_height]
static func wall(parent: Node, a: Vector3, b: Vector3, y0: float, h: float, c: Color, gaps := [], t := 0.2) -> void:
	var along_x := absf(b.x - a.x) > absf(b.z - a.z)
	var L := absf(b.x - a.x) if along_x else absf(b.z - a.z)
	var s := signf(b.x - a.x) if along_x else signf(b.z - a.z)
	var cuts := []
	for g in gaps:
		cuts.append([g[0] - g[1] / 2.0, g[0] + g[1] / 2.0, g[2]])
	cuts.sort_custom(func(p, q): return p[0] < q[0])
	var pos := 0.0
	var seg := func(o0: float, o1: float, yb: float, hh: float):
		if o1 - o0 < 0.01 or hh < 0.01:
			return
		var mid := (o0 + o1) / 2.0 * s
		var size := Vector3(o1 - o0, hh, t) if along_x else Vector3(t, hh, o1 - o0)
		var p := Vector3(a.x + (mid if along_x else 0.0), yb + hh / 2.0, a.z + (0.0 if along_x else mid))
		box(parent, size, p, c)
	for cut in cuts:
		seg.call(pos, cut[0], y0, h)
		seg.call(cut[0], cut[1], y0 + cut[2], h - cut[2])
		pos = cut[1]
	seg.call(pos, L, y0, h)


# ---------- props ----------
static func tree(parent: Node, pos: Vector3, h := 7.0) -> Node3D:
	var t := Node3D.new()
	t.position = pos
	parent.add_child(t)
	cyl(t, 0.22, h, Vector3(0, h / 2, 0), BARK, true, 6, 0.12)
	for i in 3:
		var y := h * (0.45 + i * 0.18)
		var r := 1.6 - i * 0.4
		cyl(t, r, h * 0.3, Vector3(0, y, 0), FOLIAGE, false, 6, 0.0)
	return t


## Oil lamp. Call lamp_on(l) to light it.
static func lamp(parent: Node, pos: Vector3) -> Node3D:
	var l := Node3D.new()
	l.position = pos
	parent.add_child(l)
	box(l, Vector3(0.14, 0.05, 0.14), Vector3(0, 0.025, 0), Color(0.2, 0.18, 0.15), false)
	var glass := box(l, Vector3(0.1, 0.18, 0.1), Vector3(0, 0.14, 0), Color(0.35, 0.32, 0.22), false)
	box(l, Vector3(0.06, 0.04, 0.06), Vector3(0, 0.25, 0), Color(0.2, 0.18, 0.15), false)
	var li := OmniLight3D.new()
	li.position = Vector3(0, 0.3, 0)
	li.omni_range = 5.5
	li.omni_attenuation = 1.2
	li.light_energy = 0.0
	li.shadow_enabled = true
	l.add_child(li)
	l.set_meta("light", li)
	l.set_meta("glass", glass)
	l.set_meta("lit", false)
	return l


static func lamp_on(l: Node3D, c := LAMP_WARM, energy := 1.5) -> void:
	var li: OmniLight3D = l.get_meta("light")
	li.light_color = c
	li.light_energy = energy
	li.set_meta("base", energy)
	li.add_to_group("flicker")
	var g: MeshInstance3D = l.get_meta("glass")
	g.material_override = mat(c, null, c * 1.5, 0.0)
	l.set_meta("lit", true)


static func lamp_off(l: Node3D) -> void:
	var li: OmniLight3D = l.get_meta("light")
	li.light_energy = 0.0
	li.remove_from_group("flicker")
	var g: MeshInstance3D = l.get_meta("glass")
	g.material_override = mat(Color(0.35, 0.32, 0.22))
	l.set_meta("lit", false)


static func can(parent: Node, pos: Vector3) -> Node3D:
	var n := Node3D.new()
	n.position = pos
	parent.add_child(n)
	cyl(n, 0.045, 0.11, Vector3(0, 0.055, 0), Color(0.55, 0.32, 0.14), false, 8)
	var lb := Label3D.new()
	lb.text = "BEN'S\nBEANS"
	lb.font_size = 10
	lb.pixel_size = 0.0025
	lb.modulate = Color(0.95, 0.85, 0.6)
	lb.position = Vector3(0, 0.06, -0.047)
	lb.rotation_degrees.y = 180
	lb.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	n.add_child(lb)
	return n


static func gas_can(parent: Node, pos: Vector3) -> Node3D:
	var n := Node3D.new()
	n.position = pos
	parent.add_child(n)
	box(n, Vector3(0.3, 0.38, 0.16), Vector3(0, 0.19, 0), Color(0.5, 0.08, 0.06), false)
	box(n, Vector3(0.05, 0.08, 0.05), Vector3(0.1, 0.42, 0), Color(0.15, 0.15, 0.15), false)
	return n


static func sledgehammer(parent: Node, pos: Vector3, rot_deg := Vector3.ZERO) -> Node3D:
	var n := Node3D.new()
	n.position = pos
	n.rotation_degrees = rot_deg
	parent.add_child(n)
	box(n, Vector3(0.05, 0.9, 0.05), Vector3(0, 0.45, 0), WOOD, false)
	box(n, Vector3(0.28, 0.13, 0.13), Vector3(0, 0.92, 0), Color(0.22, 0.22, 0.24), false)
	return n


## Door hinged at pos (left edge), opening width w along local +X, facing -Z.
static func door(parent: Node, pos: Vector3, w := 1.0, h := 2.1, yaw_deg := 0.0, c := WOOD_DARK) -> Node3D:
	var hinge := Node3D.new()
	hinge.position = pos
	hinge.rotation_degrees.y = yaw_deg
	parent.add_child(hinge)
	var p := box(hinge, Vector3(w, h, 0.08), Vector3(w / 2, h / 2, 0), c)
	box(p, Vector3(0.06, 0.06, 0.12), Vector3(w * 0.38, 0, 0), Color(0.5, 0.45, 0.3), false)
	hinge.set_meta("panel", p)
	return hinge


static func open_door(d: Node3D, angle := -100.0, t := 0.9) -> void:
	var p: Node3D = d.get_meta("panel")
	for c in p.get_children():
		if c is StaticBody3D:
			c.collision_layer = 0
	d.create_tween().tween_property(d, "rotation_degrees:y", d.rotation_degrees.y + angle, t).set_trans(Tween.TRANS_SINE)


static func close_door(d: Node3D, yaw_deg: float, t := 0.15) -> void:
	var p: Node3D = d.get_meta("panel")
	for c in p.get_children():
		if c is StaticBody3D:
			c.collision_layer = 1
	d.create_tween().tween_property(d, "rotation_degrees:y", yaw_deg, t)


## Marks node as interactable for the player's E ray. Adds an Area3D if it has no collider.
static func interactable(node: Node3D, label: String, size := Vector3(0.8, 0.8, 0.8), offset := Vector3.ZERO) -> Node3D:
	node.set_meta("interact", label)
	if not node.has_node("IArea"):
		var a := Area3D.new()
		a.name = "IArea"
		var cs := CollisionShape3D.new()
		var sh := BoxShape3D.new()
		sh.size = size
		cs.shape = sh
		cs.position = offset
		a.add_child(cs)
		node.add_child(a)
	return node


static func not_interactable(node: Node3D) -> void:
	if node.has_meta("interact"):
		node.remove_meta("interact")
	if node.has_node("IArea"):
		node.get_node("IArea").queue_free()


# ---------- characters (Mouthwashing-ish: sculpted low-poly humans, painted faces) ----------
static func face_tex(kind: String, skin := SKIN) -> ImageTexture:
	# 48px painted faces. Uncanny on purpose: sunken sockets, pinprick pupils, too-still stare.
	var im := Image.create(48, 48, false, Image.FORMAT_RGBA8)
	im.fill(skin)
	var dark := Color(0.08, 0.04, 0.04)
	var shade := skin.darkened(0.3)
	var deep := skin.darkened(0.55)
	var sclera := Color(0.93, 0.9, 0.84)
	var r := func(x, y, w, h, c): im.fill_rect(Rect2i(x, y, w, h), c)
	# cheek / jaw shading common to all
	for y in 48:
		for x in 48:
			var dx := (x - 23.5) / 24.0
			var dy := (y - 22.0) / 26.0
			var k := clampf(dx * dx * 0.9 + maxf(dy, 0.0) * 0.35, 0.0, 1.0)
			im.set_pixel(x, y, im.get_pixel(x, y).lerp(deep, k * 0.55))
	var eyes := func(ex: int, ey: int, w: int, h: int, pupil: int, iris: Color, wide: bool):
		for side in [0, 1]:
			var x0: int = ex if side == 0 else 48 - ex - w
			r.call(x0 - 2, ey - 2, w + 4, h + 4, deep)            # sunken socket
			r.call(x0 - 1, ey + h + 1, w + 2, 2, shade.darkened(0.3))  # bags
			r.call(x0, ey, w, h, sclera)
			var px: int = x0 + w / 2 - pupil / 2
			var py: int = ey + h / 2 - pupil / 2
			if not wide:
				r.call(px - 1, py - 1, pupil + 2, pupil + 2, iris)
			r.call(px, py, pupil, pupil, dark)
			r.call(x0, ey, w, 1, dark)                             # upper lid line
			for i in 3:
				im.set_pixel(x0 + randi() % w, ey + 1 + randi() % maxi(h - 1, 1), Color(0.75, 0.3, 0.3))  # veins
	match kind:
		"wade":
			r.call(10, 13, 11, 3, dark); r.call(27, 13, 11, 3, dark)
			eyes.call(11, 17, 9, 5, 2, Color(0.3, 0.22, 0.12), false)
			r.call(23, 21, 2, 9, shade); r.call(21, 29, 6, 2, deep)
			r.call(16, 36, 16, 2, dark); r.call(18, 38, 12, 1, deep)
			for i in 120:
				im.set_pixel(10 + randi() % 28, 30 + randi() % 16, shade.darkened(0.2))
		"wade_scared":
			r.call(10, 10, 11, 3, dark); r.call(27, 10, 11, 3, dark)
			eyes.call(10, 15, 11, 8, 2, Color(0.3, 0.22, 0.12), true)
			r.call(23, 22, 2, 8, shade)
			r.call(17, 33, 14, 9, dark); r.call(19, 35, 10, 5, Color(0.3, 0.03, 0.03))
			r.call(19, 33, 10, 2, sclera)
			r.call(11, 25, 2, 14, Color(0.55, 0.7, 0.8)); r.call(36, 25, 2, 12, Color(0.55, 0.7, 0.8))
			for i in 120:
				im.set_pixel(10 + randi() % 28, 30 + randi() % 16, shade.darkened(0.2))
		"ezra":
			r.call(11, 15, 10, 2, dark); r.call(27, 15, 10, 2, dark)
			eyes.call(12, 18, 8, 4, 2, Color(0.25, 0.3, 0.35), false)
			r.call(11, 23, 10, 3, deep); r.call(27, 23, 10, 3, deep)
			r.call(23, 21, 2, 9, shade)
			r.call(18, 36, 12, 1, dark)
		"june":
			r.call(12, 15, 9, 1, dark); r.call(27, 15, 9, 1, dark)
			eyes.call(12, 18, 9, 5, 3, Color(0.35, 0.25, 0.1), false)
			r.call(23, 23, 2, 6, shade)
			r.call(19, 34, 10, 3, Color(0.55, 0.15, 0.15)); r.call(20, 35, 8, 1, Color(0.3, 0.05, 0.05))
		"hollow":
			# heavenly, pale, beautiful. Only the eyes are wrong: glassy, all-black, perfectly still.
			im.fill(Color(0.96, 0.93, 0.9))
			for y in 48:
				for x in 48:
					var dx3 := (x - 23.5) / 24.0
					var dy3 := (y - 24.0) / 24.0
					im.set_pixel(x, y, im.get_pixel(x, y).lerp(Color(0.82, 0.76, 0.76), clampf(dx3 * dx3 * 0.7 + maxf(dy3, 0.0) * 0.2, 0.0, 1.0)))
			r.call(11, 28, 6, 3, Color(0.95, 0.8, 0.8)); r.call(31, 28, 6, 3, Color(0.95, 0.8, 0.8))  # faint blush
			r.call(12, 15, 9, 1, Color(0.35, 0.25, 0.22)); r.call(27, 15, 9, 1, Color(0.35, 0.25, 0.22))  # soft arched brows
			im.set_pixel(11, 16, Color(0.35, 0.25, 0.22)); im.set_pixel(36, 16, Color(0.35, 0.25, 0.22))
			for side in [0, 1]:
				var x0: int = 12 if side == 0 else 27
				r.call(x0, 19, 9, 5, Color(0.02, 0.02, 0.03))          # almond, all black
				r.call(x0 + 1, 18, 7, 1, Color(0.02, 0.02, 0.03))
				r.call(x0 + 1, 24, 7, 1, Color(0.02, 0.02, 0.03))
				r.call(x0 - 1, 18, 11, 1, Color(0.1, 0.06, 0.06))      # lashes
				im.set_pixel(x0 + (6 if side == 0 else 2), 20, Color(1, 1, 1))  # glassy highlight
			r.call(23, 24, 2, 6, Color(0.86, 0.8, 0.78)); r.call(22, 30, 4, 1, Color(0.8, 0.72, 0.7))
			r.call(19, 35, 10, 2, Color(0.72, 0.36, 0.38)); r.call(20, 37, 8, 1, Color(0.6, 0.28, 0.3))  # soft lips
		"hollow_void":
			im.fill(Color(0.9, 0.87, 0.83))
			for y in 48:
				for x in 48:
					var dx2 := (x - 23.5) / 24.0
					im.set_pixel(x, y, im.get_pixel(x, y).lerp(Color(0.6, 0.55, 0.55), dx2 * dx2 * 0.6))
			# void eyes: too big, perfectly black, dripping
			r.call(9, 14, 12, 12, Color.BLACK); r.call(27, 14, 12, 12, Color.BLACK)
			r.call(10, 13, 10, 1, Color.BLACK); r.call(28, 13, 10, 1, Color.BLACK)
			r.call(12, 26, 4, 8, Color.BLACK); r.call(13, 34, 2, 6, Color.BLACK)
			r.call(33, 26, 3, 12, Color.BLACK); r.call(34, 38, 1, 4, Color.BLACK)
			r.call(23, 24, 2, 5, Color(0.7, 0.65, 0.63))
			# smile, slightly too wide
			r.call(14, 36, 20, 1, Color(0.35, 0.08, 0.08)); r.call(13, 35, 2, 1, Color(0.35, 0.08, 0.08)); r.call(33, 35, 2, 1, Color(0.35, 0.08, 0.08))
		_:
			pass
	return ImageTexture.create_from_image(im)


## Sculpted low-poly head: deformed sphere with jaw, cheeks, brow, nose, sockets, chin.
## Face texture is projected from the front; the back/sides sample plain skin.
## hair_mode: 0 = skin head, 1 = short hair shell, 2 = long hair shell.
static var _head_cache := {}

static func head_mesh(hair_mode := 0) -> ArrayMesh:
	if _head_cache.has(hair_mode):
		return _head_cache[hair_mode]
	var RX := 0.118
	var RY := 0.148
	var RZ := 0.13
	var rings := 12
	var segs := 14
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pts := []
	for i in rings + 1:
		var row := []
		var th := PI * i / rings
		for j in segs + 1:
			var ph := TAU * j / segs
			var u := Vector3(sin(th) * sin(ph), cos(th), -sin(th) * cos(ph))  # -Z is the face
			var p := Vector3(u.x * RX, u.y * RY, u.z * RZ)
			var front := clampf(-u.z, 0.0, 1.0)
			if u.y < 0.0:                                   # jaw taper + chin
				var k := pow(-u.y, 1.4)
				p.x *= 1.0 - 0.38 * k
				p.z *= 1.0 - 0.2 * k * (1.0 - front)
				if front > 0.6:
					p.z -= 0.012 * k * front
			if u.y > 0.15:                                  # skull wider at top/back
				p.z += 0.012 * u.y * (1.0 - front)
			p.z += 0.02 * front * (1.0 - absf(u.x) * 1.4)   # flatten cheeks, keep centre forward
			if front > 0.5:
				var nose := exp(-pow(u.x / 0.12, 2) - pow((u.y + 0.12) / 0.2, 2))
				p.z -= 0.03 * nose
				var brow := exp(-pow((u.y - 0.2) / 0.08, 2)) * (1.0 - absf(u.x))
				p.z -= 0.008 * brow
				for sx in [-1.0, 1.0]:                      # eye sockets
					var s := exp(-pow((u.x - 0.33 * sx) / 0.13, 2) - pow((u.y - 0.08) / 0.1, 2))
					p.z += 0.012 * s
			if hair_mode > 0:
				var is_face := front > 0.25 and u.y < 0.45
				if is_face:
					p *= 0.9                                # tuck the face part inside the head
				else:
					p *= 1.08
					if hair_mode == 2 and u.y < 0.3 and front < 0.55:
						p.y -= 0.22 * clampf(0.3 - u.y, 0.0, 1.0) * 1.6
						p.x *= 1.12
						p.z *= 1.08
			row.append(p)
		pts.append(row)
	var uv_of := func(p: Vector3) -> Vector2:
		if p.z > 0.0:
			return Vector2(0.03, 0.5)                       # back of head = skin pixel
		return Vector2(0.5 + p.x / (RX * 2.1), 0.5 - p.y / (RY * 2.0))
	for i in rings:
		for j in segs:
			var a: Vector3 = pts[i][j]
			var b: Vector3 = pts[i][j + 1]
			var c: Vector3 = pts[i + 1][j]
			var d: Vector3 = pts[i + 1][j + 1]
			for v in [a, c, b, b, c, d]:
				st.set_uv(uv_of.call(v))
				st.add_vertex(v)
	st.generate_normals()
	var m := st.commit()
	_head_cache[hair_mode] = m
	return m


static func _limb(parent: Node, r0: float, r1: float, h: float, pos: Vector3, c: Color, sz := 1.0) -> MeshInstance3D:
	var m := cyl(parent, r0, h, pos, c, false, 8, r1)
	m.scale.z = sz
	return m


## Builds a person at pos, facing -Z. o keys: shirt, pants, hair, skin, face, bandage(bool), long_hair(bool),
## jacket(Color, optional open jacket over shirt), name.
## Pivots for posing: "LegL","LegR" (hip) with child "Knee"; "ArmL","ArmR" (shoulder) with child "Elbow";
## "Torso"; "Head" (neck) whose mesh "Head/Face" carries the face texture.
static func person(parent: Node, pos: Vector3, o := {}) -> Node3D:
	var root := Node3D.new()
	root.name = o.get("name", "Person")
	root.position = pos
	parent.add_child(root)
	var skin: Color = o.get("skin", SKIN)
	var shirt: Color = o.get("shirt", Color(0.3, 0.33, 0.24))
	var pants: Color = o.get("pants", Color(0.16, 0.18, 0.24))
	var hair: Color = o.get("hair", Color(0.18, 0.12, 0.08))
	var shoe := Color(0.08, 0.07, 0.06)
	# legs: hip pivot at 0.86, thigh 0.42, knee pivot, shin 0.4, shoe
	for side in [-1, 1]:
		var leg := Node3D.new()
		leg.name = "LegL" if side < 0 else "LegR"
		leg.position = Vector3(0.095 * side, 0.86, 0)
		root.add_child(leg)
		_limb(leg, 0.085, 0.065, 0.44, Vector3(0, -0.22, 0), pants, 1.0)
		var knee := Node3D.new()
		knee.name = "Knee"
		knee.position = Vector3(0, -0.44, 0)
		leg.add_child(knee)
		_limb(knee, 0.063, 0.048, 0.4, Vector3(0, -0.2, 0), pants, 1.0)
		var foot := sphere(knee, 0.06, Vector3(0, -0.4, -0.05), shoe, 6)
		foot.scale = Vector3(0.9, 0.55, 1.9)
	# torso: pelvis, belly, chest, shoulders
	var torso := Node3D.new()
	torso.name = "Torso"
	torso.position = Vector3(0, 1.15, 0)
	root.add_child(torso)
	_limb(torso, 0.15, 0.16, 0.16, Vector3(0, -0.25, 0), pants, 0.72)
	_limb(torso, 0.15, 0.175, 0.42, Vector3(0, 0.03, 0), shirt, 0.62)
	var chest := sphere(torso, 0.175, Vector3(0, 0.2, 0), o.get("jacket", shirt), 10)
	chest.scale = Vector3(1.0, 0.55, 0.62)
	if o.has("jacket"):
		var jk: Color = o["jacket"]
		_limb(torso, 0.165, 0.185, 0.46, Vector3(0, 0.03, 0.012), jk, 0.64)
		box(torso, Vector3(0.1, 0.44, 0.02), Vector3(0, 0.04, -0.112), shirt, false)  # open front shows shirt
	_limb(torso, 0.05, 0.045, 0.1, Vector3(0, 0.33, 0), skin, 1.0)   # neck
	# arms: shoulder pivot 1.42, upper 0.3, elbow, forearm 0.27, hand
	for side in [-1, 1]:
		var arm := Node3D.new()
		arm.name = "ArmL" if side < 0 else "ArmR"
		arm.position = Vector3(0.19 * side, 1.42, 0)
		arm.rotation_degrees.z = -6.0 * side
		root.add_child(arm)
		sphere(arm, 0.062, Vector3.ZERO, o.get("jacket", shirt), 8)
		_limb(arm, 0.06, 0.05, 0.3, Vector3(0, -0.15, 0), o.get("jacket", shirt), 1.0)
		var el := Node3D.new()
		el.name = "Elbow"
		el.position = Vector3(0, -0.3, 0)
		el.rotation_degrees.x = -8
		arm.add_child(el)
		_limb(el, 0.048, 0.04, 0.27, Vector3(0, -0.135, 0), o.get("jacket", shirt), 1.0)
		var bandaged: bool = side < 0 and o.get("bandage", false)
		var hand := sphere(el, 0.05, Vector3(0, -0.31, 0), Color(0.82, 0.78, 0.72) if bandaged else skin, 6)
		hand.scale = Vector3(0.75, 1.3, 0.5)
		if bandaged:
			var stain := sphere(el, 0.042, Vector3(0.005, -0.3, -0.012), BLOOD, 6)
			stain.scale = Vector3(0.8, 1.2, 0.6)
			_limb(el, 0.046, 0.044, 0.1, Vector3(0, -0.24, 0), Color(0.78, 0.72, 0.66), 1.0)
	# head: pivot at neck top (1.5); head centre +0.15
	var head := Node3D.new()
	head.name = "Head"
	head.position = Vector3(0, 1.5, 0)
	root.add_child(head)
	var face := MeshInstance3D.new()
	face.name = "Face"
	face.mesh = head_mesh(0)
	face.position = Vector3(0, 0.15, 0)
	face.material_override = mat(Color.WHITE, face_tex(o.get("face", "wade"), skin), Color.BLACK, 0.06)
	head.add_child(face)
	for side in [-1, 1]:
		var ear := sphere(head, 0.032, Vector3(0.115 * side, 0.14, 0.01), skin.darkened(0.1), 6)
		ear.scale = Vector3(0.5, 1.2, 0.9)
	var hm := MeshInstance3D.new()
	hm.name = "Hair"
	hm.mesh = head_mesh(2 if o.get("long_hair", false) else 1)
	hm.position = Vector3(0, 0.15, 0)
	hm.material_override = mat(hair, null, Color.BLACK, 0.35)
	head.add_child(hm)
	var sh := CapsuleShape3D.new()
	sh.radius = 0.3
	sh.height = 1.8
	add_col(root, sh, Vector3(0, 0.9, 0))
	return root


static func set_face(p: Node3D, kind: String, skin := SKIN) -> void:
	var f: MeshInstance3D = p.get_node("Head/Face")
	f.material_override = mat(Color.WHITE, face_tex(kind, skin), Color.BLACK, 0.06)


## Kneeling upright: knees on the ground, shins back, hands clasped, head bowed.
static func pose_kneel(p: Node3D) -> void:
	for n in ["LegL", "LegR"]:
		p.get_node(n).position.y = 0.46
		p.get_node(n).rotation_degrees.x = 0
		p.get_node(n + "/Knee").rotation_degrees.x = -90
	p.get_node("Torso").position.y = 0.75
	p.get_node("Torso").rotation_degrees.x = -12
	p.get_node("ArmL").position.y = 1.0
	p.get_node("ArmR").position.y = 1.0
	p.get_node("Head").position.y = 1.08
	p.get_node("ArmL").rotation_degrees = Vector3(25, 0, 12)     # hands clasped in front, praying
	p.get_node("ArmR").rotation_degrees = Vector3(25, 0, -12)
	p.get_node("ArmL/Elbow").rotation_degrees.x = 95
	p.get_node("ArmR/Elbow").rotation_degrees.x = 95
	p.get_node("Head").rotation_degrees.x = -25


## Seated (car / chair): thighs forward, shins down, forearms forward.
static func pose_sit(p: Node3D) -> void:
	for n in ["LegL", "LegR"]:
		p.get_node(n).rotation_degrees.x = 90
		p.get_node(n + "/Knee").rotation_degrees.x = -90
	p.get_node("ArmL").rotation_degrees.x = 12                  # hands resting on the thighs
	p.get_node("ArmR").rotation_degrees.x = 12
	p.get_node("ArmL/Elbow").rotation_degrees.x = 70
	p.get_node("ArmR/Elbow").rotation_degrees.x = 70


## A watching eye (white ball, gold iris, black pupil) facing -Z. Use look_at on it.
static func eye(parent: Node, pos: Vector3, size := 0.12) -> Node3D:
	var n := Node3D.new()
	n.position = pos
	parent.add_child(n)
	var ball := sphere(n, size, Vector3.ZERO, Color(0.9, 0.86, 0.8), 8)
	ball.material_override = mat(Color(0.9, 0.86, 0.8), null, Color(0.25, 0.22, 0.2), 0.05)
	var iris := cyl(n, size * 0.55, size * 0.1, Vector3(0, 0, -size * 0.92), Color(0.85, 0.6, 0.1), false, 8)
	iris.rotation_degrees.x = 90
	iris.material_override = mat(Color(0.85, 0.6, 0.1), null, Color(0.5, 0.3, 0.0), 0.0)
	var pupil := cyl(n, size * 0.25, size * 0.12, Vector3(0, 0, -size * 0.98), Color.BLACK, false, 6)
	pupil.rotation_degrees.x = 90
	pupil.material_override = mat(Color.BLACK, null, Color.BLACK, 0.0)
	return n


## Ethereal eye (seraph style): glowing pale-gold, small halo disc behind, starts CLOSED (a slit).
## Open slowly with eye_open(); never pop eyes in, always open them.
static func angel_eye(parent: Node, pos: Vector3, size := 0.1) -> Node3D:
	var n := eye(parent, pos, size)
	var halo := cyl(n, size * 1.45, size * 0.04, Vector3(0, 0, size * 0.5), Color(1, 0.88, 0.55), false, 14)
	halo.rotation_degrees.x = 90
	halo.material_override = mat(Color(1, 0.88, 0.55), null, Color(0.7, 0.55, 0.3), 0.0)
	n.scale = Vector3(1, 0.04, 1)
	return n


static func eye_open(e: Node3D, t := 1.6) -> void:
	e.create_tween().tween_property(e, "scale", Vector3.ONE, t).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


static func eye_close(e: Node3D, t := 0.12) -> void:
	e.create_tween().tween_property(e, "scale", Vector3(1, 0.04, 1), t)


static func eye_blink(e: Node3D) -> void:
	var tw := e.create_tween()
	tw.tween_property(e, "scale:y", 0.04, 0.08)
	tw.tween_property(e, "scale:y", 1.0, 0.25)


## Symmetric eye formations around `center` (in parent space), returned closed; open them in waves.
## kind "halo": ring behind the head.  "wings": two mirrored fans of rows spreading from the back.
## "veil": vertical columns falling from the shoulders like a dress/veil.
static func eye_formation(parent: Node, center: Vector3, kind: String, count: int, radius := 0.5, size := 0.05) -> Array:
	var out := []
	match kind:
		"halo":
			for i in count:
				var a := TAU * i / count
				out.append(angel_eye(parent, center + Vector3(cos(a) * radius, sin(a) * radius, 0.15), size))
		"wings":
			var per := maxi(count / 2, 1)
			var rows := 4
			for side in [-1.0, 1.0]:
				for i in per:
					var row := i % rows
					var k := float(i / rows) / maxf(float(per / rows), 1.0)
					var a := lerpf(-0.35, 1.25, k)
					var rr := radius * (0.45 + 0.2 * row)
					out.append(angel_eye(parent, center + Vector3(side * (0.18 + cos(a) * rr), sin(a) * rr * 0.9, 0.2 + 0.1 * row), size * (1.0 - 0.12 * row)))
		"veil":
			var cols := 7
			for i in count:
				var c := i % cols
				var r := i / cols
				out.append(angel_eye(parent, center + Vector3((c - cols / 2) * radius / cols * 2.0, -r * size * 2.6, 0.12 + absf(c - cols / 2) * 0.03), size))
	return out


## Blood drop decal on the ground.
static func blood(parent: Node, pos: Vector3, r := 0.06) -> MeshInstance3D:
	var m := cyl(parent, r, 0.01, pos + Vector3(0, 0.005, 0), BLOOD, false, 6)
	m.material_override = mat(BLOOD, null, Color(0.12, 0, 0), 0.0)
	return m


## Falling rain attached to node (usually the player). Returns the particles node.
static func rain(follow: Node3D, heavy := false) -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.amount = 1600 if heavy else 500
	p.lifetime = 1.2
	p.position = Vector3(0, 7, 0)
	p.visibility_aabb = AABB(Vector3(-12, -12, -12), Vector3(24, 24, 24))
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(10, 0.5, 10)
	pm.direction = Vector3(0.05, -1, 0)
	pm.spread = 2
	pm.initial_velocity_min = 11 if heavy else 8
	pm.initial_velocity_max = 14 if heavy else 10
	pm.gravity = Vector3(0, -6, 0)
	p.process_material = pm
	var dm := BoxMesh.new()
	dm.size = Vector3(0.012, 0.35, 0.012)
	var sm := StandardMaterial3D.new()
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sm.albedo_color = Color(0.6, 0.62, 0.68, 0.5)
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	dm.material = sm
	p.draw_pass_1 = dm
	follow.add_child(p)
	return p


## Big flat ground plane with collision.
static func ground(parent: Node, size: float, c := MUD, y := 0.0) -> MeshInstance3D:
	return box(parent, Vector3(size, 1, size), Vector3(0, y - 0.5, 0), c)


## Makes `node` follow the player at `dist` (walks, faces player). Remove with unfollow().
static func follow(node: Node3D, dist := 2.2, speed := 2.4) -> void:
	var f := preload("res://game/Follow.gd").new()
	f.name = "Follow"
	f.dist = dist
	f.speed = speed
	node.add_child(f)


static func unfollow(node: Node3D) -> void:
	if node.has_node("Follow"):
		node.get_node("Follow").queue_free()
