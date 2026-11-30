extends Node3D
## Scene 1: THE ROAD. Player sits in the passenger seat of Wade's old car. The car is still,
## trees and road dashes scroll past to fake motion.

const SPEED := 11.0
const FAR := -90.0
const NEAR := 12.0

var car: Node3D
var world: Node3D
var movers: Array = []     # nodes scrolled toward +Z and recycled
var wade: Node3D
var bag: Node3D
var cig_box: Node3D
var lighter_box: Node3D
var moving := true
var steer_wheel: Node3D


func _ready() -> void:
	G.black(true)
	G.set_env(Color(0.02, 0.025, 0.03), Color(0.16, 0.17, 0.2), 1.0, Color(0.07, 0.08, 0.09), 0.035)
	_build_world()
	_build_car()
	wade = B.person(car, Vector3(-0.45, -0.33, 0.3), {"face": "wade", "name": "Wade", "jacket": Color(0.24, 0.27, 0.2), "shirt": Color(0.5, 0.48, 0.42)})
	B.pose_sit(wade)
	# both hands on the wheel
	wade.get_node("ArmL").rotation_degrees = Vector3(62, 0, 8)
	wade.get_node("ArmR").rotation_degrees = Vector3(62, 0, -8)
	wade.get_node("ArmL/Elbow").rotation_degrees.x = 22
	wade.get_node("ArmR/Elbow").rotation_degrees.x = 22
	G.player.spawn(Vector3(0.45, 0, 0.3), 0)
	G.player.seat(Vector3(0.45, -0.38, 0.3), 45, 150)
	G.player.pitch = -0.1
	var rain_at := Node3D.new()      # rain outside, ahead of the windscreen (not inside the car)
	rain_at.position = Vector3(0, 0, -15)
	add_child(rain_at)
	B.rain(rain_at, false)


func _process(d: float) -> void:
	if not moving:
		return
	for m in movers:
		m.position.z += SPEED * d
		if m.position.z > NEAR:
			m.position.z += FAR - NEAR


# ---------------------------------------------------------------- build
func _build_world() -> void:
	world = Node3D.new()
	add_child(world)
	# static road + verge
	B.box(world, Vector3(7, 0.2, 260), Vector3(0, -0.1, -90), Color(0.16, 0.16, 0.17), false)
	B.box(world, Vector3(60, 0.2, 260), Vector3(0, -0.2, -90), Color(0.04, 0.06, 0.04), false)
	# scrolling dashes
	for i in 14:
		var dash := Node3D.new()
		dash.position = Vector3(0, 0.02, NEAR + FAR * i / 13.0 * 1.0)
		dash.position.z = NEAR - (NEAR - FAR) * i / 14.0
		world.add_child(dash)
		B.box(dash, Vector3(0.18, 0.02, 2.0), Vector3.ZERO, Color(0.55, 0.52, 0.4), false)
		movers.append(dash)
	# scrolling trees both sides
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 26:
		for side in [-1, 1]:
			if rng.randf() < 0.25:
				continue
			var z := NEAR - (NEAR - FAR) * i / 26.0 + rng.randf_range(-1.5, 1.5)
			var t := B.tree(world, Vector3(side * rng.randf_range(5.0, 11.0), 0, z), rng.randf_range(6, 10))
			movers.append(t)
	# distant fixed trees so the sides are never empty
	for i in 10:
		var tz := -20.0 - i * 8.0
		B.tree(world, Vector3(rng.randf_range(-16, 16) + 18.0 * (1 if i % 2 == 0 else -1), 0, tz), 9)


func _beam(a: Vector3, b: Vector3, w: float, c: Color) -> void:
	var m := B.box(car, Vector3(w, w, a.distance_to(b)), (a + b) / 2.0, c, false)
	m.look_at(car.to_global(b), Vector3.UP if absf((b - a).normalized().y) < 0.95 else Vector3.FORWARD)


