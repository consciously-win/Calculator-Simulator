extends Button

@onready var root = get_tree().current_scene
@onready var timer = $"../SpeedrunTimer"

var speedrunmodes = ["OFF", "Overflow Error", "All Errors (OVF, ÷0, √-1)", "12345678"]
var runmode = 0
var running = false
var seconds_elapsed = 0
var errors_complete = [false, false, false]

func win():
	running = false
	root.buttons_enabled = false

func speed_reset():
	running = false
	seconds_elapsed = 0
	errors_complete = [false, false, false]

func format_timer(seconds_elapsed: float):
	
	var hours: int = int(seconds_elapsed) / 3600
	var minutes: int = int(seconds_elapsed) / 60 % 60
	var seconds: int = int(seconds_elapsed) % 60
	var milliseconds: int = int(fmod(seconds_elapsed, 1.0) * 1000)
	
	if (hours == 0):
		return "%02d:%02d:%03d" % [minutes, seconds, milliseconds]
	else:
		return "%02d:%02d:%02d:%03d" % [hours, minutes, seconds, milliseconds]

func _on_pressed() -> void:
	runmode += 1
	if (runmode > 3): runmode = 0
	text = "Speedrunning: " + speedrunmodes[runmode]
	speed_reset()
	root.reset_calc()

func _process(delta: float) -> void:
	timer.visible = (runmode != 0)
	if (runmode != 0):
		if (running):
			seconds_elapsed += delta
		timer.text = format_timer(seconds_elapsed)
		if (runmode == 1):
			if (root.isError && root.errno == 2):
				win()
		if (runmode == 2):
			if (root.isError):
				errors_complete[root.errno - 1] = true
			if (false not in errors_complete):
				win()
		if (runmode == 3):
			if (root.number == "12345678"):
				win()


func _on_mother_button_button_down() -> void:
	running = true
