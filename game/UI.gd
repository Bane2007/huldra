extends CanvasLayer
## Code-built HUD: letterbox dialogue, ??? smash text, task bar, E prompt, single-choice
## button, minigames (green bar, can circle, hold), credits, fade. All calls go through G.

signal _adv
signal _picked

const W := 426
const H := 240

var box: Panel
var name_l: Label
var text_l: RichTextLabel
var next_l: Label
var task_l: Label
var prompt_l: Label
var smash_l: Label
var btn: Panel
var btn_l: Label
var mini: Mini
var credits_l: Label
var fade: ColorRect
var flash: TextureRect

var typing := false
var _skip := false
var smash_shake := false
var smash_ghosts: Array = []
var smash_text := ""
var _corrupt_t := 0.0
const GLYPHS := "#%&@$!?/\\|"


func _ready() -> void:
	layer = 5
	process_mode = Node.PROCESS_MODE_ALWAYS

	box = Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0, 0, 0, 0.92)
	sb.border_color = Color(0.25, 0.25, 0.25)
	sb.set_border_width_all(1)
	box.add_theme_stylebox_override("panel", sb)
	box.position = Vector2(20, H - 62)
	box.size = Vector2(W - 40, 56)
	add_child(box)
	name_l = _label(box, Vector2(8, 3), 9)
	text_l = RichTextLabel.new()
	text_l.bbcode_enabled = true
	text_l.scroll_active = false
	text_l.position = Vector2(8, 16)
	text_l.size = Vector2(W - 60, 38)
	text_l.add_theme_font_size_override("normal_font_size", 9)
	text_l.add_theme_constant_override("line_separation", -1)
	box.add_child(text_l)
	next_l = _label(box, Vector2(W - 52, 42), 8)
	next_l.text = "v"
	box.hide()

	task_l = _label(self, Vector2(0, 6), 9)
	task_l.size = Vector2(W, 14)
	task_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	task_l.add_theme_color_override("font_outline_color", Color.BLACK)
	task_l.add_theme_constant_override("outline_size", 3)

	prompt_l = _label(self, Vector2(0, H / 2 + 14), 8)
	prompt_l.size = Vector2(W, 12)
	prompt_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt_l.modulate = Color(0.85, 0.85, 0.8)
	prompt_l.add_theme_color_override("font_outline_color", Color.BLACK)
	prompt_l.add_theme_constant_override("outline_size", 3)

	smash_l = _label(self, Vector2.ZERO, 30)
	smash_l.size = Vector2(W, H)
	smash_l.pivot_offset = Vector2(W / 2, H / 2)
	smash_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	smash_l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	smash_l.autowrap_mode = TextServer.AUTOWRAP_WORD
	var serif := SystemFont.new()
	serif.font_names = PackedStringArray(["Times New Roman", "Georgia", "serif"])
	serif.antialiasing = TextServer.FONT_ANTIALIASING_NONE
	smash_l.add_theme_font_override("font", serif)
	smash_l.add_theme_color_override("font_color", Color(0.93, 0.9, 0.84))
	smash_l.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	smash_l.add_theme_constant_override("outline_size", 4)
	smash_l.hide()
	# red / cyan ghost copies that tear away from the main text
	for gc in [Color(0.9, 0.05, 0.05, 0.75), Color(0.1, 0.8, 0.9, 0.45)]:
		var g := _label(self, Vector2.ZERO, 30)
		g.size = Vector2(W, H)
		g.pivot_offset = Vector2(W / 2, H / 2)
		g.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		g.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		g.autowrap_mode = TextServer.AUTOWRAP_WORD
		g.add_theme_font_override("font", serif)
		g.add_theme_color_override("font_color", gc)
		g.hide()
		smash_ghosts.append(g)
	move_child(smash_l, -1)

	btn = Panel.new()
	var bs := StyleBoxFlat.new()
	bs.bg_color = Color(0, 0, 0, 0.85)
	bs.border_color = Color(0.85, 0.85, 0.8)
	bs.set_border_width_all(1)
	btn.add_theme_stylebox_override("panel", bs)
	btn.size = Vector2(170, 24)
	btn.position = Vector2((W - 170) / 2, H / 2 + 30)
	add_child(btn)
	btn_l = _label(btn, Vector2.ZERO, 10)
	btn_l.size = btn.size
	btn_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	btn_l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	btn.hide()

	mini = Mini.new()
	mini.size = Vector2(W, H)
	add_child(mini)

	credits_l = _label(self, Vector2(0, H), 10)
	credits_l.size = Vector2(W, 600)
	credits_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	credits_l.hide()

	flash = TextureRect.new()
	flash.size = Vector2(W, H)
	flash.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	flash.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	flash.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flash.hide()
	add_child(flash)

	fade = ColorRect.new()
	fade.color = Color(0, 0, 0, 0)
	fade.size = Vector2(W, H)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fade)