## An old saloon interior, seen from the passenger seat. Driver (Wade) on the left at x=-0.45.
func _build_car() -> void:
	car = Node3D.new()
	car.name = "Car"
	add_child(car)
	var paint := Color(0.3, 0.34, 0.32)
	var plastic := Color(0.15, 0.14, 0.14)
	var fabric := Color(0.36, 0.3, 0.24)
	var trim := Color(0.24, 0.22, 0.2)
	# floor + footwells
	B.box(car, Vector3(1.9, 0.08, 3.4), Vector3(0, 0.04, 0.45), Color(0.1, 0.1, 0.1), false)
	B.box(car, Vector3(1.9, 0.3, 0.3), Vector3(0, 0.2, -0.95), Color(0.12, 0.11, 0.11), false, Vector3(-35, 0, 0))
	# dashboard: lower block, top slab sloping to the glass, padded lip
	B.box(car, Vector3(1.9, 0.42, 0.45), Vector3(0, 0.62, -0.78), plastic, false)
	B.box(car, Vector3(1.9, 0.05, 0.5), Vector3(0, 0.9, -0.92), plastic.lightened(0.05), false, Vector3(12, 0, 0))
	B.box(car, Vector3(1.9, 0.1, 0.1), Vector3(0, 0.86, -0.55), plastic.lightened(0.08), false)
	# instrument hood + two gauges glowing faint green in front of Wade
	B.box(car, Vector3(0.46, 0.12, 0.2), Vector3(-0.45, 0.95, -0.62), plastic.darkened(0.3), false)
	for gx in [-0.55, -0.35]:
		var gauge := B.cyl(car, 0.055, 0.01, Vector3(gx, 0.9, -0.53), Color(0.3, 0.55, 0.35), false, 10)
		gauge.rotation_degrees.x = 80
		gauge.material_override = B.mat(Color(0.3, 0.55, 0.35), null, Color(0.15, 0.35, 0.18), 0.0)
	# glovebox, vents, radio
	B.box(car, Vector3(0.5, 0.18, 0.02), Vector3(0.45, 0.65, -0.55), trim, false)
	B.box(car, Vector3(0.22, 0.1, 0.02), Vector3(0, 0.78, -0.55), Color(0.05, 0.05, 0.05), false)
	var radio := B.box(car, Vector3(0.2, 0.05, 0.02), Vector3(0, 0.66, -0.55), Color(0.4, 0.3, 0.12), false)
	radio.material_override = B.mat(Color(0.4, 0.3, 0.12), null, Color(0.3, 0.18, 0.04), 0.0)
	# centre console + gear stick + handbrake
	B.box(car, Vector3(0.24, 0.3, 0.9), Vector3(0, 0.25, -0.1), plastic, false)
	B.cyl(car, 0.012, 0.22, Vector3(0, 0.5, -0.2), Color(0.2, 0.2, 0.2), false, 6)
	B.sphere(car, 0.035, Vector3(0, 0.62, -0.2), Color(0.08, 0.08, 0.08), 6)
	B.box(car, Vector3(0.04, 0.04, 0.22), Vector3(0, 0.42, 0.2), Color(0.1, 0.1, 0.1), false, Vector3(-20, 0, 0))
	# steering column + wheel (torus) facing the driver
	_beam(Vector3(-0.45, 0.82, -0.62), Vector3(-0.45, 0.95, -0.36), 0.05, plastic.darkened(0.4))
	var wheel := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.15
	tm.outer_radius = 0.18
	tm.rings = 14
	tm.ring_segments = 6
	wheel.mesh = tm
	wheel.material_override = B.mat(Color(0.07, 0.07, 0.07))
	wheel.position = Vector3(-0.45, 0.97, -0.33)
	wheel.rotation_degrees.x = 68
	car.add_child(wheel)
	B.box(wheel, Vector3(0.3, 0.02, 0.03), Vector3.ZERO, Color(0.07, 0.07, 0.07), false)
	steer_wheel = wheel
	# windscreen frame: A-pillars, header, scuttle
	for sx in [-1.0, 1.0]:
		_beam(Vector3(0.9 * sx, 0.9, -1.05), Vector3(0.84 * sx, 1.58, -0.45), 0.08, paint.darkened(0.35))
	B.box(car, Vector3(1.8, 0.1, 0.12), Vector3(0, 1.58, -0.45), fabric.lightened(0.1), false)
	# roof lining, dome light housing, rear-view mirror
	B.box(car, Vector3(1.9, 0.05, 2.5), Vector3(0, 1.64, 0.8), fabric.lightened(0.15), false)
	B.box(car, Vector3(0.2, 0.03, 0.12), Vector3(0, 1.61, 0.3), Color(0.6, 0.6, 0.55), false)
	B.box(car, Vector3(0.03, 0.08, 0.03), Vector3(0, 1.55, -0.4), plastic, false)
	B.box(car, Vector3(0.26, 0.08, 0.03), Vector3(0, 1.48, -0.4), plastic, false)
	# doors: lower panel, armrest, window sill, B and C pillars
	for sx in [-1.0, 1.0]:
		B.box(car, Vector3(0.08, 0.6, 2.6), Vector3(0.95 * sx, 0.6, 0.55), trim, false)
		B.box(car, Vector3(0.1, 0.06, 0.5), Vector3(0.9 * sx, 0.78, 0.15), fabric, false)
		B.box(car, Vector3(0.12, 0.05, 2.6), Vector3(0.95 * sx, 0.92, 0.55), paint.darkened(0.3), false)
		B.box(car, Vector3(0.1, 0.72, 0.14), Vector3(0.93 * sx, 1.28, 0.85), paint.darkened(0.35), false)
		_beam(Vector3(0.92 * sx, 0.92, 2.0), Vector3(0.84 * sx, 1.6, 1.7), 0.14, paint.darkened(0.35))
		B.box(car, Vector3(0.08, 0.06, 2.4), Vector3(0.88 * sx, 1.6, 0.75), paint.darkened(0.35), false)
	# front seats: low backs so you can see between and over them
	for sx in [-0.45, 0.45]:
		B.box(car, Vector3(0.52, 0.14, 0.55), Vector3(sx, 0.42, 0.2), fabric, false)
		B.box(car, Vector3(0.52, 0.62, 0.12), Vector3(sx, 0.8, 0.55), fabric, false, Vector3(-12, 0, 0))
		B.box(car, Vector3(0.26, 0.15, 0.09), Vector3(sx, 1.22, 0.64), fabric.darkened(0.1), false, Vector3(-12, 0, 0))
		B.box(car, Vector3(0.04, 0.12, 0.04), Vector3(sx, 1.12, 0.62), Color(0.3, 0.3, 0.3), false)
	# rear bench
	B.box(car, Vector3(1.8, 0.16, 0.55), Vector3(0, 0.42, 1.45), fabric.darkened(0.08), false)
	B.box(car, Vector3(1.8, 0.62, 0.14), Vector3(0, 0.8, 1.78), fabric.darkened(0.08), false, Vector3(-10, 0, 0))
	B.box(car, Vector3(1.8, 0.05, 0.4), Vector3(0, 1.1, 2.0), Color(0.12, 0.11, 0.1), false)   # parcel shelf
	# hood seen through the glass
	B.box(car, Vector3(1.75, 0.08, 1.6), Vector3(0, 0.86, -1.9), paint, false, Vector3(4, 0, 0))
	# food on the back seat (left): paper bag
	B.box(car, Vector3(0.24, 0.3, 0.16), Vector3(-0.55, 0.65, 1.42), Color(0.62, 0.5, 0.32), false, Vector3(0, 20, 0))
	# duffel bag (right) with cigarettes and lighter on top
	bag = Node3D.new()
	bag.position = Vector3(0.3, 0.66, 1.4)
	car.add_child(bag)
	var duffel := B.cyl(bag, 0.15, 0.6, Vector3.ZERO, Color(0.2, 0.26, 0.17), false, 8)
	duffel.rotation_degrees.z = 90
	B.box(bag, Vector3(0.5, 0.02, 0.04), Vector3(0, 0.15, 0), Color(0.12, 0.12, 0.1), false)
	B.box(bag, Vector3(0.12, 0.04, 0.2), Vector3(-0.12, 0.13, 0.05), Color(0.45, 0.42, 0.38), false, Vector3(0, 30, 0))
	cig_box = Node3D.new()
	cig_box.position = Vector3(0.18, 0.83, 1.36)
	car.add_child(cig_box)
	B.box(cig_box, Vector3(0.06, 0.09, 0.025), Vector3.ZERO, Color(0.85, 0.82, 0.75), false, Vector3(-70, 15, 0))
	B.box(cig_box, Vector3(0.062, 0.03, 0.027), Vector3(0, 0.025, 0.006), Color(0.6, 0.1, 0.08), false, Vector3(-70, 15, 0))
	lighter_box = Node3D.new()
	lighter_box.position = Vector3(0.42, 0.83, 1.38)
	car.add_child(lighter_box)
	B.box(lighter_box, Vector3(0.03, 0.065, 0.015), Vector3.ZERO, Color(0.25, 0.35, 0.6), false, Vector3(-70, -20, 0))
	cig_box.visible = false
	lighter_box.visible = false
	# lights: dim dome, dashboard green, Wade's face light, headlights
	var dome := OmniLight3D.new()
	dome.position = Vector3(0, 1.5, 0.6)
	dome.omni_range = 3.5
	dome.light_energy = 0.6
	dome.light_color = Color(0.75, 0.78, 0.82)
	car.add_child(dome)
	var dash := OmniLight3D.new()
	dash.position = Vector3(-0.2, 0.95, -0.45)
	dash.omni_range = 1.8
	dash.light_energy = 0.9
	dash.light_color = Color(0.45, 0.85, 0.5)
	car.add_child(dash)
	var fl := OmniLight3D.new()
	fl.position = Vector3(-0.3, 1.0, -0.15)
	fl.omni_range = 1.4
	fl.light_energy = 1.2
	fl.light_color = Color(0.6, 0.85, 0.6)
	car.add_child(fl)
	for x in [-0.65, 0.65]:
		var sp := SpotLight3D.new()
		sp.position = Vector3(x, 0.8, -2.7)
		sp.rotation_degrees.x = -9
		sp.spot_range = 45.0
		sp.spot_angle = 30.0
		sp.light_energy = 7.0
		sp.light_color = Color(1.0, 0.95, 0.75)
		car.add_child(sp)


