extends Control

@onready var body = $"Body"
@onready var screen = $"Body/Screen"

@onready var numberdisp = $"Body/Screen/LCD/NumberDisp"
@onready var errmem = $"Body/Screen/LCD/ME"
@onready var ghosts = $"Body/Screen/LCD/Ghosts"

@onready var mbutton = $"MotherButton"

var bpadx = 12
var bpady = 20
@onready var bstarty = screen.position.y + screen.size.y + bpady

var bpadding = 5

@onready var bwidth = (body.size.x - 2*bpadx - 4*bpadding) / 5
@onready var bheight = (body.size.y - bstarty - bpady - 4*bpadding) / 5

var btnOrder = [
	"OFF", "MRC", "M-", "M+", "÷",
	"%", "7", "8", "9", "×",
	"√", "4", "5", "6", "-",
	"C", "1", "2", "3", "+",
	"AC", "0", ".", "=", " "]

var isOn = true
var isError = false
var mem = 0
var number = "0"
var result = false
var lfresult = false
var MRC = 0
var operator = ""
var operand = 0
var latelyop = false
var save = 0
var buttons_enabled = true
var errno = 0

func reset_calc():
	isOn = true
	isError = false
	mem = 0
	number = "0"
	result = false
	lfresult = false
	MRC = 0
	operator = ""
	operand = 0
	latelyop = false
	save = 0
	buttons_enabled = true
	errno = 0

func limit_decimals(val):
	if ("." in val):
		return val.left(9) if val[0] != "-" else val.left(10)
	else:
		return val
	
func strip_zero(val):
	if "." in val:
		val = val.rstrip("0").rstrip(".")
	return val

func _ready() -> void:
	for i in range(5):
		for j in range(5):
			if (btnOrder[j + i * 5] == " "):
				continue
			var button = mbutton.duplicate()
			body.add_child(button)
			
			button.text = btnOrder[j + i * 5]
			
			button.size.x = bwidth
			button.size.y = bheight
			if (btnOrder[j + i * 5] == "+"):
				button.size.y = 2 * bheight + bpadding
			button.position.y = i * (bheight + bpadding) + bstarty
			button.position.x = j * (bwidth + bpadding) + bpadx

func _process(delta: float) -> void:
	if (result || lfresult):
		number = strip_zero(limit_decimals(number))
	
	if ("-" in number):
		numberdisp.text = "-"
	else:
		numberdisp.text = " "

	var strnum = number.trim_prefix("-")
	for i in range(8 - strnum.replace(".", "").length()):
		numberdisp.text += " "
	numberdisp.text += strnum
	if ("." not in strnum):
		numberdisp.text += "."
	errmem.text = ""
	if (mem != 0): errmem.text += "M"
	errmem.text += "\n"
	if (isError): errmem.text += "E"
	
	ghosts.visible = isOn
	numberdisp.visible = isOn
	errmem.visible = isOn
