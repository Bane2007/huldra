extends Node3D

var noise = FastNoiseLite.new()
var chunk_size = 8
var view_distance = 2 # Chunks in each direction
var chunks = {}
var current_chunk_pos = Vector2(9999, 9999) # Force initial load

var mat_walls : ShaderMaterial
var mat_floor : StandardMaterial3D

@onready var player = $"../Player"

func _ready():
	noise.seed = 12345
	noise.frequency = 0.1
	
	# GENERATE GRUNGY CONCRETE TEXTURE
	var tex_noise = FastNoiseLite.new()
	tex_noise.seed = 777
	tex_noise.noise_type = FastNoiseLite.TYPE_CELLULAR
	tex_noise.frequency = 0.1
	
	var tex = NoiseTexture2D.new()
	tex.noise = tex_noise
	tex.width = 128
	tex.height = 128
	tex.generate_mipmaps = false
	
	# Wall Material (PS1 Jitter + Scary Grey/Red)
	mat_walls = ShaderMaterial.new()
	mat_walls.shader = preload("res://ps1.gdshader")
	mat_walls.set_shader_parameter("albedo_color", Color(0.4, 0.25, 0.25)) # Greyish Red
	mat_walls.set_shader_parameter("albedo_tex", tex)
	mat_walls.set_shader_parameter("resolution", 180.0)
	
	# Floor Material (NO Jitter -> Ground does not shake + Darker Grey/Red)
	mat_floor = StandardMaterial3D.new()
	mat_floor.albedo_texture = tex
	mat_floor.albedo_color = Color(0.25, 0.15, 0.15)
	mat_floor.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST

func _process(delta):
	if not player:
		return
		
	# Check which chunk the player is in
	# World blocks are spaced by 4 units. Chunk width in world is chunk_size * 4.
	var px = int(floor(player.position.x / (chunk_size * 4.0)))
	var pz = int(floor(player.position.z / (chunk_size * 4.0)))
	var p_chunk = Vector2(px, pz)
	
	if p_chunk != current_chunk_pos:
		current_chunk_pos = p_chunk
		update_chunks()

func update_chunks():
	var active_chunks = []
	
	# Generate chunks in radius
	for x in range(-view_distance, view_distance + 1):
		for z in range(-view_distance, view_distance + 1):
			var cx = current_chunk_pos.x + x
			var cz = current_chunk_pos.y + z
			var key = Vector2(cx, cz)
			active_chunks.append(key)
			
			if not chunks.has(key):
				generate_chunk(cx, cz)
				
	# Unload distant chunks (Infinite memory management)
	var keys_to_remove = []
	for key in chunks.keys():
		if not key in active_chunks:
			chunks[key].queue_free()
			keys_to_remove.append(key)
			
	for key in keys_to_remove:
		chunks.erase(key)

func generate_chunk(cx, cz):
	var chunk = Node3D.new()
	add_child(chunk)
	chunks[Vector2(cx, cz)] = chunk
	
	# Generate Solid, Stable Floor for this chunk
	var floor_mesh = MeshInstance3D.new()
	floor_mesh.mesh = BoxMesh.new()
	var world_width = chunk_size * 4
	floor_mesh.mesh.size = Vector3(world_width, 1, world_width)
	# Center of the chunk
	floor_mesh.position = Vector3(cx * world_width + (world_width/2) - 2, -0.5, cz * world_width + (world_width/2) - 2)
	floor_mesh.material_override = mat_floor
	
	# Floor Collision
	var f_body = StaticBody3D.new()
	var f_coll = CollisionShape3D.new()
	var f_shape = BoxShape3D.new()
	f_shape.size = floor_mesh.mesh.size
	f_coll.shape = f_shape
	f_body.add_child(f_coll)
	floor_mesh.add_child(f_body)
	
	chunk.add_child(floor_mesh)

	# Generate Infinite Random Monoliths
	for x in range(chunk_size):
		for z in range(chunk_size):
			var wx = cx * chunk_size + x
			var wz = cz * chunk_size + z
			
			# Keep spawn area (0,0) clear so player doesn't spawn in a wall
			if Vector2(wx*4, wz*4).distance_to(Vector2(5, 5)) < 12.0:
				continue
				
			# Random maze walls
			var val = noise.get_noise_2d(wx * 10, wz * 10)
			if val > 0.05:
				# Random towering heights
				var h = int((noise.get_noise_2d(wx*10 + 100, wz*10 + 100) + 1) * 8) + 4
				
				var p = MeshInstance3D.new()
				p.mesh = BoxMesh.new()
				p.mesh.size = Vector3(4, h, 4)
				p.position = Vector3(wx * 4, h / 2.0, wz * 4)
				p.material_override = mat_walls
				
				# Wall collision
				var p_body = StaticBody3D.new()
				var p_coll = CollisionShape3D.new()
				var p_shape = BoxShape3D.new()
				p_shape.size = p.mesh.size
				p_coll.shape = p_shape
				p_body.add_child(p_coll)
				p.add_child(p_body)
				
				chunk.add_child(p)
