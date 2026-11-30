extends Node3D
## Scene 8: the walk home. Blood trail, drizzle, the house breathing, the door.

var h: Dictionary
var trail_on := false
var last_drop := Vector3.ZERO
var rain_node: Node
var white: ColorRect
const WADE_POS := Vector3(2, 0, -27)


func _ready() -> void:
	var f := ForestGen.new()
	f.clear_zones = [[Vector3(0, 0, 0), 10.0], [Vector3(2, 0, -18), 3.5], [Vector3(2, 0, -11), 3.0], [Vector3(2, 0, -26), 5.0], [Vector3(-2, 0, 9), 5.0]]
	add_child(f)
	h = House.build(self)
	House.light_all(h.lamps_ground, B.LAMP_RED)
	House.light_all(h.lamps_upper, B.LAMP_RED)
	B.open_door(h.back_door, -100, 0.05)
	B.open_door(h.shed_door, -100, 0.05)
	# what was left at the treeline
	var lamp := B.lamp(self, WADE_POS + Vector3(0.9, 0.14, 0.2))
	lamp.rotation_degrees.z = 90
	B.lamp_on(lamp, B.LAMP_WARM, 1.2)
	var body := B.person(self, WADE_POS + Vector3(0, 0.16, -0.1), {"face": "wade_scared", "bandage": true})
	body.rotation_degrees.x = -90
	var pool := B.blood(self, WADE_POS + Vector3(0, 0, -0.5), 0.5)
	pool.scale = Vector3(3.5, 1, 3.0)
	# long trail already behind us
	for i in 24:
		_drop(Vector3(2 + sin(i) * 0.3, 0, -25.0 + i * 0.3))
	G.player.spawn(Vector3(2, 0, -24.0), 180)
	last_drop = G.player.global_position
	G.player.speed = 1.6
	G.player.step_kind = "step"
	G.set_env(Color(0.04, 0.03, 0.03), Color(0.12, 0.08, 0.08), 1.0, Color(0.3, 0.3, 0.33), 0.07)
	rain_node = B.rain(G.player, true)
	B.sledgehammer(G.player.cam, Vector3(0.38, -0.5, -0.65), Vector3(-80, 15, 15))
	white = ColorRect.new()
	white.color = Color(1, 1, 1, 0)
	white.size = Vector2(426, 240)
	white.mouse_filter = Control.MOUSE_FILTER_IGNORE
	G.ui.add_child(white)


func _drop(p: Vector3) -> void:
	B.blood(self, Vector3(p.x, 0, p.z), randf_range(0.1, 0.17))


func _process(_d: float) -> void:
	if not trail_on:
		return
	var p: Vector3 = G.player.global_position
	if Vector2(p.x - last_drop.x, p.z - last_drop.z).length() >= 0.6:
		last_drop = p
		_drop(p + G.player.transform.basis * Vector3(0, 0, 0.5))


func _w(t: float) -> void:
	await G.wait(0.05 if G.auto else t)


func story() -> void:
	G.play("extra", "scrape", -8)
	G.play("amb", "rain_heavy", -4)
	trail_on = true
	await _w(2.0)
	G.task("")
	# rain eases to a drizzle
	G.play("amb", "rain_light", -6, true, 6.0)
	create_tween().tween_property(G.env, "fog_density", 0.05, 8.0)
	_swap_rain()
	await G.reach(Vector3(2, 0, -17.0), 2.5)
	_pulse_windows()
	await G.wander(2.0)
	G.stop("extra", 0.3)          # silence
	await _w(2.0)
	await G.smash("COME HOME", 2.0)
	G.play("extra", "scrape", -8)
	G.sfx("whisper_l", -4)
	await G.say([["JUNE", "I'm waiting for you, Ezra.", "wavy whisper"]])
	G.sfx("whisper_r", -4)
	await G.say([["JUNE", "You did so well.", "wavy whisper"]])
	await G.reach(Vector3(2, 0, -8.0), 3.0)
	await _flash_drawing()
	G.flicker(1.5)
	# around the house to the porch
	await G.reach(Vector3(8, 0, 0), 3.0)
	await G.reach(Vector3(-2, 0, 7.6), 1.6)
	G.busy_move = true
	G.stop("extra", 0.3)
	trail_on = false
	await _w(1.0)
	await G.choice("Open the door")
	var beat := [1.0, 0.78, 0.58]
	await G.green_bar(3, func(i):
		G.sfx("heartbeat", 0, beat[i])
		G.post_fx("vignette", 0.8 + 0.1 * i, 0.4)
		await _w(0.6 + 0.4 * i))
	# the door opens onto light
	var l := OmniLight3D.new()
	l.position = Vector3(-2, 1.5, 4.2)
	l.light_color = Color(1, 1, 0.95)
	l.light_energy = 0.0
	l.omni_range = 12
	add_child(l)
	B.open_door(h.front_door, -100, 1.2)
	G.stop("amb", 1.5)
	await _w(0.8)
	create_tween().tween_property(l, "light_energy", 12.0, 1.5)
	create_tween().tween_property(white, "color:a", 1.0, 1.6)
	await _w(2.0)
	G.goto(9)


func _swap_rain() -> void:
	await _w(5.0)
	if is_instance_valid(rain_node):
		rain_node.queue_free()
	rain_node = B.rain(G.player, false)


func _pulse_windows() -> void:
	var i := 0
	for l in h.lamps_ground + h.lamps_upper:
		var li: OmniLight3D = l.get_meta("light")
		var tw := li.create_tween().set_loops()
		tw.tween_interval(i * 0.15)
		tw.tween_property(li, "light_energy", 0.4, 1.6).set_trans(Tween.TRANS_SINE)
		tw.tween_property(li, "light_energy", 2.2, 1.9).set_trans(Tween.TRANS_SINE)
		i += 1


func _flash_drawing() -> void:
	var img := Image.create(128, 96, false, Image.FORMAT_RGB8)
	img.fill(Color(0.88, 0.82, 0.66))
	var ink := Color(0.08, 0.05, 0.05)
	img.fill_rect(Rect2i(24, 36, 80, 54), ink)
	img.fill_rect(Rect2i(26, 38, 76, 50), Color(0.88, 0.82, 0.66))
	for k in 20:                                  # roof
		img.fill_rect(Rect2i(24 + k * 2, 36 - k * 1, 80 - k * 4, 1), ink)
	var red := Color(0.7, 0.05, 0.05)
	for gx in 6:                                  # far too many windows
		for gy in 5:
			img.fill_rect(Rect2i(30 + gx * 12, 40 + gy * 10, 7, 7), ink if (gx + gy) % 3 else red)
	for k in 6:
		img.fill_rect(Rect2i(52 + k * 4, 22 - k, 3, 3), ink)
	var tr: TextureRect = G.ui.flash
	tr.texture = ImageTexture.create_from_image(img)
	tr.show()
	await get_tree().process_frame
	tr.hide()
