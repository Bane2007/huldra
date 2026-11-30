extends Node3D
## Scene 7: the sledgehammer.

var h: Dictionary
var wade: Node3D
var lamp: Node3D
var held: Node3D
var prompt: Label
const WADE_POS := Vector3(2, 0, -27)


func _ready() -> void:
	var f := ForestGen.new()
	f.clear_zones = [[Vector3(0, 0, 0), 10.0], [Vector3(2, 0, -18), 3.5], [Vector3(2, 0, -11), 3.0], [Vector3(2, 0, -26), 5.0]]
	add_child(f)
	h = House.build(self)
	House.light_all(h.lamps_ground, B.LAMP_RED)
	House.light_all(h.lamps_upper, B.LAMP_RED)
	House.light_all(h.lamps_basement, B.LAMP_RED)
	House.open_hatch(h)
	B.open_door(h.back_door, -100, 0.05)
	_bag()
	# Wade, kneeling, back to us
	wade = B.person(self, WADE_POS, {"name": "Wade", "face": "wade_scared", "shirt": Color(0.5, 0.48, 0.42), "jacket": Color(0.24, 0.27, 0.2),
		"pants": Color(0.16, 0.18, 0.24), "hair": Color(0.18, 0.12, 0.08), "bandage": true})
	B.pose_kneel(wade)
	lamp = B.lamp(self, WADE_POS + Vector3(0.9, 0.1, 0.2))
	lamp.rotation_degrees.z = 90
	B.lamp_on(lamp, B.LAMP_WARM, 1.6)
	var rock := wade.create_tween().set_loops()
	rock.tween_property(wade, "rotation_degrees:x", 6.0, 1.1).set_trans(Tween.TRANS_SINE)
	rock.tween_property(wade, "rotation_degrees:x", -2.0, 1.1).set_trans(Tween.TRANS_SINE)
	# a light on his face-side is not possible (back to us); warm lamp pool + cold edge light
	var rim := OmniLight3D.new()
	rim.position = WADE_POS + Vector3(0.3, 1.0, 1.4)
	rim.light_color = Color(0.9, 0.55, 0.4)
	rim.light_energy = 0.8
	rim.omni_range = 4.0
	add_child(rim)

	G.player.spawn(Vector3(-3.5, -2.9, 0), -90)
	G.player.step_kind = "step_wood"
	G.set_env(Color(0.02, 0.01, 0.01), Color(0.1, 0.05, 0.05), 1.0, Color(0.1, 0.03, 0.03), 0.07)
	prompt = Label.new()
	prompt.text = "[ RAISE THE HAMMER ]"
	prompt.add_theme_font_size_override("font_size", 10)
	prompt.add_theme_color_override("font_outline_color", Color.BLACK)
	prompt.add_theme_constant_override("outline_size", 3)
	prompt.position = Vector2(0, 150)
	prompt.size = Vector2(426, 14)
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.modulate.a = 0
	G.ui.add_child(prompt)


func _bag() -> void:
	var c := Vector3(-2.3, 0, 2.9)
	B.box(self, Vector3(0.8, 0.25, 0.45), c + Vector3(0, 0.12, 0), Color(0.12, 0.2, 0.14), false)
	B.box(self, Vector3(0.8, 0.04, 0.4), c + Vector3(-0.1, 0.35, -0.3), Color(0.1, 0.17, 0.12), false, Vector3(-60, 0, 0))
	var cols := [Color(0.35, 0.35, 0.38), Color(0.4, 0.15, 0.12), Color(0.2, 0.25, 0.3), Color(0.5, 0.48, 0.42)]
	for i in 16:
		var p := c + Vector3(randf_range(-1.3, 1.3), 0.02, randf_range(-1.0, 1.2))
		B.box(self, Vector3(randf_range(0.5, 0.9), 0.015, 0.08), p, cols[i % 4], false, Vector3(0, randf_range(0, 180), 0))
	for i in 3:
		B.box(self, Vector3(0.3, 0.25, 0.25), c + Vector3(randf_range(1.0, 1.8), 0.12, randf_range(-0.6, 0.6)), B.WOOD, false, Vector3(0, randf_range(0, 90), 0))


