extends Node3D
## Scene 2: THE FOREST. Crashed car, blood trail, Wade, whispers, beans, the house, lamps, sleep.

const HOUSE_DIST := 32.0

var f: ForestGen
var car: Node3D
var car_door: Node3D
var wade: Node3D
var wade_lamp: OmniLight3D
var holder: Node3D        # parent of the house, positioned when it "loads in"
var h: Dictionary
var blocker: StaticBody3D
var bump_area: Area3D
var bump_cd := false
var wade_pos := Vector3(-14, 0, -26)


func _ready() -> void:
	G.black(true)
	G.set_env(Color(0.0, 0.0, 0.0), Color(0.15, 0.16, 0.17), 1.0, Color(0.07, 0.08, 0.08), 0.065)
	f = ForestGen.new()
	f.clear_zones = [[Vector3(0, 0, 0), 9.0]]
	# clear a corridor along the blood trail and around Wade
	var p0 := Vector3(2.0, 0, 0.5)
	for i in 6:
		f.clear_zones.append([p0.lerp(wade_pos, i / 5.0), 3.0])
	add_child(f)
	_build_car()
	holder = Node3D.new()
	add_child(holder)
	# seat the player in the wreck
	G.player.seat(car.to_global(Vector3(0.5, -0.38, 0.25)), car.rotation_degrees.y + 25, 120)
	B.rain(G.player, false)


func _build_car() -> void:
	car = Node3D.new()
	car.rotation_degrees = Vector3(0, 20, 5)
	add_child(car)
	var body := Color(0.26, 0.3, 0.27)
	var dark := Color(0.13, 0.13, 0.14)
	var seat := Color(0.4, 0.28, 0.2)
	var moon := OmniLight3D.new()  # cold light leaking into the wreck
	moon.position = Vector3(0.3, 1.3, -0.2)
	moon.light_color = Color(0.6, 0.7, 0.85)
	moon.light_energy = 0.9
	moon.omni_range = 3.0
	car.add_child(moon)
	B.box(car, Vector3(2.0, 0.12, 4.6), Vector3(0, 0.0, 0.3), dark, false)
	B.box(car, Vector3(0.12, 0.7, 4.6), Vector3(-1.0, 0.4, 0.3), body, false)
	B.box(car, Vector3(0.12, 0.2, 4.6), Vector3(-1.0, 1.55, 0.3), body, false)
	B.box(car, Vector3(0.12, 0.2, 4.6), Vector3(1.0, 1.55, 0.3), body, false)
	B.box(car, Vector3(2.1, 0.1, 4.6), Vector3(0, 1.68, 0.3), Color(0.1, 0.11, 0.1), false)
	B.box(car, Vector3(2.0, 1.2, 0.1), Vector3(0, 1.0, 2.6), dark, false)
	for x in [-1.0, 1.0]:
		B.box(car, Vector3(0.1, 1.0, 0.1), Vector3(x, 1.1, -0.95), body, false, Vector3(-20, 0, 0))
		B.box(car, Vector3(0.1, 1.0, 0.12), Vector3(x, 1.1, 1.0), body, false)
	B.box(car, Vector3(2.0, 0.1, 0.12), Vector3(0, 1.62, -1.1), body, false)
	B.box(car, Vector3(2.0, 0.55, 0.6), Vector3(0, 0.45, -0.85), Color(0.2, 0.18, 0.17), false)
	B.box(car, Vector3(1.9, 0.12, 1.4), Vector3(0, 0.65, -1.9), body, false, Vector3(8, 0, 0))   # crumpled hood
	for x in [-0.5, 0.5]:
		B.box(car, Vector3(0.7, 0.2, 0.8), Vector3(x, 0.3, 0.3), seat, false)
		B.box(car, Vector3(0.7, 0.9, 0.18), Vector3(x, 0.8, 0.8), seat, false, Vector3(-8, 0, 0))
	B.box(car, Vector3(1.8, 0.25, 0.8), Vector3(0, 0.32, 1.7), seat, false)
	B.box(car, Vector3(1.8, 0.85, 0.2), Vector3(0, 0.85, 2.15), seat, false)
	# right-hand door (hinged at its front edge), closed
	car_door = Node3D.new()
	car_door.position = Vector3(1.0, 0.0, -0.7)
	car.add_child(car_door)
	B.box(car_door, Vector3(0.06, 0.75, 1.5), Vector3(0, 0.55, 0.85), body, false)
	# the tree it hit
	B.tree(self, car.to_global(Vector3(0.1, 0, -3.0)), 9.0)
	# one cracked headlight still lit, flickering; plus a dim cabin light
	var sp := SpotLight3D.new()
	sp.position = Vector3(0.0, 0.8, -2.4)
	sp.spot_range = 14.0
	sp.spot_angle = 45.0
	sp.light_energy = 3.0
	sp.light_color = Color(1.0, 0.92, 0.7)
	sp.set_meta("base", 3.0)
	sp.add_to_group("flicker")
	car.add_child(sp)
	var cab := OmniLight3D.new()
	cab.position = Vector3(0, 1.3, 0.4)
	cab.omni_range = 3.5
	cab.light_energy = 0.5
	cab.light_color = Color(0.6, 0.7, 0.7)
	car.add_child(cab)
	var amb := OmniLight3D.new()                      # keeps the wreck readable from outside
	amb.position = Vector3(0, 2.5, 3.0)
	amb.omni_range = 9.0
	amb.light_energy = 0.7
	amb.light_color = Color(0.7, 0.75, 0.8)
	car.add_child(amb)
	# hazard lights still blinking: an orange pulse you can see through the fog to find the wreck
	for hx in [-0.85, 0.85]:
		var hz := OmniLight3D.new()
		hz.position = Vector3(hx, 0.8, 2.7)
		hz.omni_range = 14.0
		hz.light_color = Color(1.0, 0.55, 0.1)
		car.add_child(hz)
		var lamp_box := B.box(car, Vector3(0.22, 0.12, 0.05), Vector3(hx, 0.8, 2.66), Color(1, 0.55, 0.1), false)
		var blink := hz.create_tween().set_loops()
		blink.tween_callback(func(): hz.light_energy = 2.2; lamp_box.material_override = B.mat(Color(1, 0.55, 0.1), null, Color(1, 0.5, 0.05), 0.0))
		blink.tween_interval(0.5)
		blink.tween_callback(func(): hz.light_energy = 0.0; lamp_box.material_override = B.mat(Color(0.3, 0.15, 0.05)))
		blink.tween_interval(0.5)


