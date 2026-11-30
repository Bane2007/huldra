extends Node3D
## Framework smoke test: --scene=0. Exercises house, forest, people, dialogue, minigames.

var h: Dictionary


func _ready() -> void:
	var f := ForestGen.new()
	f.clear_zones = [[Vector3(0, 0, 0), 9.0], [Vector3(2, 0, -18), 3.0]]
	add_child(f)
	h = House.build(self)
	B.lamp_on(h.lamps_ground[0])
	var w := B.person(self, Vector3(-2.1, 0, 2), {"face": "wade", "bandage": true, "jacket": Color(0.24, 0.27, 0.2), "shirt": Color(0.5, 0.48, 0.42)})
	w.rotation_degrees.y = 0
	var j := B.person(self, Vector3(-1.35, 0, 2.3), {"face": "hollow", "skin": Color(0.96, 0.93, 0.9), "shirt": Color(0.85, 0.68, 0.2), "pants": Color(0.85, 0.82, 0.78), "long_hair": true, "hair": Color(0.08, 0.06, 0.05)})
	j.rotation_degrees.y = 10
	for e in B.eye_formation(j, Vector3(0, 1.66, 0), "halo", 12, 0.3, 0.035) + B.eye_formation(j, Vector3(0, 1.3, 0), "wings", 32, 0.7, 0.05):
		e.scale = Vector3.ONE
		e.rotation_degrees.y = 180
	var cold := OmniLight3D.new(); cold.position = Vector3(-1.35, 0.6, 1.6); cold.light_color = Color(0.75, 0.8, 1.0); cold.light_energy = 1.4; cold.omni_range = 2.5; add_child(cold)
	G.player.spawn(Vector3(-1.35, 0.02, 0.3), 180, 4); G.player.cam.fov = 45
	var key := OmniLight3D.new(); key.position = Vector3(-1.9, 1.0, 1.4); key.light_color = Color(1, 0.7, 0.45); key.light_energy = 1.6; key.omni_range = 3.0; add_child(key)
	G.player.step_kind = "step_wood"
	B.rain(G.player, false)


func story() -> void:
	G.play("amb", "rain_light", -8)
	G.task("TASK: Test everything")
	await G.say([["WADE", "Test line, normal."], ["EZRA", "Shaky line.", "shake"], ["JUNE", "Wavy whisper.", "wavy whisper"], ["", "Narration."]])
	await G.smash("THEN WHY NOW...", 1.0, true)
	await G.green_bar(3, func(i): G.sfx("knock"); await G.wait(0.2))
	await G.can_circle()
	await G.hold("push", 1.0)
	await G.choice("Grab the wheel")
	await G.interact(h.front_door, "Open")
	B.open_door(h.front_door)
	House.open_hatch(h)
	await G.reach(Vector3(4.4, 0, 1.0), 1.0)
	await G.wander(1.0)
	await G.fade_out(0.5)
	await G.credits("TEST CREDITS\n\nline\nline", 2.0)
	print("TEST OK")
	if G.auto:
		get_tree().quit()
