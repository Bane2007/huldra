extends Node3D
## Scene 4: THE HOUSE. Grey not-day light, heavy rain, Wade, three arguments, the handle under the stairs.

var h: Dictionary
var wade: Node3D
var slamming := false
const WARM := Color(1.0, 0.72, 0.4)


func _ready() -> void:
	var f := ForestGen.new()
	f.clear_zones = [[Vector3(0, 0, 0), 10.0], [Vector3(2, 0, -18), 3.5]]
	add_child(f)
	h = House.build(self)
	House.light_all(h.lamps_ground, WARM, 0.45)
	# grey, not-quite-daylight
	G.set_env(Color(0.28, 0.3, 0.33), Color(0.42, 0.45, 0.5), 1.0, Color(0.32, 0.34, 0.37), 0.05)
	G.player.spawn(Vector3(-3.2, 3.0, 3.6), 0)
	G.player.step_kind = "step_wood"
	B.rain(G.player, true)
	# window in the upstairs corridor (west end)
	B.box(self, Vector3(0.1, 1.0, 1.0), Vector3(-4.93, 4.5, 1.5), Color(0.3, 0.33, 0.36), false)
	# the clock with no hands (room B, west wall)
	B.box(self, Vector3(0.04, 0.55, 0.55), Vector3(-4.9, 4.7, 3.4), Color(0.8, 0.78, 0.72), false)
	B.box(self, Vector3(0.05, 0.4, 0.4), Vector3(-4.88, 4.7, 3.4), Color(0.12, 0.1, 0.1), false)
	B.open_door(h.room_a_door, -100, 0.01)
	B.open_door(h.room_b_door, -100, 0.01)
	wade = B.person(self, Vector3(2.2, 0, -3.8), {"face": "wade", "bandage": true, "name": "Wade",
		"jacket": Color(0.24, 0.27, 0.2), "shirt": Color(0.5, 0.48, 0.42), "pants": Color(0.16, 0.18, 0.24), "hair": Color(0.18, 0.12, 0.08)})
	# darker, wetter bandage
	var arm: Node3D = wade.get_node("ArmL")
	B.box(arm, Vector3(0.17, 0.2, 0.19), Vector3(0, -0.62, 0), Color(0.42, 0.1, 0.08), false)
	# small cold light so his face reads
	var fl := OmniLight3D.new()
	fl.position = Vector3(0, 1.9, -0.8)
	fl.light_color = Color(0.8, 0.85, 1.0)
	fl.light_energy = 0.45
	fl.omni_range = 3.0
	wade.add_child(fl)


func _to(pos: Vector3, r := 1.5) -> void:
	if G.auto:
		G.player.global_position = pos + Vector3(0, 0.1, 0)
		await G.wait(0.05)
	else:
		await G.reach(pos, r)


func _face_player() -> void:
	var p: Vector3 = G.player.global_position
	wade.look_at(Vector3(p.x, wade.global_position.y, p.z), Vector3.UP)


func _slam_loop() -> void:
	while slamming:
		G.sfx("slam", -20, randf_range(0.9, 1.2))
		var arm: Node3D = wade.get_node("ArmR")
		arm.rotation_degrees.x = -70
		await G.wait(0.25)
		arm.rotation_degrees.x = 0
		await G.wait(randf_range(1.0, 1.8))


## Search a set of nodes {node: [line...]}; returns when all are done.
func _search(items: Dictionary, label := "Search") -> void:
	var left: Array = items.keys()
	while not left.is_empty():
		var hit: Node3D = await G.interact_any(left, label, Vector3(1.4, 1.4, 1.4))
		left.erase(hit)
		B.not_interactable(hit)
		await G.say(items[hit])


