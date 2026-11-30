extends CharacterBody3D
## First-person controller. Invisible body, no crosshair, no jump. E interacts via ray.

var speed := 2.6
var can_move := true
var can_look := true
var yaw := 0.0
var pitch := 0.0
var pitch_min := -1.35
var pitch_max := 1.35
var yaw_limit := INF          # set for seated mode: clamp around yaw_center
var yaw_center := 0.0
var step_kind := "step"       # "step" (outdoor) or "step_wood"
var gravity_on := true
var focus: Node3D = null
var lighter_ok := true        # F flicks the lighter (scenes can disable)

var cam: Camera3D
var lighter: OmniLight3D
var glow: OmniLight3D
var ray: RayCast3D
var _step_acc := 0.0
var _shake := 0.0
var _shake_t := 0.0
var _bob := 0.0
var moving := false


func _ready() -> void:
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.3
	cap.height = 1.75
	col.shape = cap
	col.position.y = 0.875
	add_child(col)
	floor_snap_length = 0.4
	floor_max_angle = deg_to_rad(50)
	cam = Camera3D.new()
	cam.position.y = 1.6
	cam.fov = 72
	cam.near = 0.04
	cam.far = 150
	add_child(cam)
	cam.current = true
	lighter = OmniLight3D.new()
	lighter.light_color = Color(1, 0.6, 0.3)
	lighter.omni_range = 4.5
	lighter.light_energy = 0.0
	lighter.position = Vector3(0.25, -0.2, -0.4)
	cam.add_child(lighter)
	glow = OmniLight3D.new()
	glow.light_color = Color(0.6, 0.45, 0.45)
	glow.omni_range = 7.0
	glow.light_energy = 0.55
	cam.add_child(glow)
	ray = RayCast3D.new()
	ray.target_position = Vector3(0, 0, -2.6)
	ray.collide_with_areas = true
	ray.add_exception(self)
	cam.add_child(ray)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func spawn(pos: Vector3, yaw_deg := 0.0, pitch_deg := 0.0) -> void:
	global_position = pos + Vector3(0, 0.06, 0)   # never spawn flush with a floor (tunnels through)
	yaw = deg_to_rad(yaw_deg)
	pitch = deg_to_rad(pitch_deg)
	velocity = Vector3.ZERO
	_apply()


## Seated: no movement, look clamped to +-limit_deg around current yaw.
func seat(pos: Vector3, yaw_deg: float, limit_deg := 100.0) -> void:
	spawn(pos, yaw_deg)
	can_move = false
	gravity_on = false
	yaw_center = yaw
	yaw_limit = deg_to_rad(limit_deg)


func unseat() -> void:
	can_move = true
	gravity_on = true
	yaw_limit = INF


func set_lighter(on: bool) -> void:
	lighter.light_energy = 1.3 if on else 0.0
	if on:
		G.sfx("lighter", -6)


func shake(amount: float, dur: float) -> void:
	_shake = amount
	_shake_t = dur


## Smoothly turn the camera to look at a world point.
func look_toward(target: Vector3, dur := 0.8) -> void:
	var from := cam.global_position
	var d := target - from
	var ty := atan2(-d.x, -d.z)
	var tp := atan2(d.y, Vector2(d.x, d.z).length())
	var y0 := yaw
	ty = y0 + wrapf(ty - y0, -PI, PI)
	var tw := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	tw.tween_method(func(v): yaw = v; _apply(), y0, ty, dur)
	tw.tween_method(func(v): pitch = v; _apply(), pitch, clamp(tp, pitch_min, pitch_max), dur)
	await tw.finished


func _apply() -> void:
	rotation = Vector3(0, yaw, 0)
	cam.rotation.x = pitch


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion and can_look and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		yaw -= e.relative.x * 0.004
		pitch = clamp(pitch - e.relative.y * 0.004, pitch_min, pitch_max)
		if yaw_limit < INF:
			yaw = clamp(yaw, yaw_center - yaw_limit, yaw_center + yaw_limit)
		_apply()
	elif e is InputEventKey and e.pressed and not e.echo:
		if e.keycode == KEY_ESCAPE:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED
		elif e.keycode == KEY_F and lighter_ok and not G.busy:
			set_lighter(lighter.light_energy <= 0.0)
		elif e.keycode == KEY_E and focus and not G.busy:
			G.interacted.emit(focus)
	elif e is InputEventMouseButton and e.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _physics_process(d: float) -> void:
	var dir := Vector3.ZERO
	if can_move and not G.busy_move:
		if Input.is_physical_key_pressed(KEY_W): dir.z -= 1
		if Input.is_physical_key_pressed(KEY_S): dir.z += 1
		if Input.is_physical_key_pressed(KEY_A): dir.x -= 1
		if Input.is_physical_key_pressed(KEY_D): dir.x += 1
	dir = transform.basis * dir
	dir.y = 0
	dir = dir.normalized()
	velocity.x = dir.x * speed
	velocity.z = dir.z * speed
	if gravity_on:
		velocity.y = -0.5 if is_on_floor() else velocity.y - 9.8 * d
	else:
		velocity.y = 0
	move_and_slide()
	var v := get_real_velocity()
	v.y = 0
	moving = dir.length() > 0.1 and v.length() > 0.3
	if moving:
		_step_acc += v.length() * d
		_bob += d * 9.0
		if _step_acc > 0.8:
			_step_acc = 0
			G.sfx(step_kind, -16)
	var off := Vector2(0, sin(_bob) * 0.025 if moving else 0.0)
	if _shake_t > 0:
		_shake_t -= d
		off += Vector2(randf_range(-1, 1), randf_range(-1, 1)) * _shake
	cam.h_offset = off.x
	cam.v_offset = off.y
	# interaction focus
	focus = null
	if ray.is_colliding() and not G.busy:
		var n: Node = ray.get_collider()
		while n and not n.has_meta("interact"):
			n = n.get_parent()
			if n == get_tree().root:
				n = null
		focus = n as Node3D
	G.ui.set_prompt(("[E] " + str(focus.get_meta("interact"))) if focus else "")
