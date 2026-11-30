extends Node3D
## Scene 3: THE DREAM. Night, no rain, drone. Ezra's room -> under the stairs -> basement -> the door.

var h: Dictionary
const WARM := Color(1.0, 0.72, 0.4)


func _ready() -> void:
	var f := ForestGen.new()
	f.clear_zones = [[Vector3(0, 0, 0), 10.0], [Vector3(2, 0, -18), 3.5]]
	add_child(f)
	h = House.build(self)
	_fix_stair_wall()
	# the dream shows the door with no shelf in front of it
	h.bm_door_shelf.position = Vector3(-4.65, -2.0, 3.4)
	House.light_all(h.lamps_upper, WARM, 0.5)
	G.set_env(Color(0.02, 0.03, 0.05), Color(0.2, 0.23, 0.32), 1.0, Color(0.05, 0.06, 0.09), 0.035)
	G.post_fx("blur", 0.7)
	G.post_fx("tint", Color(0.78, 0.88, 1.0))
	G.post_fx("vignette", 0.85)
	G.player.spawn(Vector3(-3.0, 3.0, 3.7), 0)
	G.player.step_kind = "step_wood"


## The basement-stair side wall would seal the bottom of the stairs; shorten it.
func _fix_stair_wall() -> void:
	for c in h.root.get_children():
		if c is MeshInstance3D and c.mesh is BoxMesh and c.mesh.size.is_equal_approx(Vector3(0.1, 3, 5.5)):
			c.scale.z = 3.95 / 5.5
			c.position.z = (0.55 - 3.4) / 2.0


func _to(pos: Vector3, r := 1.5) -> void:
	if G.auto:
		G.player.global_position = pos + Vector3(0, 0.1, 0)
		await G.wait(0.05)
	else:
		await G.reach(pos, r)


func _close_hatch() -> void:
	var p: Node3D = h.hatch.get_meta("panel")
	for c in p.get_children():
		if c is StaticBody3D:
			c.collision_layer = 1
	h.hatch.create_tween().tween_property(h.hatch, "rotation_degrees:x", -90.0, 0.12)


func story() -> void:
	G.black(true)
	G.play("amb", "drone", -12)
	await G.wait(0.5)
	await G.fade_in(2.5)
	await G.wait(1.5)
	G.sfx("creak", -8, 0.7)
	await G.wait(1.5)
	await G.say([["EZRA", "What the hell is that?"]])
	# optional: look under the bed
	G.task("")
	var dm := Node3D.new()
	dm.position = Vector3(-3.0, 4.0, 2.2)
	add_child(dm)
	var hit: Node3D = await G.interact_any([h.bed_b, dm], "Look", Vector3(1.0, 2.0, 0.5))
	B.not_interactable(dm)
	B.not_interactable(h.bed_b)
	if hit == h.bed_b:
		await G.player.look_toward(h.bed_b.global_position + Vector3(0, -0.4, 0.2), 0.8)
		await G.wait(0.8)
		await G.say([["", "Nothing."]])
	await G.say([["EZRA", "It's not coming from this room."]])
	G.play("extra", "hum", -28)
	await G.interact(h.room_b_door, "Open the door", Vector3(1.0, 2.0, 0.5), Vector3(0.45, 1.0, 0))
	B.open_door(h.room_b_door, -100)
	G.vol("extra", -10, 3.0)
	await G.wait(0.8)
	# go slowly downstairs
	await _to(h.stair_top, 1.2)
	await _to(Vector3(4.4, 0, 1.6), 1.5)
	# lights on the ground floor stay out; the handle under the stairs
	await G.interact(h.hatch_handle, "Pull the handle", Vector3(1.0, 0.6, 1.0))
	await G.green_bar(3)
	House.open_hatch(h)
	G.sfx("creak", -2, 0.6)
	G.task("TASK: Go to the basement...")
	await G.wait(0.6)
	await G.smash("COME DOWN", 0.25)
	await G.say([["EZRA", "What?"], ["EZRA", "It's so dark down there, I can't see anything."]])
	# stairs down, two lamps that barely help
	var l0: Node3D = h.lamps_basement[0]
	var l1: Node3D = h.lamps_basement[1]
	await _to(Vector3(4.4, -0.2, 0.0), 1.0)
	G.vol("extra", -22, 4.0)
	await G.interact(l0, "Light the lamp", Vector3(1.2, 1.2, 1.2), Vector3(0, 0.2, 0))
	B.lamp_on(l0, B.LAMP_WARM, 0.25)
	await _to(Vector3(4.4, -1.6, -2.2), 1.0)
	await G.interact(l1, "Light the lamp", Vector3(1.2, 1.2, 1.2), Vector3(0, 0.2, 0))
	B.lamp_on(l1, B.LAMP_WARM, 0.25)
	await _to(Vector3(4.4, -2.9, -3.6), 1.0)
	# hatch slams, pitch black, lighter
	_close_hatch()
	G.sfx("slam")
	G.cam_shake(0.05, 0.4)
	B.lamp_off(l0)
	B.lamp_off(l1)
	G.set_env(Color(0.0, 0.0, 0.0), Color(0.07, 0.08, 0.12), 1.0, Color(0.02, 0.02, 0.03), 0.05)
	G.vol("amb", -16, 1.0)
	await G.wait(1.5)
	G.player.set_lighter(true)
	await G.wait(0.8)
	await G.say([["EZRA", "I need to find the lamps to make anything out."]])
	# the woman
	var j := B.person(self, Vector3(-1.0, -3.0, -1.6), {"face": "june", "skin": Color(0.96, 0.93, 0.9), "shirt": Color(0.85, 0.68, 0.2), "pants": Color(0.12, 0.1, 0.1), "hair": Color(0.1, 0.07, 0.05), "long_hair": true})
	j.rotation_degrees.y = -90
	await _to(Vector3(-0.2, -3.0, -1.6), 1.3)
	j.queue_free()
	G.stop("amb", 0.0)
	await G.wait(1.5)
	await G.scare("june")
	G.play("amb", "drone", -16)
	G.player.set_lighter(true)
	G.cam_shake(0.06, 0.5)
	await G.wait(0.6)
	await G.say([["EZRA", "What the hell?", "shake"]])
	G.breathe(true, -12)
	G.flicker(1.0)
	G.play("music", "tense", -8, true, 2.0)
	# blood to the door
	var pts := [Vector3(-1.0, 0, -1.2), Vector3(-1.8, 0, -0.8), Vector3(-2.5, 0, -0.5), Vector3(-3.1, 0, -0.2), Vector3(-3.6, 0, 0.0), Vector3(-4.1, 0, 0.0)]
	for p in pts:
		B.blood(self, Vector3(p.x, -3.0, p.z), 0.07)
	await _to(Vector3(-3.7, -3.0, 0.0), 1.4)
	await G.choice("Open the door")
	await G.green_bar(3,
		func(i):
			G.sfx("knock", -10 + i * 6, 1.0 - i * 0.12)
			G.cam_shake(0.02 + i * 0.05, 0.3 + i * 0.2)
			await G.wait(0.5),
		func():
			G.sfx("knock", -8)
			G.cam_shake(0.03, 0.3)
			await G.wait(1.2))
	G.stop("music", 0.3)
	G.breathe(false, -40)
	B.open_door(h.hidden_door, -14, 1.5)
	await G.wait(1.5)
	await G.say([["JUNE", "Ezra?", "wavy whisper"]])
	G.stop_all()
	G.sfx("hit")
	G.black(true)
	await G.wait(1.2)
	G.sfx("heartbeat", -4)
	await G.wait(2.0)
	G.goto(4)
