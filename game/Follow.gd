extends Node
## Attached by B.follow(). Moves parent person toward the player, faces them, swings legs.

var dist := 2.2
var speed := 2.4
var _t := 0.0


func _process(d: float) -> void:
	var body := get_parent() as Node3D
	var pl: Node3D = G.player
	if body == null or pl == null:
		return
	var to := pl.global_position - body.global_position
	to.y = 0
	var moving := to.length() > dist
	if moving:
		body.global_position += to.normalized() * minf(speed * d, to.length() - dist)
	if to.length() > 0.1:
		body.look_at(body.global_position + to.normalized(), Vector3.UP)
	_t += d * (8.0 if moving else 0.0)
	var sw := sin(_t) * 25.0 if moving else 0.0
	if body.has_node("LegL"):
		body.get_node("LegL").rotation_degrees.x = sw
		body.get_node("LegR").rotation_degrees.x = -sw
		body.get_node("ArmL").rotation_degrees.x = -sw * 0.6
		body.get_node("ArmR").rotation_degrees.x = sw * 0.6
