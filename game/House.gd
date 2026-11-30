class_name House
extends RefCounted
## The cabin, its basement, the hidden room and the shed. Shared by scenes 2-8.
## Coordinates (metres): house footprint x[-5,5] z[-5,5], front wall z=+5 (front door faces +Z),
## ground floor y=0, upper floor y=3, roof y=6, basement y=-3.
## Stairs up: bottom (4.4,0,-4.2) -> top (4.4,3,0.8). Hatch under them at (4.4,0,0.1).
## Basement stairs: (4.4,0,0.4) -> (4.4,-3,-4.3). Hidden door: basement west wall x=-5, z=0.
## Hollow room behind it: x[-8.5,-5] z[-1.8,1.8]. Shed: centre (2,0,-18), door faces +Z.
##
## build() returns a Dictionary:
##   root, front_door, back_door, hatch (hinge), hatch_handle (Node3D at handle),
##   lamps_ground (6: 4 living + 2 kitchen), lamps_upper (4: corridor 2, room A 1, room B 1),
##   lamps_basement (5: 2 stair, 3 room), bed_a, bed_b (Node3D, A = Wade's, B = Ezra's),
##   room_a_door, room_b_door, stair_top (Vector3), stair_bottom (Vector3),
##   kitchen_cupboards (Array of Node3D), living_shelf, drawers (Array of Node3D),
##   bm_food_shelf, bm_door_shelf (shelf in front of hidden door), hidden_door (hinge),
##   bm_mirror, bm_chair, hollow_center (Vector3), shed_door (hinge), shed_gas (Array of Node3D),
##   shed_hammer (Node3D), shed_tools (Node3D), upper_block (StaticBody3D blocking stairs, null if open)