func _label(parent: Node, pos: Vector2, size: int) -> Label:
	var l := Label.new()
	l.position = pos
	l.add_theme_font_size_override("font_size", size)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l


func _process(_d: float) -> void:
	if smash_l.visible:
		var amp := 3.0 if smash_shake else 1.2
		smash_l.position = Vector2(randf_range(-amp, amp), randf_range(-amp, amp))
		for i in smash_ghosts.size():
			var g: Label = smash_ghosts[i]
			var side := -1.0 if i == 0 else 1.0
			g.position = Vector2(side * randf_range(2, 6), randf_range(-2, 2)) + (Vector2(side * randf_range(8, 20), 0) if randf() < 0.08 else Vector2.ZERO)
			g.scale = smash_l.scale
			g.visible = randf() > 0.1
		# letters rot into symbols for a frame or two, then come back
		_corrupt_t -= _d
		if _corrupt_t <= 0.0:
			_corrupt_t = randf_range(0.05, 0.14)
			var t := smash_text
			if randf() < 0.55 and t.length() > 0:
				for k in randi_range(1, 3):
					var idx := randi() % t.length()
					if t[idx] != " ":
						t[idx] = GLYPHS[randi() % GLYPHS.length()]
			smash_l.text = t
			for g in smash_ghosts:
				g.text = t
	if btn.visible:
		btn.modulate.a = 0.75 + 0.25 * sin(Time.get_ticks_msec() / 200.0)
	if next_l.visible:
		next_l.visible = true
		next_l.modulate.a = 1.0 if sin(Time.get_ticks_msec() / 120.0) > 0 else 0.0


func _input(e: InputEvent) -> void:
	var go: bool = e.is_action_pressed("ui_accept") or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT) or (e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_E)
	if not go:
		if mini.mode == "circle" and e is InputEventMouseMotion:
			mini.motion(e.relative)
		return
	if mini.mode == "bar":
		mini.pressed = true
		get_viewport().set_input_as_handled()
	elif btn.visible:
		get_viewport().set_input_as_handled()
		_picked.emit()
	elif box.visible:
		get_viewport().set_input_as_handled()
		if typing:
			_skip = true
		else:
			_adv.emit()


# ---------------- dialogue ----------------
func say(lines: Array) -> void:
	G.busy = true
	box.show()
	for ln in lines:
		var spk: String = ln[0]
		var txt: String = ln[1]
		var fx: String = ln[2] if ln.size() > 2 else ""
		name_l.text = spk
		name_l.modulate = G.COLORS.get(spk, Color(0.7, 0.7, 0.7))
		var bb := txt
		var col := "#e8e2d8"
		if spk == "":
			col = "#a8a49c"
			bb = "[i]%s[/i]" % bb
		if "whisper" in fx:
			col = "#8f8a82"
		if "shake" in fx:
			bb = "[shake rate=30.0 level=8 connected=1]%s[/shake]" % bb
		if "wavy" in fx:
			bb = "[wave amp=20.0 freq=3.0 connected=1]%s[/wave]" % bb
		text_l.text = "[color=%s]%s[/color]" % [col, bb]
		text_l.visible_characters = 0
		var n := text_l.get_total_character_count()
		var spd := 0.07 if "whisper" in fx else 0.032
		var beep: String = G.BEEPS.get(spk, "")
		typing = true
		_skip = false
		next_l.hide()
		if "shake" in fx:
			G.cam_shake(0.02, 0.4)
		for i in n:
			if _skip or G.auto:
				break
			text_l.visible_characters = i + 1
			if beep != "" and i % 2 == 0:
				G.sfx(beep, -20.0 if "whisper" in fx else -12.0, randf_range(0.95, 1.05))
			await G.wait(spd)
		text_l.visible_characters = -1
		typing = false
		next_l.show()
		if G.auto:
			await G.wait(0.05)
		else:
			await _adv
	box.hide()
	next_l.hide()
	G.busy = false


