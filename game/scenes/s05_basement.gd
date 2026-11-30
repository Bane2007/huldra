extends Node3D
## Scene 5: THE BASEMENT. Wade with the lamp, the food shelf, Wade leaves, the shelf, the door, five seconds of nothing.

var h: Dictionary
var wade: Node3D
var trap := false
var wade_light: OmniLight3D
const WARM := Color(1.0, 0.72, 0.4)


func _ready() -> void:
	var f := ForestGen.new()
	f.clear_zones = [[Vector3(0, 0, 0), 10.0], [Vector3(2, 0, -18), 3.5]]
	add_child(f)
	h = House.build(self)
	_fix_stair_wall()
	House.open_hatch(h)
	G.set_env(Color(0.0, 0.0, 0.0), Color(0.1, 0.11, 0.15), 1.0, Color(0.03, 0.03, 0.04), 0.06)
	G.player.spawn(Vector3(4.4, 0.0, 0.1), 0)
	G.player.step_kind = "step_wood"
	wade = B.person(self, Vector3(4.4, 0, 1.3), {"face": "wade", "bandage": true, "name": "Wade",
		"jacket": Color(0.24, 0.27, 0.2), "shirt": Color(0.5, 0.48, 0.42), "pants": Color(0.16, 0.18, 0.24), "hair": Color(0.18, 0.12, 0.08)})
	var arm: Node3D = wade.get_node("ArmL")
	B.box(arm, Vector3(0.17, 0.2, 0.19), Vector3(0, -0.62, 0), Color(0.42, 0.1, 0.08), false)
	# the lamp: held in his right hand, light is attached to him
	var lamp_arm: Node3D = wade.get_node("ArmR")
	B.box(lamp_arm, Vector3(0.14, 0.2, 0.14), Vector3(0, -0.8, -0.15), Color(1.0, 0.8, 0.45), false)
	lamp_arm.rotation_degrees.x = -40
	wade_light = OmniLight3D.new()
	wade_light.position = Vector3(0, 1.5, -0.5)
	wade_light.light_color = Color(1.0, 0.75, 0.45)
	wade_light.light_energy = 1.7
	wade_light.omni_range = 7.5
	wade.add_child(wade_light)


func _fix_stair_wall() -> void:
	for c in h.root.get_children():
		if c is MeshInstance3D and c.mesh is BoxMesh and c.mesh.size.is_equal_approx(Vector3(0.1, 3, 5.5)):
			c.scale.z = 3.95 / 5.5
			c.position.z = (0.55 - 3.4) / 2.0


func _wade_y(p: Vector3) -> float:
	if p.x > 3.85:
		if p.z >= 0.4:
			return 0.0
		if p.z > -4.3:
			return -3.0 + (p.z + 4.3) * 3.0 / 4.7
	return -3.0


func _process(_d: float) -> void:
	if is_instance_valid(wade):
		wade.position.y = _wade_y(wade.position)
	if trap:
		var p: Vector3 = G.player.global_position
		if p.x > 3.8 and p.z > -3.6:
			var t := clampf((p.y + 2.0) / 1.3, 0.0, 1.0)
			G.env.fog_density = lerpf(0.06, 0.7, t)
			G.env.fog_light_color = Color(0.45, 0.46, 0.5)
			if p.y > -0.9:
				G.player.global_position = Vector3(4.4, -2.85, -3.9)
				G.env.fog_density = 0.06
				G.env.fog_light_color = Color(0.03, 0.03, 0.04)
				G.sfx("hit", -10)
				G.cam_shake(0.04, 0.4)


func _to(pos: Vector3, r := 1.5) -> void:
	if G.auto:
		G.player.global_position = pos + Vector3(0, 0.1, 0)
		await G.wait(0.05)
	else:
		await G.reach(pos, r)


func _face_player() -> void:
	var p: Vector3 = G.player.global_position
	wade.look_at(Vector3(p.x, wade.global_position.y, p.z), Vector3.UP)


func _walk(pts: Array, speed := 2.2) -> void:
	for p in pts:
		var d: float = wade.position.distance_to(p)
		var flat := Vector3(p.x, wade.position.y, p.z)
		if flat.distance_to(wade.position) > 0.1:
			wade.look_at(flat, Vector3.UP)
		var tw := create_tween()
		tw.tween_property(wade, "position", p, maxf(d / speed, 0.05))
		await tw.finished


func _search(items: Dictionary, label := "Search") -> void:
	var left: Array = items.keys()
	while not left.is_empty():
		var hit: Node3D = await G.interact_any(left, label, Vector3(1.6, 1.6, 1.6))
		left.erase(hit)
		await G.say(items[hit])


