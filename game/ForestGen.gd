extends Node3D
class_name ForestGen
## Endless forest: chunks of trees + ground generated around the player, freed when left behind.
## Usage: var f := ForestGen.new(); f.clear_zones = [[Vector3(0,0,0), 12.0]]; add_child(f)
## clear_zones: Array of [centre Vector3, radius] kept free of trees (house, car, paths).
## reseed(): regenerate every chunk with a new seed (used to make the forest "move").

var chunk := 16.0
var view := 2
var density := 9               # trees per chunk
var seed_base := 1234
var clear_zones: Array = []
var ground_color := B.MUD
var _chunks := {}
var _cur := Vector2i(99999, 99999)


func _process(_d: float) -> void:
	var p: Vector3 = G.player.global_position
	var c := Vector2i(floori(p.x / chunk), floori(p.z / chunk))
	if c != _cur:
		_cur = c
		_update()


func reseed() -> void:
	seed_base += 7919
	for k in _chunks:
		_chunks[k].queue_free()
	_chunks.clear()
	_update()


func _update() -> void:
	var keep := {}
	for x in range(-view, view + 1):
		for z in range(-view, view + 1):
			var k := Vector2i(_cur.x + x, _cur.y + z)
			keep[k] = true
			if not _chunks.has(k):
				_chunks[k] = _make(k)
	for k in _chunks.keys():
		if not keep.has(k):
			_chunks[k].queue_free()
			_chunks.erase(k)


func _make(k: Vector2i) -> Node3D:
	var n := Node3D.new()
	add_child(n)
	var o := Vector3(k.x * chunk, 0, k.y * chunk)
	B.box(n, Vector3(chunk, 1, chunk), o + Vector3(chunk / 2, -0.5, chunk / 2), ground_color)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(Vector3i(k.x, k.y, seed_base))
	for i in density:
		var p := o + Vector3(rng.randf() * chunk, 0, rng.randf() * chunk)
		var ok := true
		for zc in clear_zones:
			if Vector2(p.x - zc[0].x, p.z - zc[0].z).length() < zc[1]:
				ok = false
				break
		if ok:
			B.tree(n, p, rng.randf_range(6, 10))
	# undergrowth tufts
	for i in 6:
		var p2 := o + Vector3(rng.randf() * chunk, 0.15, rng.randf() * chunk)
		B.box(n, Vector3(0.5, 0.3, 0.5), p2, Color(0.06, 0.09, 0.06), false, Vector3(0, rng.randf() * 90, 0))
	return n