func _w(t: float) -> void:
	await G.wait(0.05 if G.auto else t)


func _bang() -> void:
	var d: Node3D = h.back_door
	var base := d.rotation_degrees.y
	while is_inside_tree():
		await get_tree().create_timer(4.0).timeout
		if not is_inside_tree():
			return
		G.sfx("slam", -20)
		var tw := d.create_tween()
		tw.tween_property(d, "rotation_degrees:y", base + 12.0, 0.15)
		tw.tween_property(d, "rotation_degrees:y", base, 0.4)


func story() -> void:
	if "--dbg" in OS.get_cmdline_user_args():
		G.player.spawn(WADE_POS + Vector3(0.3, 0, 3.0), 0)
		B.rain(G.player, true)
		G.env.fog_light_color = Color(0.42, 0.44, 0.47)
		G.env.background_color = Color(0.38, 0.4, 0.43)
		G.env.ambient_light_color = Color(0.3, 0.31, 0.34)
		_hold_hammer()
		return
	G.play("amb", "rain_heavy", -16)
	_bang()
	await _w(2.0)
	G.task("TASK: Get the sledgehammer")
	# climb out
	await G.reach(Vector3(4.4, 0, 0.4), 1.2)
	if G.auto or G.player.global_position.y < -1.0:
		G.player.global_position = Vector3(3.0, 0.1, 2.5)
	G.flicker(1.5)
	await G.reach(Vector3(2, 0, -4.2), 1.5)
	# outside: heaviest rain, grey-white fog
	B.rain(G.player, true)
	G.vol("amb", -2, 3.0)
	var tw := create_tween().set_parallel()
	tw.tween_property(G.env, "fog_light_color", Color(0.42, 0.44, 0.47), 3.0)
	tw.tween_property(G.env, "background_color", Color(0.38, 0.4, 0.43), 3.0)
	tw.tween_property(G.env, "ambient_light_color", Color(0.3, 0.31, 0.34), 3.0)
	tw.tween_property(G.env, "fog_density", 0.07, 3.0)
	await G.reach(Vector3(2, 0, -14.0), 2.0)
	B.open_door(h.shed_door)
	await G.reach(Vector3(2, 0, -17.0), 1.5)
	await G.interact(h.shed_hammer, "Take the sledgehammer", Vector3(1.0, 1.4, 0.6), Vector3(0, 0.45, 0))
	h.shed_hammer.visible = false
	G.sfx("click", -4)
	_hold_hammer()
	G.task("TASK: Find Wade")
	# treeline
	await G.reach(WADE_POS + Vector3(0, 0, 10.5), 2.0)
	await G.say([["WADE", "...the road was right there. It was right there, it was RIGHT there...", "shake whisper"],
		["WADE", "Our Father, who art... who art...", "whisper"],
		["WADE", "Maisie, baby, Daddy's coming home, Daddy's just a little late...", "whisper"]])
	await G.reach(WADE_POS + Vector3(0, 0, 6.5), 2.0)
	G.breathe(true, -22)
	await G.say([["WADE", "Ezra? Is that you?"], ["WADE", "Don't come any closer, ok? Just stay there. Just listen."],
		["WADE", "I went upstairs and the stairs kept going. They just kept going, Ezra. I climbed for an hour and came out at the back door."],
		["WADE", "The trees moved. I watched them. They move when you're not looking."]])
	await G.reach(WADE_POS + Vector3(0, 0, 4.5), 1.5)
	await G.say([["WADE", "This place is a curse. It's punishing us. It's punishing ME.", "shake"],
		["WADE", "For what I said in the car. For what I said in the house."],
		["WADE", "I'm sorry. I'm so sorry, Ezra. I'm sorry I said it should've been you."]])
	await G.reach(WADE_POS + Vector3(0, 0, 3.0), 1.2)
	_prompt_flash()
	G.sfx("heartbeat", -8)
	await G.say([["WADE", "June did call me. I lied."],
		["WADE", "She said she was scared. Not of the road.\nShe was scared when you drank and drove. She was scared of what you did with your hands on the wheel when you got angry."],
		["WADE", "I never told anyone. Not the police. Not your mother. Nobody."],
		["WADE", "I'm not going to tell anyone. I swear to god, I'll take it with me."]])
	_tree_eyes()
	await _w(0.3)
	await G.say([["WADE", "Please. Please forgive me. Forgive me for all of it.", "shake"],
		["WADE", "I just want to go home. I want to see Maisie. She's eight. She's eight, Ezra."],
		["WADE", "I came because I love you, man. I came because you're my friend."],
		["WADE", "Please."]])
	# peak: everything fades, movement locked
	G.busy_move = true
	G.stop("extra", 0.5)
	G.breathe(true, -10)
	G.play("amb", "rain_heavy", -12)
	await _w(1.5)
	await G.choice("Kill Wade")
	G.breathe(false)
	# three swings
	var screams := ["scream1", "scream2", "scream3"]
	for i in 3:
		G.black(true)
		G.sfx("hammer")
		await _w(0.25)
		G.sfx(screams[i])
		if i == 0:
			G.subliminal("wade_scared", 0.08, true)
		await _w(2.6 if i < 2 else 3.0)
	G.stop("extra")
	_aftermath()
	await _w(3.0)
	G.black(false)
	await _w(2.5)
	G.player.look_toward(WADE_POS + Vector3(0, 0.1, 0), 3.5)
	await _w(6.0)
	G.goto(8)