## Ezra twists round between the seats to look into the back (so the seat doesn't block the view).
func _lean_back(on: bool) -> void:
	var base := Vector3(0.45, -0.32, 0.3)
	var tw := create_tween().set_trans(Tween.TRANS_SINE)
	tw.tween_property(G.player, "global_position", base + (Vector3(-0.45, 0.2, 0.42) if on else Vector3.ZERO), 0.05 if G.auto else 0.6)
	await tw.finished


## Cigarette held low-right in Ezra's hand: filter, paper, glowing ember, smoke.
var cig: Node3D

func _hold_cig() -> void:
	cig = Node3D.new()
	cig.position = Vector3(0.15, -0.16, -0.3)
	cig.rotation_degrees = Vector3(0, 25, -10)
	G.player.cam.add_child(cig)
	var hand := B.sphere(cig, 0.035, Vector3(0.02, -0.02, 0.02), B.SKIN, 6)
	hand.scale = Vector3(0.8, 0.55, 1.3)
	var paper := B.cyl(cig, 0.0055, 0.07, Vector3(0, 0, -0.035), Color(0.92, 0.9, 0.86), false, 6)
	paper.rotation_degrees.x = 90
	var filt := B.cyl(cig, 0.0058, 0.022, Vector3(0, 0, 0.007), Color(0.75, 0.48, 0.22), false, 6)
	filt.rotation_degrees.x = 90
	var tip := B.cyl(cig, 0.0058, 0.008, Vector3(0, 0, -0.072), Color(1, 0.4, 0.1), false, 6)
	tip.rotation_degrees.x = 90
	tip.material_override = B.mat(Color(1, 0.4, 0.1), null, Color(1.0, 0.35, 0.05), 0.0)
	var glow := OmniLight3D.new()
	glow.position = Vector3(0, 0, -0.08)
	glow.light_color = Color(1, 0.45, 0.15)
	glow.omni_range = 0.7
	glow.light_energy = 0.5
	cig.add_child(glow)
	var pulse := glow.create_tween().set_loops()
	pulse.tween_property(glow, "light_energy", 0.9, 1.4).set_trans(Tween.TRANS_SINE)
	pulse.tween_property(glow, "light_energy", 0.35, 1.8).set_trans(Tween.TRANS_SINE)
	var smoke := GPUParticles3D.new()
	smoke.amount = 12
	smoke.lifetime = 2.6
	smoke.position = Vector3(0, 0.005, -0.075)
	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3(0, 1, 0)
	pm.spread = 12
	pm.initial_velocity_min = 0.03
	pm.initial_velocity_max = 0.06
	pm.gravity = Vector3(0.02, 0.06, 0)
	pm.scale_min = 0.6
	pm.scale_max = 1.6
	smoke.process_material = pm
	var qm := QuadMesh.new()
	qm.size = Vector2(0.012, 0.012)
	var sm := StandardMaterial3D.new()
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sm.albedo_color = Color(0.7, 0.7, 0.72, 0.08)
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	qm.material = sm
	smoke.draw_pass_1 = qm
	cig.add_child(smoke)