static func build(parent: Node3D) -> Dictionary:
	var d := {}
	var root := Node3D.new()
	root.name = "House"
	parent.add_child(root)
	d.root = root
	var W := B.WOOD
	var WD := B.WOOD_DARK
	var P := B.PLASTER

	# ---------- floors / ceilings ----------
	# ground floor slab with basement-stair hole x[3.9,4.9] z[-2.7,0.6]
	B.box(root, Vector3(8.9, 0.2, 10), Vector3(-0.55, -0.1, 0), WD)
	B.box(root, Vector3(0.1, 0.2, 10), Vector3(4.95, -0.1, 0), WD)
	B.box(root, Vector3(1.0, 0.2, 4.4), Vector3(4.4, -0.1, 2.8), WD)
	B.box(root, Vector3(1.0, 0.2, 2.3), Vector3(4.4, -0.1, -3.85), WD)
	# upper floor slab with stairwell hole x[3.8,5] z[-4.4,0.8]
	B.box(root, Vector3(8.8, 0.2, 10), Vector3(-0.6, 2.9, 0), WD)
	B.box(root, Vector3(1.2, 0.2, 4.2), Vector3(4.4, 2.9, 2.9), WD)
	B.box(root, Vector3(1.2, 0.2, 0.6), Vector3(4.4, 2.9, -4.7), WD)
	B.box(root, Vector3(10, 0.2, 10), Vector3(0, 5.9, 0), WD)       # ceiling of upper
	# pitched roof (two slabs) + porch
	B.box(root, Vector3(10.6, 0.25, 6.2), Vector3(0, 7.0, 2.6), Color(0.12, 0.1, 0.1), false, Vector3(25, 0, 0))
	B.box(root, Vector3(10.6, 0.25, 6.2), Vector3(0, 7.0, -2.6), Color(0.12, 0.1, 0.1), false, Vector3(-25, 0, 0))
	B.box(root, Vector3(10, 0.15, 2.2), Vector3(0, -0.05, 6.1), WD)
	B.box(root, Vector3(10.4, 0.15, 2.4), Vector3(0, 2.8, 6.1), Color(0.12, 0.1, 0.1), false)
	for x in [-4.8, 4.8]:
		B.box(root, Vector3(0.15, 2.8, 0.15), Vector3(x, 1.4, 7.1), WD)

	# ---------- outer walls (ground: 0..3, upper: 3..6) ----------
	for y0 in [0.0, 3.0]:
		var front_gaps: Array = [[3.0, 1.1, 2.1]] if y0 == 0.0 else []
		B.wall(root, Vector3(-5, 0, 5), Vector3(5, 0, 5), y0, 3, W, front_gaps)
		var back_gaps: Array = [[7.0, 1.0, 2.1]] if y0 == 0.0 else []
		B.wall(root, Vector3(-5, 0, -5), Vector3(5, 0, -5), y0, 3, W, back_gaps)
		B.wall(root, Vector3(-5, 0, -5), Vector3(-5, 0, 5), y0, 3, W)
		B.wall(root, Vector3(5, 0, -5), Vector3(5, 0, 5), y0, 3, W)
	# window glass (dark, faintly lit from outside)
	for wp in [Vector3(2.5, 1.5, 5.12), Vector3(-2.5, 4.5, 5.12), Vector3(2.5, 4.5, 5.12)]:
		B.box(root, Vector3(1.0, 1.0, 0.04), wp, Color(0.15, 0.17, 0.2), false)
	B.box(root, Vector3(0.04, 1.0, 1.0), Vector3(-5.12, 1.5, 0), Color(0.15, 0.17, 0.2), false)

	d.front_door = B.door(root, Vector3(-2.55, 0, 5.0), 1.1, 2.1, 0)   # opens with B.open_door
	d.back_door = B.door(root, Vector3(1.5, 0, -5.0), 1.0, 2.1, 0)

	# ---------- ground interior ----------
	# kitchen: x[1,3.8] z[-5,0]; partition walls with doorways
	B.wall(root, Vector3(1, 0, -5), Vector3(1, 0, 0), 0, 3, P, [[3.5, 1.2, 2.2]])
	B.wall(root, Vector3(1, 0, 0), Vector3(3.8, 0, 0), 0, 3, P, [[1.4, 1.2, 2.2]])
	# stair side wall (separates stairs from kitchen), open toward living room at z>0
	B.wall(root, Vector3(3.8, 0, -5), Vector3(3.8, 0, 0), 0, 3, P)
	# living room furniture
	B.box(root, Vector3(2.2, 0.5, 0.9), Vector3(-3.4, 0.25, 1.0), Color(0.25, 0.16, 0.14))      # couch
	B.box(root, Vector3(2.2, 0.6, 0.2), Vector3(-3.4, 0.8, 0.6), Color(0.25, 0.16, 0.14), false)
	B.box(root, Vector3(1.2, 0.45, 0.7), Vector3(-1.4, 0.22, 1.2), WD)                         # table
	B.box(root, Vector3(1.6, 1.0, 0.6), Vector3(-1.5, 0.5, 4.5), Color(0.12, 0.1, 0.1))        # fireplace
	B.box(root, Vector3(0.9, 0.6, 0.3), Vector3(-1.5, 0.35, 4.32), Color(0.03, 0.02, 0.02), false)
	d.living_shelf = B.box(root, Vector3(2.0, 2.2, 0.45), Vector3(-1.0, 1.1, -4.7), WD)
	for i in 10:
		B.box(d.living_shelf, Vector3(0.12, 0.3, 0.3), Vector3(-0.85 + i * 0.18, -0.25 + (i % 3) * 0.6, 0), Color(0.3 + 0.05 * (i % 3), 0.15, 0.12), false)
	d.drawers = []
	for i in 2:
		var dr := B.box(root, Vector3(0.9, 0.9, 0.5), Vector3(-4.6, 0.45, -2.0 - i * 1.2), WD)
		d.drawers.append(dr)
	# kitchen counters / cupboards
	d.kitchen_cupboards = []
	for i in 3:
		var cb := B.box(root, Vector3(0.8, 0.9, 0.6), Vector3(1.5 + i * 0.85, 0.45, -4.6), Color(0.28, 0.24, 0.2))
		d.kitchen_cupboards.append(cb)
		var up := B.box(root, Vector3(0.8, 0.6, 0.35), Vector3(1.5 + i * 0.85, 2.2, -4.75), Color(0.28, 0.24, 0.2))
		d.kitchen_cupboards.append(up)
	B.box(root, Vector3(0.9, 0.8, 0.9), Vector3(2.5, 0.4, -2.2), WD)                            # kitchen table

	# lamps: living 4, kitchen 2
	d.lamps_ground = [
		B.lamp(root, Vector3(-1.4, 0.45, 1.2)), B.lamp(root, Vector3(-4.6, 0.9, -2.0)),
		B.lamp(root, Vector3(-1.5, 1.0, 4.5)), B.lamp(root, Vector3(-0.2, 2.2, -4.7)),
		B.lamp(root, Vector3(2.5, 0.8, -2.2)), B.lamp(root, Vector3(3.2, 0.9, -4.6)),
	]

	# ---------- stairs up ----------
	B.stairs(root, Vector3(4.4, 0, -4.2), Vector3(4.4, 3.0, 0.8), 1.1, WD, 15)
	d.stair_bottom = Vector3(4.4, 0, -4.6)
	d.stair_top = Vector3(4.4, 3.0, 1.4)
	# railing on the open side of stairwell upstairs
	B.box(root, Vector3(0.08, 1.0, 5.0), Vector3(3.8, 3.5, -1.9), WD)

	# ---------- upper floor ----------
	# corridor z[0.8,2.2] running west from the landing; bedrooms north z[2.2,5]; bathroom south
	B.wall(root, Vector3(-5, 0, 2.2), Vector3(3.8, 0, 2.2), 3, 3, P, [[2.0, 0.9, 2.1], [6.6, 0.9, 2.1]])
	B.wall(root, Vector3(-1, 0, 2.2), Vector3(-1, 0, 5), 3, 3, P)
	B.wall(root, Vector3(-5, 0, 0.8), Vector3(3.8, 0, 0.8), 3, 3, P, [[3.0, 0.9, 2.1]])
	B.wall(root, Vector3(3.8, 0, 2.2), Vector3(3.8, 0, 5), 3, 3, P)
	d.room_b_door = B.door(root, Vector3(-3.45, 3.0, 2.2), 0.9, 2.1, 0)   # room B: x[-5,-1] (Ezra)
	d.room_a_door = B.door(root, Vector3(1.15, 3.0, 2.2), 0.9, 2.1, 0)    # room A: x[-1,3.8] (Wade)
	d.bed_a = B.box(root, Vector3(1.0, 0.5, 2.0), Vector3(2.8, 3.25, 3.9), Color(0.35, 0.33, 0.3))
	d.bed_b = B.box(root, Vector3(1.0, 0.5, 2.0), Vector3(-4.3, 3.25, 3.9), Color(0.35, 0.33, 0.3))
	B.box(d.bed_a, Vector3(0.8, 0.12, 0.4), Vector3(0, 0.3, 0.75), Color(0.6, 0.58, 0.55), false)
	B.box(d.bed_b, Vector3(0.8, 0.12, 0.4), Vector3(0, 0.3, 0.75), Color(0.6, 0.58, 0.55), false)
	d.lamps_upper = [
		B.lamp(root, Vector3(3.0, 3.0, 1.5)), B.lamp(root, Vector3(-3.0, 3.0, 1.5)),
		B.lamp(root, Vector3(1.8, 3.0, 4.6)), B.lamp(root, Vector3(-2.0, 3.0, 4.6)),
	]

	# ---------- basement ----------
	d.hatch = B.door(root, Vector3(3.9, 0.02, 0.6), 1.0, 3.3, 0, Color(0.22, 0.15, 0.1))
	d.hatch.rotation_degrees = Vector3(-90, 0, 0)    # lies flat over the hole, hinged at z=0.6
	d.hatch_handle = Node3D.new()
	d.hatch_handle.position = Vector3(4.4, 0.08, 0.1)
	root.add_child(d.hatch_handle)
	B.box(d.hatch_handle, Vector3(0.3, 0.06, 0.06), Vector3.ZERO, Color(0.45, 0.4, 0.3), false)
	B.stairs(root, Vector3(4.4, 0, 0.4), Vector3(4.4, -3.0, -4.3), 1.0, WD, 15)
	B.box(root, Vector3(10, 0.2, 10), Vector3(0, -3.1, 0), B.STONE)
	B.wall(root, Vector3(-5, 0, -5), Vector3(5, 0, -5), -3, 3, B.STONE)
	B.wall(root, Vector3(-5, 0, 5), Vector3(5, 0, 5), -3, 3, B.STONE)
	B.wall(root, Vector3(5, 0, -5), Vector3(5, 0, 5), -3, 3, B.STONE)
	B.wall(root, Vector3(-5, 0, -5), Vector3(-5, 0, 5), -3, 3, B.STONE, [[5.0, 1.0, 2.1]])
	B.box(root, Vector3(0.1, 3, 3.75), Vector3(3.85, -1.5, -1.325), B.STONE)  # stair side wall (open at the bottom)
	d.bm_food_shelf = B.box(root, Vector3(2.0, 1.8, 0.5), Vector3(1.0, -2.1, 4.6), WD)
	for row in 3:
		for i in 8:
			B.can(d.bm_food_shelf, Vector3(-0.8 + i * 0.22, -0.8 + row * 0.6, 0))
	B.box(root, Vector3(1.8, 0.9, 0.7), Vector3(-2.5, -2.55, -4.4), WD)    # workbench
	d.bm_chair = Node3D.new()
	d.bm_chair.position = Vector3(-3.5, -3.0, 3.8)
	d.bm_chair.rotation_degrees.y = 200
	root.add_child(d.bm_chair)
	B.box(d.bm_chair, Vector3(0.5, 0.08, 0.5), Vector3(0, 0.45, 0), WD)
	B.box(d.bm_chair, Vector3(0.5, 0.7, 0.06), Vector3(0, 0.8, 0.22), WD, false)
	B.box(d.bm_chair, Vector3(0.5, 0.06, 0.08), Vector3(0, 0.03, 0), WD, false)
	B.box(root, Vector3(0.6, 0.4, 0.4), Vector3(0.5, -2.8, -4.5), Color(0.75, 0.6, 0.2), false)  # folded clothes (yellow)
	d.bm_mirror = B.box(root, Vector3(0.9, 1.6, 0.1), Vector3(-4.8, -2.1, -2.6), Color(0.8, 0.8, 0.78), true, Vector3(0, 90, 0))
	# hidden door + shelf in front of it
	d.hidden_door = B.door(root, Vector3(-5.0, -3.0, 0.5), 1.0, 2.1, 90, Color(0.2, 0.13, 0.1))
	d.bm_door_shelf = B.box(root, Vector3(0.5, 2.0, 1.6), Vector3(-4.65, -2.0, 0), WD)
	for row in 3:
		for i in 6:
			var cn := B.can(d.bm_door_shelf, Vector3(0, -0.8 + row * 0.6, -0.6 + i * 0.22))
			cn.rotation_degrees.y = 90
	d.lamps_basement = [
		B.lamp(root, Vector3(4.6, -0.9, -1.0)), B.lamp(root, Vector3(4.6, -2.1, -3.0)),
		B.lamp(root, Vector3(-2.5, -2.1, -4.4)), B.lamp(root, Vector3(1.0, -1.15, 4.6)),
		B.lamp(root, Vector3(-3.0, -2.95, 2.0)),
	]
	# hollow room behind hidden door
	B.box(root, Vector3(3.5, 0.2, 3.6), Vector3(-6.75, -3.1, 0), WD)
	B.box(root, Vector3(3.5, 0.2, 3.6), Vector3(-6.75, -0.1, 0), WD)
	B.wall(root, Vector3(-8.5, 0, -1.8), Vector3(-5, 0, -1.8), -3, 3, W)
	B.wall(root, Vector3(-8.5, 0, 1.8), Vector3(-5, 0, 1.8), -3, 3, W)
	B.wall(root, Vector3(-8.5, 0, -1.8), Vector3(-8.5, 0, 1.8), -3, 3, W)
	d.hollow_center = Vector3(-7.2, -3.0, 0)

	# ---------- shed ----------
	var shed := Node3D.new()
	shed.position = Vector3(2, 0, -18)
	root.add_child(shed)
	B.box(shed, Vector3(3.2, 0.1, 3.2), Vector3(0, 0.05, 0), WD)
	B.wall(shed, Vector3(-1.6, 0, 1.6), Vector3(1.6, 0, 1.6), 0, 2.5, W, [[1.6, 1.0, 2.0]])
	B.wall(shed, Vector3(-1.6, 0, -1.6), Vector3(1.6, 0, -1.6), 0, 2.5, W)
	B.wall(shed, Vector3(-1.6, 0, -1.6), Vector3(-1.6, 0, 1.6), 0, 2.5, W)
	B.wall(shed, Vector3(1.6, 0, -1.6), Vector3(1.6, 0, 1.6), 0, 2.5, W)
	B.box(shed, Vector3(3.6, 0.15, 3.6), Vector3(0, 2.6, 0), Color(0.12, 0.1, 0.1))
	d.shed_door = B.door(shed, Vector3(-0.5, 0, 1.6), 1.0, 2.0, 0)
	d.shed_tools = Node3D.new()
	d.shed_tools.position = Vector3(0, 0, -1.45)
	shed.add_child(d.shed_tools)
	B.box(d.shed_tools, Vector3(2.6, 1.2, 0.04), Vector3(0, 1.5, 0), Color(0.22, 0.17, 0.12), false)  # pegboard
	B.box(d.shed_tools, Vector3(0.05, 0.35, 0.05), Vector3(-1.0, 1.6, 0.05), WD, false)               # hammer
	B.box(d.shed_tools, Vector3(0.14, 0.06, 0.06), Vector3(-1.0, 1.8, 0.05), Color(0.3, 0.3, 0.3), false)
	B.box(d.shed_tools, Vector3(0.03, 0.3, 0.03), Vector3(-0.6, 1.55, 0.05), Color(0.5, 0.2, 0.1), false)  # screwdriver
	B.box(d.shed_tools, Vector3(0.4, 0.04, 0.1), Vector3(-0.2, 1.9, 0.05), Color(0.35, 0.35, 0.35), false)  # saw
	d.shed_hammer = B.sledgehammer(d.shed_tools, Vector3(0.7, 1.0, 0.08))
	d.shed_gas = [B.gas_can(shed, Vector3(-0.8, 0.1, -0.6)), B.gas_can(shed, Vector3(-0.3, 0.1, -0.9)), B.gas_can(shed, Vector3(0.9, 0.1, -0.5))]
	var shed_lamp := OmniLight3D.new()
	shed_lamp.position = Vector3(0, 2.2, 0)
	shed_lamp.light_color = Color(0.5, 0.5, 0.55)
	shed_lamp.light_energy = 0.4
	shed_lamp.omni_range = 4
	shed.add_child(shed_lamp)
	d.shed_root = shed
	return d


## Open the hatch (rotates up and disables its collision).
static func open_hatch(d: Dictionary) -> void:
	var h: Node3D = d.hatch
	var p: Node3D = h.get_meta("panel")
	for c in p.get_children():
		if c is StaticBody3D:
			c.collision_layer = 0
	h.create_tween().tween_property(h, "rotation_degrees:x", 20.0, 0.8).set_trans(Tween.TRANS_BACK)


## Light every lamp in an array.
static func light_all(lamps: Array, c := B.LAMP_WARM, e := 1.5) -> void:
	for l in lamps:
		B.lamp_on(l, c, e)