func _hold_hammer() -> void:
	held = B.sledgehammer(G.player.cam, Vector3(0.38, -0.5, -0.65), Vector3(-80, 15, 15))
	G.player.speed = 1.6
	G.play("extra", "scrape", -8)


func _prompt_flash() -> void:
	prompt.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(prompt, "modulate:a", 1.0, 0.5)
	tw.tween_interval(0.8)
	tw.tween_property(prompt, "modulate:a", 0.0, 1.2)


func _tree_eyes() -> void:
	var es: Array = []
	for i in 14:
		var a := randf_range(-1.0, 1.0)
		var p := WADE_POS + Vector3(randf_range(-6, 6), randf_range(1.0, 3.2), randf_range(-5, 2))
		es.append(B.eye(self, p, 0.16))
		es[-1].look_at(G.player.cam.global_position)
	G.glitch(0.2, 1.0)
	await get_tree().process_frame
	for e in es:
		e.queue_free()


func _aftermath() -> void:
	# Wade falls, red spreads. Detail hidden by fog.
	wade.get_node("LegL").rotation_degrees.x = 0
	wade.get_node("LegR").rotation_degrees.x = 0
	for n in ["LegL", "LegR"]:
		wade.get_node(n).position.y = 0.82
	wade.get_node("Torso").position.y = 1.15
	wade.get_node("ArmL").position.y = 1.44
	wade.get_node("ArmR").position.y = 1.44
	wade.get_node("ArmL").rotation_degrees = Vector3(0, 0, -25)
	wade.get_node("ArmR").rotation_degrees = Vector3(0, 0, 25)
	wade.get_node("Head").position.y = 1.5
	wade.get_node("Head").rotation_degrees = Vector3(0, 0, 0)
	wade.position.y = 0.16
	wade.position.z -= 0.1
	wade.rotation_degrees = Vector3(-90, 0, 0)
	lamp.position.y = 0.14
	var pool := B.blood(self, WADE_POS + Vector3(0, 0, -0.5), 0.5)
	var pool2 := B.blood(self, WADE_POS + Vector3(0.25, 0.004, -0.2), 0.35)
	pool.scale = Vector3(0.3, 1, 0.3)
	pool2.scale = Vector3(0.3, 1, 0.3)
	var tw := create_tween().set_parallel()
	tw.tween_property(pool, "scale", Vector3(3.5, 1, 3.0), 14.0)
	tw.tween_property(pool2, "scale", Vector3(2.5, 1, 2.8), 12.0)
	G.play("amb", "rain_heavy", -6)
