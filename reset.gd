extends Button

@onready var root = get_tree().current_scene
@onready var speedman = $"../SpeedMan"

func _on_pressed() -> void:
	speedman.running = false
	speedman.seconds_elapsed = 0
	speedman.speed_reset()
	root.reset_calc()