func story() -> void:
	G.black(true)
	G.play("amb", "drone", -12)
	await G.wait(0.5)
	await G.fade_in(1.5)
	await G.wait(1.0)
	_face_player()
	await G.say([["WADE", "God, it's cold."], ["WADE", "Stay where I can see you."]])
	G.task("TASK: Search the basement")
	B.follow(wade, 1.8)
	G.player.set_lighter(true)
	await _to(Vector3(4.4, -3.0, -3.8), 1.2)
	var clothes := Node3D.new()
	clothes.position = Vector3(0.5, -2.6, -4.5)
	add_child(clothes)
	await _search({
		h.bm_chair: [["", "A rocking chair. Facing the wall."], ["WADE", "Don't."]],
		clothes: [["", "Women's clothes, folded. A yellow cardigan on top."]],
		h.bm_mirror: [["", "A sheet hangs over the mirror. Ezra's hand stops short of it."]],
	}, "Look")
	# food shelf
	var shelf_pos := Vector3(1.0, -3.0, 3.6)
	B.unfollow(wade)
	await _walk([shelf_pos + Vector3(0, 0, -0.9)], 3.5)
	wade.rotation_degrees.y = 180
	await G.say([["WADE", "Over here!"]])
	await _to(Vector3(0.0, -3.0, 2.2), 1.6)
	await G.say([["", "A shelf of cans. Dozens. Every one is BEN'S BEANS, the labels faded to the colour of old teeth."],
		["WADE", "Oh thank god. Thank god."]])
	await G.interact(h.bm_food_shelf, "Look", Vector3(2.4, 2.0, 1.0))
	G.sfx("click", -4)
	await G.wait(1.5)
	await G.say([["WADE", "Brown Beans, Best Bought...", "whisper"]])
	await G.say([["EZRA", "...Beautiful."]])
	await G.wait(1.2)
	await G.say([["", "He looks at his hand. The bandage is dripping."],
		["WADE", "It's soaked through.\nI need more cloth. Your bag's upstairs."],
		["WADE", "I'll take the lamp up and come straight back. Two minutes."],
		["EZRA", "Leave me the lamp."],
		["WADE", "I need it for the stairs. You've got your lighter."],
		["WADE", "Don't touch anything, Ezra. I mean it."]])
	# Wade goes upstairs with the lamp
	await _walk([Vector3(3.0, -3.0, 0.0), Vector3(3.0, -3.0, -3.9), Vector3(4.4, -3.0, -4.1), Vector3(4.4, 0.0, 0.4), Vector3(4.4, 0.0, 1.6)], 2.4)
	wade.queue_free()
	G.set_env(Color(0.0, 0.0, 0.0), Color(0.05, 0.055, 0.08), 1.0, Color(0.02, 0.02, 0.03), 0.07)
	G.task("")
	trap = true
	await G.wait(2.0)
	G.player.set_lighter(true)
	# blood from where Wade stood, away from the stairs, toward the door
	var a := Vector3(1.0, 0, 3.0)
	var b := Vector3(-4.1, 0, 0.0)
	for i in 9:
		var p := a.lerp(b, i / 8.0)
		B.blood(self, Vector3(p.x + randf_range(-0.15, 0.15), -3.0, p.z + randf_range(-0.15, 0.15)), 0.07)
	await _to(Vector3(-3.6, -3.0, 0.0), 1.5)
	# shelf
	await G.hold("Move the shelf", 2.0)
	G.play("extra", "scrape", -8)
	var tw := create_tween()
	tw.tween_property(h.bm_door_shelf, "position:z", 2.3, 1.6)
	for i in 5:
		var cn := B.can(self, Vector3(-4.6, -1.6 - (i % 3) * 0.5, 0.2 + i * 0.3))
		var dest := Vector3(randf_range(-4.0, -1.0), -2.88, randf_range(-3.0, 3.0))
		var ct := create_tween()
		ct.tween_property(cn, "position", dest, 0.6 + i * 0.15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		G.sfx("can", -8 + i, randf_range(0.85, 1.15))
		await G.wait(0.25)
	await tw.finished
	G.stop("extra", 0.2)
	await G.wait(1.5)
	# whispers: right, left, both, ringing
	G.sfx("whisper_r", -6)
	await G.wait(2.0)
	G.sfx("whisper_l", -6)
	await G.wait(2.0)
	G.sfx("whisper_lr", -4)
	await G.wait(2.0)
	G.ring(-26, 2.0)
	await G.wait(1.5)
	await G.say([["JUNE", "Ezra...", "wavy whisper"]])
	await G.smash("OPEN IT")
	await G.subliminal("june")
	await _to(Vector3(-4.0, -3.0, 0.0), 1.3)
	await G.choice("Open the door")
	G.play("extra", "whisper_lr", -26)
	await G.green_bar(3, func(i):
		G.vol("extra", -22 + i * 8, 0.4)
		G.ring(-22 + i * 4, 0.5)
		G.post_fx("aberr", 1.0 + i * 1.2, 0.4)
		G.cam_shake(0.01 + i * 0.02, 0.4)
		await G.wait(0.5))
	# they stop dead; the door opens; nothing happens
	G.stop_all()
	G.post_fx("aberr", 0.7)
	B.open_door(h.hidden_door, -100, 1.2)
	G.player.can_move = false
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 5200:
		for c in G.get_children():
			if c is AudioStreamPlayer:
				c.stop()
		await get_tree().process_frame
	G.player.can_move = true
	G.goto(6)