func story() -> void:
	G.black(true)
	G.play("amb", "rain_heavy", -8)
	await G.wait(0.8)
	G.sfx("hit", -6)
	G.cam_shake(0.05, 0.5)
	await G.fade_in(0.5)
	await G.wait(1.0)
	await G.say([["EZRA", "Just a dream..."]])
	G.task("TASK: Find Wade")
	slamming = true
	_slam_loop()
	await _to(Vector3(2.4, 0, -1.8), 2.2)
	slamming = false
	_face_player()
	await G.say([["WADE", "Oh. You're up."],
		["WADE", "There's nothing here. Nothing.\nEvery cupboard. Dust and mouse shit."],
		["EZRA", "Did you sleep?"],
		["WADE", "A bit. The rain kept waking me.\nAnd somebody was walking around downstairs all night."],
		["EZRA", "That wasn't me."],
		["WADE", "Then who was it, Ezra?"]])
	await G.wait(2.0)
	await G.say([["WADE", "I'm starving. And I'm tired. I'm so tired my teeth hurt."],
		["WADE", "We need to search this place properly. Every room, every drawer.\nIf people lived here, they kept food somewhere."]])
	G.task("TASK: Search the house")
	B.follow(wade, 1.7)
	# kitchen
	var cb: Array = h.kitchen_cupboards
	await _search({
		cb[0]: [["", "Empty. A ring of dust where a jar stood."]],
		cb[2]: [["", "A child's drawing. A house with too many windows."]],
	}, "Search")
	await G.say([["WADE", "Nothing. Nothing in this one either."]])
	# ARGUMENT 1: THE BEANS
	B.unfollow(wade)
	_face_player()
	await G.say([["WADE", "You know you were gone an hour yesterday?"], ["EZRA", "What?"],
		["WADE", "When you went back to the car. You were right behind me, then you weren't.\nAn hour, Ezra. I sat by that car in the rain for an hour."],
		["EZRA", "And you ate your can before I got there."],
		["WADE", "I didn't know if you were coming back!"],
		["WADE", "I thought you'd wandered off into the trees drunk and that was it."],
		["EZRA", "So you ate."]])
	await G.say([["WADE", "I SAVED YOU ONE, DIDN'T I?", "shake"]])
	G.ring(-28, 1.5)
	await G.wait(1.2)
	await G.smash("HE DIDN'T COME LOOKING.")
	await G.subliminal("hollow")
	await G.say([["EZRA", "You didn't come looking for me."], ["WADE", "..."],
		["WADE", "I have one working hand, Ezra."]])
	G.ring(-80, 1.5)
	wade.rotation_degrees.y = 0
	wade.position = Vector3(2.2, 0, -3.8)
	slamming = true
	_slam_loop()
	await G.wait(1.5)
	# ARGUMENT 2: JUNE (upstairs corridor)
	await _to(Vector3(-2.6, 3.0, 1.5), 1.3)
	slamming = false
	wade.position = Vector3(-4.1, 3.0, 1.5)
	wade.rotation_degrees.y = 90
	await G.wait(0.8)
	await G.say([["WADE", "Maisie draws houses like that. The one in the drawer.\nToo many windows. I always ask her why, and she says so nobody's alone in the dark."],
		["EZRA", "That's nice."], ["WADE", "Yeah."],
		["WADE", "She asked about June, you know. After the funeral.\nShe asked why you didn't cry."],
		["EZRA", "Don't."],
		["WADE", "Everybody noticed, Ezra. Everybody's been tiptoeing around you for six months."]])
	await G.say([["WADE", "I'm tired of tiptoeing.", "shake"]])
	await G.say([["EZRA", "Say her name one more time."], ["WADE", "June called me, you know."]])
	G.ring(-22, 1.0)
	G.post_fx("aberr", 2.0, 1.5)
	await G.say([["WADE", "About a week before. Out of nowhere.\nShe said she was scared of..."]])
	await G.wait(1.5)
	await G.say([["WADE", "Forget it."], ["EZRA", "Scared of what?"],
		["WADE", "...Of the road. She hated driving at night. That's all."]])
	await G.smash("HE'S LYING.")
	await G.subliminal("hollow")
	await G.smash("HE NEVER LIKED HER.")
	G.ring(-80, 1.5)
	G.post_fx("aberr", 0.7, 1.5)
	# Wade walks off to the other bedroom
	var tw := create_tween()
	tw.tween_property(wade, "position", Vector3(1.0, 3.0, 1.5), 2.0)
	tw.tween_property(wade, "position", Vector3(1.6, 3.0, 3.2), 1.0)
	await tw.finished
	wade.position = Vector3(-1.0, 0, -3.9)   # downstairs again, out of sight
	wade.rotation_degrees.y = 0
	await G.player.look_toward(Vector3(-9, 4.2, 1.5), 1.0)
	await G.wait(2.5)
	# one frame: a pale figure in the treeline
	var fig := B.person(self, Vector3(-13, 0, 1.5), {"face": "hollow", "skin": Color(0.96, 0.93, 0.9), "shirt": Color(0.85, 0.82, 0.78), "pants": Color(0.85, 0.82, 0.78), "hair": Color(0.1, 0.07, 0.05), "long_hair": true})
	fig.rotation_degrees.y = -90
	await get_tree().process_frame
	await get_tree().process_frame
	fig.queue_free()
	await G.wait(1.5)
	# ARGUMENT 3: THE WHEEL (living room)
	await _to(Vector3(-1.0, 0, -2.0), 1.5)
	B.follow(wade, 1.8)
	await _search({
		h.drawers[0]: [["", "Empty. Mouse droppings."]],
		h.drawers[1]: [["", "A stack of old letters. The ink has washed out."], ["WADE", "Can't read a word of it."]],
		h.living_shelf: [["", "Books. Swollen with damp."]],
	}, "Search")
	B.unfollow(wade)
	_face_player()
	await G.say([["WADE", "We'd be home right now."], ["EZRA", "Wade."]])
	await G.say([["WADE", "We'd be HOME. Maisie wakes up today and I'm not there. Because you grabbed the wheel."],
		["WADE", "I've been your friend for fifteen years and you tried to kill me."]])
	await G.say([["EZRA", "I didn't try to kill you.", "shake"], ["WADE", "THEN WHAT WAS THAT?"],
		["WADE", "It's always been like this. Everything's about you.\nYour grief. Your drinking. Your mother calling me at three in the morning because you won't pick up the phone."],
		["WADE", "I have a family, Ezra."]])
	G.ring(-24, 1.0)
	await G.smash("HE HAS A HOME.")
	await G.subliminal("hollow")
	await G.smash("YOU DON'T.")
	G.ring(-80, 1.0)
	await G.say([["WADE", "Maybe..."], ["WADE", "Maybe it should've been you in that car instead of her.", "shake"]])
	# silence, only rain; ringing cut out completely
	G.stop("ring", 0.0)
	G.flicker(1.5)
	await G.wait(3.0)
	await G.say([["WADE", "...I didn't mean that."], ["WADE", "I'm hungry and I can't think, I didn't mean that."]])
	await G.smash("HE DID.")
	await G.subliminal("wade_scared")
	await G.wait(2.5)
	await G.say([["EZRA", "There's a basement."], ["WADE", "What?"], ["EZRA", "Under the stairs. There's a handle."],
		["WADE", "How would you know that?"], ["EZRA", "I dreamt it."], ["WADE", "You dreamt it.", "whisper"]])
	G.task("TASK: Check under the stairs")
	B.follow(wade, 1.7)
	await _to(Vector3(4.4, 0, 1.6), 1.5)
	_face_player()
	await G.interact(h.hatch_handle, "Pull the handle", Vector3(1.0, 0.6, 1.0))
	await G.say([["WADE", "...Ezra. How did you know that."], ["EZRA", "I don't know."]])
	await G.green_bar(3)
	House.open_hatch(h)
	G.sfx("creak", -2, 0.6)
	await G.wait(1.2)
	await G.say([["WADE", "Ok. Ok. If there's food, it's down there.\nI'll take the lamp. You stay close."]])
	G.goto(5)
