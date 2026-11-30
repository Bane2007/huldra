extends CanvasLayer

class_name DialogueSystem

@onready var bg = $Background
@onready var name_label = $Background/NameLabel
@onready var text_label = $Background/TextLabel
@onready var prompt = $Background/PromptLabel
@onready var audio_player = $AudioStreamPlayer

var is_active = false
var lines = []
var current_line = 0
var char_index = 0
var timer = 0.0
var type_speed = 0.04
var is_finished = false
var current_effect = ""

const COLORS = {
	"JIMMY": Color.GREEN_YELLOW,
	"ANYA": Color.CYAN,
	"SWANSEA": Color.YELLOW,
	"SYSTEM": Color.RED
}

func _ready():
	bg.hide()
	prompt.hide()

func start_dialogue(new_lines):
	lines = new_lines
	current_line = 0
	is_active = true
	bg.show()
	load_line()

func load_line():
	var line_data = lines[current_line]
	var speaker = line_data[0]
	var text = line_data[1]
	current_effect = line_data[2] if line_data.size() > 2 else ""
	
	name_label.text = "[" + speaker + "]"
	if COLORS.has(speaker):
		name_label.modulate = COLORS[speaker]
	else:
		name_label.modulate = Color.WHITE
		
	text_label.text = ""
	text_label.set_meta("full_text", text)
	char_index = 0
	is_finished = false
	prompt.hide()

func _process(delta):
	if not is_active: return
	
	if current_effect == "shaky":
		text_label.position = Vector2(8, 20) + Vector2(randf_range(-1, 1), randf_range(-1, 1))
	else:
		text_label.position = Vector2(8, 20)
	
	if is_finished:
		prompt.visible = sin(Time.get_ticks_msec() / 100.0) > 0
		if Input.is_action_just_pressed("ui_accept"):
			next_line()
		return
		
	if Input.is_action_just_pressed("ui_accept"):
		text_label.text = text_label.get_meta("full_text")
		is_finished = true
		return
		
	timer += delta
	if timer >= type_speed:
		timer = 0
		var full = text_label.get_meta("full_text")
		if char_index < full.length():
			var c = full[char_index]
			text_label.text += c
			char_index += 1
		else:
			is_finished = true

func _input(event):
	if not is_active:
		if event is InputEventKey and event.pressed:
			if event.keycode == KEY_1:
				start_dialogue([["JIMMY", "Can you hear me? Is the link stable?"], ["SYSTEM", "STABILIZATION COMPLETE.", "wavy"]])
			elif event.keycode == KEY_2:
				start_dialogue([["SWANSEA", "What is this place? It's just endless."], ["SYSTEM", "STAY AWAY.", "shaky"]])
			elif event.keycode == KEY_3:
				start_dialogue([["ANYA", "The corridors go on forever..."], ["SYSTEM", "ERROR.", "shaky"]])

func next_line():
	current_line += 1
	if current_line >= lines.size():
		end_dialogue()
	else:
		load_line()

func end_dialogue():
	is_active = false
	bg.hide()
	prompt.hide()