func smash(text: String, dur := 1.6, shake := false) -> void:
	if text.length() > 20 and not "\n" in text:      # long lines: break at the space nearest the middle
		var best := -1
		for i in text.length():
			if text[i] == " " and (best < 0 or absi(i - text.length() / 2) < absi(best - text.length() / 2)):
				best = i
		if best > 0:
			text = text.substr(0, best) + "\n" + text.substr(best + 1)
	smash_text = text
	smash_l.text = text
	smash_l.position = Vector2.ZERO
	# shrink long lines so they always fit on screen
	var longest := 0
	for ln in text.split("\n"):
		longest = maxi(longest, ln.length())
	var fs := clampi(int(34.0 * 15.0 / maxf(longest, 15.0)), 20, 34)
	smash_l.add_theme_font_size_override("font_size", fs)
	for g in smash_ghosts:
		g.add_theme_font_size_override("font_size", fs)
		g.text = text
		g.show()
	# the whole world drops into darkness while ??? speaks
	var prev_dark: float = G.post.get_shader_parameter("dark")
	G.post.set_shader_parameter("dark", maxf(prev_dark, 0.82))
	smash_l.show()
	smash_shake = shake
	smash_l.scale = Vector2(1.7, 2.6)       # slams in tall and stretched, settles still too tall
	create_tween().tween_property(smash_l, "scale", Vector2(1.0, 1.35), 0.08)
	G.sfx("hit", -3)
	G.sfx("whisper_lr", -10, 0.7)
	G.cam_shake(0.06, 0.3)
	G.glitch(0.25, 1.0)
	await G.wait(0.2 if G.auto else dur)
	smash_l.hide()
	for g in smash_ghosts:
		g.hide()
	G.glitch(0.08, 0.6)
	G.post_fx("dark", prev_dark, 0.6)


func flash_face(tex: Texture2D) -> void:
	flash.texture = tex
	flash.visible = tex != null


func task(text: String) -> void:
	task_l.text = text
	if text != "":
		task_l.modulate.a = 0
		create_tween().tween_property(task_l, "modulate:a", 1.0, 0.6)


func set_prompt(text: String) -> void:
	prompt_l.text = text


func choice(label: String) -> void:
	G.busy = true
	btn_l.text = "[ %s ]" % label.to_upper()
	btn.show()
	if G.auto:
		await G.wait(0.05)
	else:
		await _picked
	btn.hide()
	G.sfx("click", -6)
	G.busy = false


# ---------------- minigames ----------------
## Stop the moving cursor in the green zone `need` times in a row.
## on_pass(i): awaited after each success (i = 0..need-1).
## freeze_first(): if valid, awaited the first time the cursor enters the zone (bar freezes).
func green_bar(need := 3, on_pass := Callable(), freeze_first := Callable(), title := "") -> void:
	G.busy = true
	mini.start("bar", title)
	mini.need = need
	if G.auto:
		if freeze_first.is_valid():
			await freeze_first.call()
		for i in need:
			mini.count = i + 1
			if on_pass.is_valid():
				await on_pass.call(i)
		mini.stop()
		G.busy = false
		return
	var froze := not freeze_first.is_valid()
	while mini.count < need:
		await get_tree().process_frame
		if not froze and mini.in_zone():
			froze = true
			mini.frozen = true
			await freeze_first.call()
			mini.frozen = false
			mini.pressed = false
		if mini.pressed:
			mini.pressed = false
			if mini.in_zone():
				mini.count += 1
				G.sfx("good", -4)
				mini.new_zone()
				if on_pass.is_valid():
					mini.frozen = true
					await on_pass.call(mini.count - 1)
					mini.frozen = false
					mini.pressed = false
			else:
				G.sfx("fail", -8)   # a miss just doesn't count; progress is kept
				G.cam_shake(0.04, 0.2)
	await G.wait(0.15)
	mini.stop()
	G.busy = false


## Hold LMB and drag the mouse around the lid once.
func can_circle() -> void:
	G.busy = true
	mini.start("circle", "BEN'S BEANS")
	if not G.auto:
		while mini.prog < 1.0:
			await get_tree().process_frame
	mini.stop()
	G.sfx("can", -4)
	G.busy = false


## Hold E / LMB until the bar fills.
func hold(label: String, secs := 2.0) -> void:
	G.busy = true
	mini.start("hold", label)
	if not G.auto:
		while mini.prog < 1.0:
			await get_tree().process_frame
			var held := Input.is_physical_key_pressed(KEY_E) or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
			mini.prog = clampf(mini.prog + get_process_delta_time() / secs * (1.0 if held else -0.5), 0, 1)
	mini.stop()
	G.busy = false


