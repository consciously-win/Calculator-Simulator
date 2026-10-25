extends Button

@onready var root = get_tree().current_scene

func _process(delta: float) -> void:
	if (root.buttons_enabled):
		disabled = false
	else:
		disabled = true

func error(errno):
	root.number = "0"
	root.isError = true
	root.errno = errno
	
func result():
	root.result = true
	root.number = str(float(root.number))
	
func lfresult():
	root.result = false
	root.lfresult = true
	root.number = str(float(root.number))

func percent():
	if (!root.result):
		if (root.operator == "+"):
			root.number = str(root.operand + root.operand * float(root.number) / 100)
		if (root.operator == "-"):
			root.number = str(root.operand - root.operand * float(root.number) / 100)
	if (root.operator == "×"):
		root.save = float(root.number)
		root.number = str(root.operand * float(root.number) / 100)
		if (root.result && root.latelyop):
			root.operand = root.save
	if (root.operator == "÷"):
		root.save = float(root.number)
		if (root.latelyop):
			if (root.result):
				if (root.operand == 0): 
					error(1)
					return
				root.number = str(1 / root.operand * 100)
			else:
				if (float(root.number) == 0): 
					error(1)
					return
				root.number = str(root.operand / float(root.number) * 100)
				root.operand = root.save
		else:
			if (root.operand == 0): 
				error(1)
				return
			root.number = str(float(root.number) / root.operand * 100)
	root.latelyop = false
	
	if (abs(float(root.number)) > abs(99999999)):
		error(2)
		return
		
	result()

func equal():
	if (root.operator == "+"):
		root.save = float(root.number)
		root.number = str(root.operand + float(root.number))
		if (!root.result):
			root.operand = root.save

	if (root.operator == "-"):
		root.save = float(root.number)
		if (root.latelyop):
			if (root.result):
				root.number = str(-root.operand)
			else:
				root.number = str(root.operand - float(root.number))
				root.operand = root.save
		else:
			root.number = str(float(root.number) - root.operand)

	if (root.operator == "×"):
		root.save = float(root.number)
		root.number = str(root.operand * float(root.number))
		if (root.result && root.latelyop):
			root.operand = root.save

	if (root.operator == "÷"):
		root.save = float(root.number)
		if (root.latelyop):
			if (root.result):
				if (root.operand == 0): 
					error(1)
					return
				root.number = str(1 / root.operand)
			else:
				if (float(root.number) == 0): 
					error(1)
					return
				root.number = str(root.operand / float(root.number))
				root.operand = root.save
		else:
			if (root.operand == 0): 
				error(1)
				return
			root.number = str(float(root.number) / root.operand)
	root.latelyop = false
	
	if (abs(float(root.number)) > abs(99999999)):
		error(2)
		return
	
	result()

func _on_button_down() -> void:
	
	if (text != "MRC"):
		root.MRC = 0
	if (text == "AC"):
		root.isOn = true
		root.isError = false
		root.number = "0"
		root.result = true
		root.lfresult = true
		root.operator = ""
		root.operand = 0
		root.latelyop = false

	if (text == "OFF"):
		root.mem = 0
		root.isOn = false

	if (!root.isError):
		if (text == "C"):
			root.number = "0"
			root.result = false
		if (text in ["0","1","2","3","4","5","6","7","8","9","."]):
			if (root.result || root.lfresult):
				root.number = "0"
				root.result = false
				root.lfresult = false
			if (root.number.replace(".", "").length() >= 8):
				return
			if ("." in root.number && text == "."):
				return
			if (root.number == "0" && text != "."):
				root.number = text
				return
			root.number += text

		if (text == "M+"):
			if (root.latelyop):
				equal()
			
			var numb = float(root.number)
			if (abs(root.mem + numb) > 99999999):
				error(2)
				return
			root.mem += numb
			result()

		if (text == "M-"):
			if (root.latelyop):
				equal()
			
			var numb = float(root.number)
			if (abs(root.mem - numb) > 99999999):
				error(2)
				return
			root.mem -= numb
			result()

		if (text == "MRC"):
			if (root.MRC == 1):
				root.mem = 0
			else:
				root.MRC = 1
				root.number = str(root.mem)
				lfresult()

		if (text == "√"):
			if (float(root.number) < 0):
				error(3)
				return
			root.number = str(sqrt(float(root.number)))
			lfresult()
			
		if (text in ["+","-","×","÷"]):
			if (!root.result):
				equal()
			root.operator = text
			root.operand = float(root.number)
			root.latelyop = true
			result()
			
		if (text == "="):
			equal()
			
		if (text == "%"):
			percent()