func _drop_cig() -> void:
	if cig == null:
		return
	var c := cig
	cig = null
	var tw := c.create_tween()
	tw.tween_property(c, "position", c.position + Vector3(0.05, -0.4, 0.1), 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(c.queue_free)


# ---------------------------------------------------------------- story
func _wade_look(yaw_deg: float) -> void:
	var tw := create_tween()
	tw.tween_property(wade.get_node("Head"), "rotation_degrees:y", yaw_deg, 0.4)


## A still figure at the roadside that scrolls past and is gone.
func _roadside_figure() -> void:
	var f := B.person(world, Vector3(-4.2, 0, -45), {"face": "june", "skin": Color(0.96, 0.93, 0.9), "shirt": Color(0.85, 0.68, 0.2), "long_hair": true, "hair": Color(0.1, 0.07, 0.05)})
	movers.append(f)
	await G.wait(5.0)
	movers.erase(f)
	f.queue_free()


func story() -> void:
	if "--dbgsmash" in OS.get_cmdline_user_args():   # hold a ??? line on screen for a screenshot
		G.black(false)
		await G.smash("HE THINKS YOU'RE A FUCKING BURDEN.", 10.0, true)
		return
	if "--dbg" in OS.get_cmdline_user_args():   # jump to the back-seat view for a screenshot
		G.black(false)
		cig_box.visible = true
		lighter_box.visible = true
		await _lean_back(true)
		await G.player.look_toward(bag.global_position + Vector3(0, -0.2, 0), 0.3)
		return
	G.sfx("phone")
	await G.wait(11.0)
	# title card over black, no sound
	var title := Label.new()
	title.text = "HULDRA"
	title.add_theme_font_size_override("font_size", 22)
	title.size = Vector2(426, 240)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.modulate = Color(0.85, 0.82, 0.78, 0.0)
	G.ui.add_child(title)
	var ttw := create_tween()
	ttw.tween_property(title, "modulate:a", 1.0, 0.2 if G.auto else 2.5)
	ttw.tween_interval(0.1 if G.auto else 2.5)
	ttw.tween_property(title, "modulate:a", 0.0, 0.2 if G.auto else 2.0)
	await ttw.finished
	title.queue_free()
	await G.wait(1.0)
	G.play("amb", "rain_light", -8, true, 3.0)
	await G.fade_in(3.0)
	await G.wait(1.0)
	await G.say([["WADE", "Good... You're awake."]])
	await G.say([["EZRA", "Where am I? What time is it?"]])
	await G.say([["WADE", "My old car. My wife's using the new one."], ["WADE", "It's about 2 am, I think..."],
		["WADE", "Your mother asked me to get you..."],
		["WADE", "She said you weren't answering her calls anymore, and she was... worried."]])
	await G.say([["EZRA", "I can't remember what happened."], ["EZRA", "Where are we going?"]])
	_wade_look(0)
	await G.say([["WADE", "Don't you recognise the road?"],
		["WADE", "We're going to your mom's house. She asked you to stay there for the night."]])
	await G.wait(0.8)
	await _lean_back(true)
	await G.player.look_toward(bag.global_position + Vector3(0, -0.2, 0), 0.8)
	await G.say([["EZRA", "Why is my stuff here?"]])
	_wade_look(25)
	await G.say([["WADE", "Oh... uh, your mom asked me to pack some of your things."],
		["WADE", "Just for a few days. Not a big deal."]])
	await G.say([["EZRA", "\"Not a big deal.\""]])
	_lean_back(false)
	await G.player.look_toward(Vector3(0, 1.2, -6), 0.8)
	_wade_look(0)
	await G.say([["WADE", "Uh, wasn't there supposed to be a turn here?"], ["WADE", "Maybe later?"],
		["WADE", "It's been a while since I drove out this way."]])
	_wade_look(25)
	await G.say([["WADE", "When was the last time you talked to your mother?"], ["WADE", "She seemed really worried, you know."]])
	await G.say([["EZRA", "A month... maybe."]])
	await G.say([["WADE", "Ezra, I'm sorry about what happened to June."],
		["WADE", "I really am. But you can't shut yourself away for six months."]])
	await G.say([["EZRA", "I'm fine.", "shake"], ["EZRA", "Ok. I just needed some time. I'll be alright."]])
	await G.say([["WADE", "Yeah, yeah, of course."],
		["WADE", "It's getting really late."], ["WADE", "I have to get home too. I can't stay long. Maisie's got school tomorrow."]])
	await G.say([["EZRA", "Hmm."]])
	_wade_look(0)

	# ---- cigarette
	await G.wait(1.5)
	G.task("TASK: Grab a cigarette")
	await G.interact(bag, "Grab a cigarette", Vector3(1.0, 0.8, 0.8))
	G.sfx("click", -6)
	G.task("")
	_hold_cig()
	G.player.set_lighter(true)
	await G.wait(1.2)
	G.player.set_lighter(false)
	await G.wait(1.5)
	# fog creeps in
	var tw := create_tween()
	tw.tween_property(G.env, "fog_density", 0.065, 20.0)
	await G.say([["WADE", "The weather's getting worse..."]])
	await G.say([["EZRA", "Why did my mom call you?"]])
	await G.say([["WADE", "I don't know. She'd been calling me for a few days..."]])

	# ---- ringing begins
	G.ring(-30, 1.0)
	await G.wait(1.0)
	await G.wait(1.2)
	await G.smash("THEN WHY NOW...", 1.6, true)
	_roadside_figure()
	await G.say([["EZRA", "So why'd you come now?"]])
	await G.say([["WADE", "I just felt like you weren't doing well, so I rushed over to help."]])
	await G.wait(1.5)
	await G.say([["WADE", "Ezra, if you ever feel uneasy, you can reach out to your mom."], ["WADE", "Or people at work."],
		["WADE", "I'm sure they'd be glad to help out, you know?"]])
	G.ring(-22, 1.0)
	await G.wait(1.0)
	G.subliminal("hollow", 0.07)
	await G.smash("WADE HAS A HABIT OF RUNNING HIS MOUTH...", 1.8, true)
	await G.wait(1.5)
	G.ring(-60, 3.0)
	await G.say([["EZRA", "You talk a lot, Wade..."]])
	_wade_look(25)
	await G.say([["WADE", "What did you say?"]])
	await G.say([["EZRA", "I said you can't shut the fuck up.", "shake"]])
	await G.say([["WADE", "Are you still drunk?"], ["WADE", "What the hell is wrong with you?"]])
	G.ring(-16, 2.0)
	G.post_fx("aberr", 3.0, 3.0)
	G.breathe(true, -12)
	await G.say([["EZRA", "Oh god, my head hurts. I want to go back.", "shake"]])
	await G.say([["WADE", "Look, man, I just want to drop you off and go home."],
		["WADE", "I don't know why your mother kept insisting I talk to you and check you're alright."]])
	G.cam_shake(0.02, 3.0)
	G.stop("amb", 0.1)
	await G.wait(1.5)
	G.subliminal("hollow", 0.1)
	# the sentence tears apart before it finishes (??? completes it in the basement: "BURDEN.")
	G.glitch(0.6, 1.0)
	G.sfx("stinger", -6)
	await G.smash("HE THINKS YOU'RE A FUCKING BURDEN.", 2.2, true)
	G.vol("amb", -20, 0.5)
	G.sfx("heartbeat", -4)
	G.post_fx("blur", 0.6, 2.0)
	await G.say([["EZRA", "Sure, sure, but turn the car around now.", "shake"], ["EZRA", "I have to go back home.", "shake"]])
	await G.say([["WADE", "Turn the car around?"], ["WADE", "What does that achieve?"],
		["WADE", "Your mother will just keep calling me all over again."]])
	await G.say([["WADE", "Your mother still thinks we're close."]])
	G.ring(-8, 3.0)
	G.post_fx("blur", 1.2, 3.0)
	await G.wait(1.5)
	await G.smash("THERE'S NO POINT TO THIS.", 1.8, true)
	await G.wait(1.5)
	await G.choice("Grab the wheel")
	_drop_cig()
	if steer_wheel:
		steer_wheel.create_tween().tween_property(steer_wheel, "rotation_degrees:y", 70.0, 0.4)
	await G.say([["", "You grabbed the wheel."]])
	G.cam_shake(0.1, 1.2)
	var steer := create_tween()
	steer.tween_property(car, "rotation_degrees:z", 6.0, 0.4)
	await G.say([["WADE", "EZRA! WHAT THE FUCK ARE YOU DOING?", "shake"]])
	G.black(true)
	G.stop_all()
	G.breathe(false)
	G.sfx("crash")
	await G.wait(3.5)
	G.goto(2)