func credits(text: String, dur := 40.0) -> void:
	credits_l.text = text
	credits_l.position.y = H
	credits_l.show()
	var tw := create_tween()
	tw.tween_property(credits_l, "position:y", -credits_l.get_minimum_size().y - 20, 1.0 if G.auto else dur)
	await tw.finished
	credits_l.hide()


func fade_to(a: float, t := 1.0) -> void:
	var tw := create_tween()
	tw.tween_property(fade, "color:a", a, 0.01 if G.auto else t)
	await tw.finished


func reset() -> void:
	box.hide()
	btn.hide()
	smash_l.hide()
	for g in smash_ghosts:
		g.hide()
	mini.stop()
	task("")
	set_prompt("")


class Mini extends Control:
	var mode := ""
	var title := ""
	var cur := 0.0
	var dirv := 1.0
	var zone := 0.5
	var zw := 0.34
	var speed := 0.5
	var count := 0
	var need := 3
	var pressed := false
	var frozen := false
	var prog := 0.0
	var vc := Vector2.ZERO
	var last_ang := 0.0
	var acc := 0.0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func start(m: String, t := "") -> void:
		mode = m
		title = t
		count = 0
		prog = 0.0
		acc = 0.0
		cur = 0.0
		speed = 0.5
		pressed = false
		frozen = false
		vc = Vector2(0, -40)
		last_ang = vc.angle()
		new_zone()
		show()

	func stop() -> void:
		mode = ""
		hide()

	func new_zone() -> void:
		zone = randf_range(0.25, 0.75)
		speed += 0.04

	func in_zone() -> bool:
		return absf(cur - zone) < zw / 2

	func motion(rel: Vector2) -> void:
		if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			return
		vc = (vc + rel * 0.6).limit_length(60)
		if vc.length() < 20:
			return
		var a := vc.angle()
		acc += wrapf(a - last_ang, -PI, PI)
		last_ang = a
		prog = clampf(absf(acc) / TAU, 0, 1)

	func _process(d: float) -> void:
		if mode == "bar" and not frozen:
			cur += dirv * speed * d
			if cur > 1.0 or cur < 0.0:
				dirv = -dirv
				cur = clampf(cur, 0, 1)
		if mode != "":
			queue_redraw()

	func _draw() -> void:
		var c := size / 2
		var f := ThemeDB.fallback_font
		match mode:
			"bar":
				var w := 180.0
				var r := Rect2(c.x - w / 2, c.y + 40, w, 9)
				draw_rect(r.grow(2), Color.BLACK)
				draw_rect(r, Color(0.15, 0.15, 0.15))
				draw_rect(Rect2(r.position.x + (zone - zw / 2) * w, r.position.y, zw * w, r.size.y), Color(0.25, 0.7, 0.3))
				draw_rect(Rect2(r.position.x + cur * w - 1, r.position.y - 3, 3, r.size.y + 6), Color.WHITE)
				for i in need:
					draw_rect(Rect2(c.x - need * 7 + i * 14, c.y + 56, 9, 4), Color(0.25, 0.7, 0.3) if i < count else Color(0.3, 0.3, 0.3))
				draw_string(f, Vector2(0, c.y + 74), "SPACE", HORIZONTAL_ALIGNMENT_CENTER, size.x, 8, Color(0.7, 0.7, 0.7))
			"circle":
				draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.6))
				draw_circle(c, 46, Color(0.45, 0.44, 0.42))
				draw_circle(c, 40, Color(0.6, 0.58, 0.55))
				draw_arc(c, 40, -PI / 2, -PI / 2 + TAU * prog, 48, Color(0.1, 0.05, 0.03), 3)
				draw_circle(c + vc.normalized() * 40, 3, Color.WHITE)
				draw_string(f, Vector2(0, c.y + 64), title, HORIZONTAL_ALIGNMENT_CENTER, size.x, 10, Color(0.95, 0.8, 0.5))
				draw_string(f, Vector2(0, c.y + 76), "hold LMB and circle the lid", HORIZONTAL_ALIGNMENT_CENTER, size.x, 8, Color(0.7, 0.7, 0.7))
			"hold":
				var w2 := 140.0
				var r2 := Rect2(c.x - w2 / 2, c.y + 40, w2, 7)
				draw_rect(r2.grow(2), Color.BLACK)
				draw_rect(Rect2(r2.position, Vector2(w2 * prog, r2.size.y)), Color(0.8, 0.78, 0.7))
				draw_string(f, Vector2(0, c.y + 62), "hold E  -  " + title, HORIZONTAL_ALIGNMENT_CENTER, size.x, 8, Color(0.7, 0.7, 0.7))