# ---------------------------------------------------------------- helpers
func _yaw_to(from: Vector3, to: Vector3) -> float:
	return rad_to_deg(atan2(-(to.x - from.x), -(to.z - from.z)))


func _face(n: Node3D, target: Vector3) -> void:
	n.rotation.y = deg_to_rad(_yaw_to(n.global_position, target))


func _make_wade(pos: Vector3) -> void:
	wade = B.person(self, pos, {"face": "wade_scared", "bandage": true, "name": "Wade", "jacket": Color(0.24, 0.27, 0.2), "shirt": Color(0.5, 0.48, 0.42)})
	wade_lamp = OmniLight3D.new()                     # keeps his face readable
	wade_lamp.position = Vector3(0.45, 1.0, -0.9)
	wade_lamp.omni_range = 3.2
	wade_lamp.light_energy = 0.9
	wade_lamp.light_color = Color(0.75, 0.85, 0.8)
	wade.add_child(wade_lamp)


func _woman(pos: Vector3) -> Node3D:
	var w := B.person(self, pos, {"face": "june", "skin": Color(0.96, 0.93, 0.9), "name": "Woman", "shirt": Color(0.85, 0.68, 0.2),
		"pants": Color(0.12, 0.1, 0.1), "hair": Color(0.1, 0.07, 0.05), "long_hair": true})
	var l := OmniLight3D.new()
	l.position = Vector3(0, 1.8, -1.0)
	l.omni_range = 4.0
	l.light_energy = 0.8
	l.light_color = Color(0.8, 0.85, 1.0)
	w.add_child(l)
	_face(w, G.player.global_position)
	return w


## A pale figure at the edge of the fog that is gone when you look back.
func _edge_figure(dist := 14.0, side := 1.0) -> void:
	var y: float = G.player.yaw
	var fwd := Vector3(-sin(y), 0, -cos(y))
	var right := Vector3(cos(y), 0, -sin(y))
	var p: Vector3 = G.player.global_position + fwd * dist * 0.6 + right * side * dist * 0.5
	var w := _woman(Vector3(p.x, 0, p.z))
	await G.wait(3.5)
	w.queue_free()


