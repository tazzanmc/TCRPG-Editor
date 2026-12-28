extends Node
class_name G

const default_card : String = "res://assets/default_card.json"
const default_art : String = "res://assets/textures/art_placeholder.png"

const colors : Dictionary = {
	"white" : Color("fefefe"),
	"ardor_border" : Color(0.698, 0.91, 0.62, 1.0),
	"spark_border" : Color(1.0, 0.788, 0.49, 1.0),
	"steam_border" : Color(0.78, 0.894, 1.0, 1.0),
	"root_border" : Color(0.79, 0.675, 0.561, 1.0),
	"grave_border" : Color(0.9, 0.603, 0.9, 1.0),
}


signal global_signal(msg: String)

var saved_json : String = "res://assets/default_card.json"


func emit_global_signal(msg: String, args: Array = []) -> void:
	emit_signal("global_signal", msg, args)


func encode_json_data(value, full_objects = false):
	return JSON.stringify(JSON.from_native(value, full_objects))


func parse_json(path: String) -> Dictionary:
	var file = FileAccess.open(path, FileAccess.READ)
	var dict : Dictionary = {}
	
	var json_string = file.get_as_text()
	var json = JSON.new()
	var error = json.parse(json_string)
	
	if error == OK:
		var data_received = json.data
		if typeof(data_received) == TYPE_DICTIONARY:
			dict = data_received
			return dict
		else:
			print("Unexpected data")
	else:
		print("JSON Parse Error: ", json.get_error_message(), " in ", json_string, " at line ", json.get_error_line())
	
	return dict


func save_json(data_to_send: Variant, path: String) -> void:
	var json_string = JSON.stringify(data_to_send)
	
	# We will need to open/create a new file for this data string
	var file_access := FileAccess.open(path, FileAccess.WRITE)
	if not file_access:
		print("An error happened while saving data: ", FileAccess.get_open_error())
		return
	
	file_access.store_line(json_string)
	file_access.close()


func _unhandled_input(event: InputEvent):
	if event is InputEventKey:
		if event.pressed and event.keycode == KEY_ESCAPE:
			get_tree().quit()


func format_rich_text(old_text: String, text_label: RichTextLabel = null) -> String:
	var new_text: String
	
	## Replace guild icons
	new_text = old_text.replace("{a}","[img height=1.2em]res://assets/icons/ardor_text.svg[/img]")
	new_text = new_text.replace("{g}","[img height=1.2em]res://assets/icons/grave_text.svg[/img]")
	new_text = new_text.replace("{r}","[img height=1.2em]res://assets/icons/root_text.svg[/img]")
	new_text = new_text.replace("{s}","[img height=1.2em]res://assets/icons/spark_text.svg[/img]")
	new_text = new_text.replace("{t}","[img height=1.2em]res://assets/icons/steam_text.svg[/img]")
	# Repeat for caps
	new_text = new_text.replace("{A}","[img height=1.2em]res://assets/icons/ardor_text.svg[/img]")
	new_text = new_text.replace("{G}","[img height=1.2em]res://assets/icons/grave_text.svg[/img]")
	new_text = new_text.replace("{R}","[img height=1.2em]res://assets/icons/root_text.svg[/img]")
	new_text = new_text.replace("{S}","[img height=1.2em]res://assets/icons/spark_text.svg[/img]")
	new_text = new_text.replace("{T}","[img height=1.2em]res://assets/icons/steam_text.svg[/img]")
	
	## Generic costs
	new_text = new_text.replace("{0}","[img height=1.2em]res://assets/textures/generic_0.png[/img]")
	new_text = new_text.replace("{1}","[img height=1.2em]res://assets/textures/generic_1.png[/img]")
	new_text = new_text.replace("{2}","[img height=1.2em]res://assets/textures/generic_2.png[/img]")
	new_text = new_text.replace("{3}","[img height=1.2em]res://assets/textures/generic_3.png[/img]")
	new_text = new_text.replace("{4}","[img height=1.2em]res://assets/textures/generic_4.png[/img]")
	new_text = new_text.replace("{5}","[img height=1.2em]res://assets/textures/generic_5.png[/img]")
	new_text = new_text.replace("{6}","[img height=1.2em]res://assets/textures/generic_6.png[/img]")
	new_text = new_text.replace("{7}","[img height=1.2em]res://assets/textures/generic_7.png[/img]")
	new_text = new_text.replace("{8}","[img height=1.2em]res://assets/textures/generic_8.png[/img]")
	new_text = new_text.replace("{9}","[img height=1.2em]res://assets/textures/generic_9.png[/img]")
	new_text = new_text.replace("{x}","[img height=1.2em]res://assets/textures/generic_x.png[/img]")
	new_text = new_text.replace("{X}","[img height=1.2em]res://assets/textures/generic_x.png[/img]")
	
	## Brush
	new_text = new_text.replace("{b}","[img height=1.2em]res://assets/icons/brush.svg[/img]")
	new_text = new_text.replace("{B}","[img height=1.2em]res://assets/icons/brush.svg[/img]")
	
	## Italics color
	var italics_color: String = "#858585"
	if text_label != null and text_label.theme.has_color("font_italics_color", "RichTextLabel"):
		italics_color = text_label.theme.get_color("font_italics_color", "RichTextLabel").to_html(false)

	new_text = new_text.replace("[i]", "[i][color="+italics_color+"]")
	new_text = new_text.replace("[/i]", "[/color][/i]")
	
	return new_text

## Gets the specified key of the entered dictionary. If it doesn't exist, return a fallback instead.
func set_or_default(set_to: Dictionary, key: Variant, default: Variant) -> Variant:
	if set_to.has(key):
		return set_to[key]
	return default