func _house_pos(v: Vector3) -> Vector3:
	return holder.to_global(v)


func _bump(body: Node) -> void:
	if body != G.player or bump_cd:
		return
	bump_cd = true
	await G.say([["EZRA", "I'd better light this floor up first...", ""]])
	await G.wait(1.0)
	bump_cd = false


func _light_lamps(lamps: Array, label: String) -> void:
	var remaining := lamps.duplicate()
	while remaining.size() > 0:
		var n: Node3D = await G.interact_any(remaining, label)
		G.sfx("lighter", -6)
		await G.wait(0.3)
		B.lamp_on(n)
		remaining.erase(n)


# ---------------------------------------------------------------- story
func story() -> void:
	G.play("amb", "rain_light", -10, true, 3.0)
	G.post_fx("blur", 2.0)
	G.post_fx("dark", 0.8)
	await G.wait(1.5)
	G.fade_in(3.0)
	G.post_fx("blur", 0.0, 4.0)
	G.post_fx("dark", 0.0, 4.0)
	await G.wait(3.5)

	# ---- get out of the car
	G.task("TASK: Get out of the car")
	await G.player.look_toward(car_door.global_position + car.global_basis * Vector3(0, 0.6, 0.8), 1.2)
	await G.interact(car_door, "Open the door", Vector3(1.2, 1.4, 2.0), Vector3(0, 0.6, 0.8))
	await G.green_bar(3, func(_i): G.sfx("knock", -4); G.cam_shake(0.01, 0.2))
	G.sfx("creak")
	create_tween().tween_property(car_door, "rotation_degrees:y", -60.0, 0.6)
	await G.wait(0.8)
	G.task("")
	var out := car.to_global(Vector3(2.4, 0, 0.3))
	G.player.unseat()
	G.player.spawn(out, _yaw_to(out, car.global_position) + 180.0)
	var hull := BoxShape3D.new()     # the wreck is solid once you're out of it
	hull.size = Vector3(2.0, 1.7, 4.8)
	B.add_col(car, hull, Vector3(0, 0.85, 0.2))
	await G.wait(1.0)
	await G.say([["EZRA", "This doesn't make sense.", ""], ["EZRA", "I need to find Wade.", ""]])

	# ---- the trail
	G.task("TASK: Find Wade")
	var p0 := Vector3(2.0, 0, 0.5)
	# a wet, glinting trail you can actually follow, plus Wade's ragged breathing to walk toward
	var n_drops := int(p0.distance_to(wade_pos) / 0.8)
	var wet := B.mat(B.BLOOD, null, Color(0.45, 0.02, 0.02), 0.0)
	for i in n_drops:
		var p := p0.lerp(wade_pos, float(i + 1) / n_drops)
		p += Vector3(randf_range(-0.25, 0.25), 0, randf_range(-0.25, 0.25))
		B.blood(self, p, randf_range(0.07, 0.14)).material_override = wet
	_make_wade(wade_pos)
	var sob := AudioStreamPlayer3D.new()
	sob.stream = load("res://game/audio/breath.wav").duplicate()
	sob.stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	sob.stream.loop_end = int(sob.stream.get_length() * sob.stream.mix_rate)
	sob.unit_size = 5.0
	sob.volume_db = 4.0
	sob.position = wade_pos + Vector3(0, 1.2, 0)
	add_child(sob)
	sob.play()
	wade.get_node("ArmL").rotation_degrees.x = -50
	await get_tree().process_frame
	_face(wade, p0)
	await G.reach(wade_pos + Vector3(0, 0, 3.0), 3.5)
	_edge_figure(16.0, -1.0)
	await G.wait(0.5)
	G.task("")
	sob.queue_free()
	G.play("music", "tense", -6, true, 0.2)
	G.sfx("stinger", -6)
	_face(wade, G.player.global_position)
	await G.player.look_toward(wade.global_position + Vector3(0, 1.6, 0), 0.6)
	await G.say([["WADE", "OH GOD, EZRA, LEAVE ME ALONE.", "shake"], ["WADE", "YOU'RE A FUCKING PSYCHO.", "shake"]])
	await G.say([["EZRA", "Calm down, Wade."]])
	await G.say([["WADE", "CALM DOWN? DO YOU SEE WHERE YOU GOT US?", "shake"], ["WADE", "IT DOESN'T EVEN MAKE SENSE.", "shake"]])
	await G.say([["WADE", "WE WERE RIGHT NEXT TO THE ROAD, AND NOW WE'RE SOMEWHERE ELSE..."]])
	await G.say([["EZRA", "Yes, it doesn't make sense. So we need to find a way out of this hell."]])
	G.vol("music", -24, 3.0)
	B.set_face(wade, "wade")
	await G.wait(1.0)
	await G.say([["WADE", "I don't trust you."], ["WADE", "You'll go ballistic again."]])
	await G.say([["EZRA", "Wade, I'm fine. I just asked you to turn the car around..."],
		["EZRA", "I wasn't feeling well. I was tired, and I think I'd had too much to drink..."],
		["EZRA", "But I'm better now."], ["EZRA", "How's your hand, Wade?"]])
	await G.say([["WADE", "It's... bleeding, but it's nothing big."], ["WADE", "I didn't have any bandages, so I used some of your clothes."]])
	await G.say([["EZRA", "What about the car? Our phones?"]])
	await G.say([["WADE", "Neither works anymore..."]])
	await G.say([["EZRA", "We're both exhausted..."], ["EZRA", "We need something to eat."]])
	await G.say([["WADE", "There was some food in the car."]])
	await G.say([["EZRA", "Let's go back to the car."]])
	G.stop("music", 3.0)

	# ---- wander, whispers, the woman
	G.task("TASK: Get back to the car")
	await G.wander(20)
	G.sfx("whisper_r", -4)
	await G.wander(10)
	G.sfx("whisper_l", -4)
	await G.wander(30)
	G.sfx("whisper_lr", -2)
	G.breathe(true, -14)
	G.post_fx("blur", 1.0, 20.0)
	G.ring(-26, 10.0)
	_edge_figure(18.0, 1.0)
	await G.wander(30)
	G.sfx("whisper_lr", 0)
	G.post_fx("dark", 0.55, 20.0)
	G.post_fx("aberr", 3.0, 15.0)
	G.ring(-12, 15.0)
	await G.wander(30)
	# the figure in front of you
	G.busy_move = true
	G.post_fx("blur", 1.6, 1.0)
	var y: float = G.player.yaw
	var fwd := Vector3(-sin(y), 0, -cos(y))
	var wp: Vector3 = G.player.global_position + fwd * 5.0
	var w := _woman(Vector3(wp.x, 0, wp.z))
	await G.player.look_toward(w.global_position + Vector3(0, 1.6, 0), 0.5)
	await G.wait(2.5)
	G.stop_all()
	G.black(true)
	G.busy_move = false
	G.breathe(false)
	w.queue_free()
	await G.wait(1.2)

	# ---- SMASH CUT: near the car
	G.reset_post()
	G.ring(-80, 0.1)
	G.play("amb", "rain_light", -10, true, 0.5)
	var cf := car.to_global(Vector3(-2.0, 0, -6.5))
	G.player.spawn(cf, _yaw_to(cf, car.global_position))
	wade.global_position = car.to_global(Vector3(-2.6, 0, -2.2))
	wade.rotation = Vector3.ZERO
	B.unfollow(wade)
	for n in ["LegL", "LegR", "ArmL", "ArmR"]:
		wade.get_node(n).rotation_degrees.x = 0
	_face(wade, cf)
	await G.fade_in(0.2)
	G.task("TASK: Go to Wade")
	await G.reach(wade.global_position, 2.8)
	await G.player.look_toward(wade.global_position + Vector3(0, 1.6, 0), 0.5)
	G.task("")
	await G.say([["WADE", "You're finally here..."], ["WADE", "I found two cans of beans..."],
		["WADE", "I've already eaten mine."], ["WADE", "I have a can opener."], ["WADE", "Here, take this one and open it."]])
	await G.choice("Take the can")
	await G.can_circle()
	await G.say([["", "You eat the beans."]])
	await G.say([["EZRA", "Ben's Beans..."], ["EZRA", "\"Brown Beans, Best Bought, Beautiful.\""]])
	await G.say([["WADE", "Hah, you still remember the tagline?"]])
	await G.say([["EZRA", "They used to play it all the time on TV."]])
	await G.say([["WADE", "Yeah, I remember it too."],
		["WADE", "Listen, Ezra, I probably shouldn't have said all that... in the car, I mean..."]])
	await G.say([["EZRA", "Hmm... It's alright."], ["EZRA", "We just need to focus on..."]])
	await G.say([["WADE", "I don't see the road anywhere..."], ["WADE", "We've been out here a few hours, I think."],
		["WADE", "It should be sunrise by now, but it doesn't feel like it."]])
	await G.say([["WADE", "We need to find somewhere to stay."], ["WADE", "I haven't slept enough, and the rain doesn't look like it's stopping."],
		["WADE", "If anything, it's going to get worse."]])
	await G.say([["EZRA", "How do we find anywhere in the middle of this forest?"]])
	await G.say([["WADE", "I'm not sure..."], ["WADE", "But I've heard of people who had houses out here."],
		["WADE", "My gran had a name for this stretch of woods, you know. The huldra's wood."],
		["WADE", "She said a woman lives in here. She looks like whoever you lost."],
		["WADE", "Beautiful from the front. Hollow from behind, like a dead tree."],
		["WADE", "If she takes you, you live with her. Forever."],
		["EZRA", "Your gran told you that?"],
		["WADE", "She told me a lot of things. She also thought the TV was listening to her."]])
	await G.say([["EZRA", "I doubt that... but we don't have much choice."]])

	# ---- find a place to stay
	G.task("TASK: Find a place to stay")
	B.follow(wade, 2.4)
	await G.wander(60)
	_edge_figure(15.0, -1.0)
	await G.wander(60)
	# the house loads in ahead of you
	var py: float = G.player.yaw
	var ahead := Vector3(-sin(py), 0, -cos(py))
	var hp: Vector3 = G.player.global_position + ahead * HOUSE_DIST
	holder.position = Vector3(hp.x, 0, hp.z)
	holder.rotation.y = py
	f.clear_zones.append([holder.to_global(Vector3(0, 0, 1)), 12.0])
	f.clear_zones.append([holder.to_global(Vector3(2, 0, -11)), 6.0])
	f.clear_zones.append([holder.to_global(Vector3(2, 0, -18)), 4.0])
	f.reseed()   # regenerate so no tree stands inside the house (the forest shifts, which it does anyway)
	h = House.build(holder)
	var porch := OmniLight3D.new()
	porch.position = Vector3(-2, 2.5, 8)
	porch.omni_range = 18.0
	porch.light_energy = 1.6
	porch.light_color = Color(0.7, 0.8, 0.85)
	holder.add_child(porch)
	await G.reach(_house_pos(Vector3(-2, 0, 8.5)), 3.0)
	G.task("")
	await G.player.look_toward(_house_pos(Vector3(-2, 2, 5)), 0.8)
	await G.say([["WADE", "Hey! Looks like we can stay here a while, until the rain stops."]])
	await G.say([["EZRA", "You think anyone's home?"]])
	await G.say([["WADE", "I doubt it."], ["WADE", "It looks worn down."]])

	# ---- the stiff door
	await G.interact(h.front_door, "Open the door", Vector3(1.1, 2.0, 0.8), Vector3(0.55, 1.0, 0))
	await G.green_bar(3, func(_i): G.sfx("knock", -2); G.cam_shake(0.015, 0.2))
	G.sfx("creak")
	B.open_door(h.front_door)
	await G.wait(1.2)
	G.player.step_kind = "step_wood"
	await G.reach(_house_pos(Vector3(-1.5, 0, 2.5)), 1.5)
	B.unfollow(wade)
	wade.global_position = _house_pos(Vector3(-3.2, 0, 3.0))
	_face(wade, G.player.global_position)
	wade_lamp.light_energy = 0.9
	B.set_face(wade, "wade")
	await G.say([["WADE", "This is surprisingly nice, but I can't see a thing."]])
	G.player.set_lighter(true)
	await G.say([["EZRA", "I have my lighter...", ""], ["EZRA", "Does that help?", ""]])
	await G.say([["WADE", "It won't be bright enough."], ["WADE", "See those lamps?"], ["WADE", "Looks like they burn gasoline."]])
	await G.say([["WADE", "Houses like this usually have a shed out back where they keep it."],
		["WADE", "Can you look for the shed behind the house?"]])
	G.player.set_lighter(false)

	# ---- gasoline
	G.task("TASK: Search for gasoline")
	await G.interact(h.back_door, "Open the door", Vector3(1.0, 2.0, 0.8), Vector3(0.5, 1.0, 0))
	B.open_door(h.back_door)
	G.sfx("creak")
	await G.reach(_house_pos(Vector3(2, 0, -13)), 2.0)
	G.player.step_kind = "step"
	await G.interact(h.shed_door, "Open the door", Vector3(1.0, 2.0, 0.8), Vector3(0.5, 1.0, 0))
	B.open_door(h.shed_door)
	G.sfx("creak")
	await G.reach(_house_pos(Vector3(2, 0, -18)), 1.4)
	var can: Node3D = await G.interact_any(h.shed_gas, "Take the gasoline")
	can.visible = false
	G.sfx("scrape", -4, 1.0)
	await G.say([["EZRA", "One can should be enough for now.", ""]])
	_edge_figure_at_shed()
	# rain gets heavier
	for c in G.player.get_children():
		if c is GPUParticles3D:
			c.queue_free()
	B.rain(G.player, true)
	G.play("amb", "rain_heavy", -8, true, 3.0)
	await G.reach(_house_pos(Vector3(2, 0, -3.5)), 2.0)
	G.player.step_kind = "step_wood"
	G.task("")
	_face(wade, G.player.global_position)
	await G.say([["WADE", "Hey! You found the gasoline, right?"], ["WADE", "You can light all the lamps now with your lighter."]])

	# ---- light the ground floor (stairs blocked)
	G.task("TASK: Light the lamps")
	blocker = StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(1.4, 3.4, 0.3)
	cs.shape = bs
	blocker.add_child(cs)
	blocker.position = Vector3(4.4, 1.7, -2.0)
	holder.add_child(blocker)
	bump_area = Area3D.new()
	var ac := CollisionShape3D.new()
	var abs_ := BoxShape3D.new()
	abs_.size = Vector3(1.3, 2.0, 1.0)
	ac.shape = abs_
	bump_area.add_child(ac)
	bump_area.position = Vector3(4.4, 1.0, -2.6)
	holder.add_child(bump_area)
	bump_area.body_entered.connect(_bump)
	G.player.set_lighter(true)
	await _light_lamps(h.lamps_ground, "Light the lamp")
	G.player.set_lighter(false)
	G.flicker(1.4)
	blocker.queue_free()
	bump_area.queue_free()
	await G.wait(1.6)
	await G.say([["WADE", "Now we can see what's up there."]])

	# ---- upstairs
	G.task("TASK: Light the upstairs")
	await G.reach(_house_pos(h.stair_top), 2.5)
	G.player.set_lighter(true)
	await _light_lamps(h.lamps_upper, "Light the lamp")
	G.player.set_lighter(false)
	G.task("")
	# Wade walks to room A and lies down
	B.unfollow(wade)
	var path := [Vector3(4.4, 3, 1.5), Vector3(1.6, 3, 1.5), Vector3(1.6, 3, 3.2)]
	wade.global_position = _house_pos(Vector3(4.4, 3, 1.5)) if G.auto else wade.global_position
	await G.say([["WADE", "I'll take this room, I guess."], ["WADE", "I think I'm done for now."],
		["WADE", "Better to sleep through the rain."]])
	if not G.auto:
		for v in path:
			var tw := create_tween()
			tw.tween_property(wade, "global_position", _house_pos(v), 1.3)
			await tw.finished
	B.open_door(h.room_a_door, 100.0, 0.5)
	var bp: Vector3 = h.bed_a.global_position
	wade.global_transform = Transform3D(holder.global_basis * Basis(Vector3.RIGHT, deg_to_rad(90)), bp + Vector3(0, 0.45, -0.85))
	wade_lamp.light_energy = 0.0
	await G.wait(1.0)
	await G.say([["EZRA", "It's not looking good...", ""], ["EZRA", "The clouds are getting darker.", ""]])

	# ---- sleep
	G.task("TASK: Sleep")
	await G.interact(h.bed_b, "Sleep", Vector3(1.2, 1.0, 2.2), Vector3(0, 0.5, 0))
	G.task("")
	G.busy_move = true
	G.sfx("creak", -6)
	G.vol("amb", -2.0, 2.0)
	await G.player.look_toward(_house_pos(Vector3(-4.3, 6.0, 3.9)), 1.5)
	await G.fade_out(4.0)
	await G.wait(1.5)
	G.goto(3)


func _edge_figure_at_shed() -> void:
	# a pale shape in the trees behind the shed, gone a moment later
	var w := _woman(_house_pos(Vector3(2, 0, -30)))
	await G.wait(3.0)
	w.queue_free()
