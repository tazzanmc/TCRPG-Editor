extends Control

var art_path : String = Global.default_art

@export var card_scene: PackedScene

@export var camera: Camera2D

@onready var card_inst : Card = card_scene.instantiate()
@onready var art_file : ImageTexture = ImageTexture.create_from_image(Image.load_from_file(art_path))
@onready var saved_card: Dictionary = Global.parse_json(Global.saved_json)

var saved_camera_position : Vector2

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	saved_camera_position = camera.position
	load_card()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass


func hide_scene(_from_signal: bool = false) -> void:
	%Timer.paused = true
	visible = false


func unhide_scene(from_signal: bool = false) -> void:
	%Timer.paused = false
	visible = true
	camera.offset = Vector2(0,0)
	camera.zoom = Vector2(1.0,1.0)
	camera.position = saved_camera_position
	
	if from_signal:
		saved_card = Global.parse_json(Global.saved_json)
		load_card()


func update_text() -> void:
	%XOffsetLabel.text = str(int(%XOffsetSlider.value))
	%YOffsetLabel.text = str(int(%YOffsetSlider.value))
	%ScaleLabel.text = str(%ScaleSlider.value)


func update_card(guilds: Array = []) -> void:
	%CardViewport.remove_child(card_inst)
	
	card_inst.change_name(%NameField.text)
	card_inst.change_traits(%TraitsField.text)
	card_inst.change_type(%TypeOption.text)
	card_inst.change_power(int(%PowerNumber.value))
	card_inst.change_health(int(%HealthNumber.value))
	card_inst.change_abilities(%AbilitiesField.text)
	card_inst.change_art(art_file, Vector2(int(%XOffsetSlider.value),int(%YOffsetSlider.value)), %ScaleSlider.value)
	card_inst.change_font_size(%AutoFontSize.button_pressed, %FontSizeNumber.value)
	card_inst.change_name_width(%NameWidthNumber.value)
	card_inst.change_artist(%ArtistField.text)
	
	if %XCheckBox.button_pressed:
		card_inst.change_tribute("X")
	else:
		card_inst.change_tribute(str(int(%CostNumber.value)))
	
	if guilds.size() != 5:
		for child in %GuildContainer.get_children():
			if child.button_pressed == true:
				guilds.append(true)
			else:
				guilds.append(false)
	
	
	card_inst.change_guids(guilds)
	
	%CardViewport.add_child(card_inst)


func load_card() -> void:
	if saved_card.has("Art"):
		var json_art_path : String = saved_card["Art"]
		art_path = json_art_path
		art_file = ImageTexture.create_from_image(Image.load_from_file(art_path))
	else:
		art_path = Global.default_art
		art_file = load(art_path)
	
	
	%NameField.text = Global.set_or_default(saved_card, "Name", "")
	%TraitsField.text = Global.set_or_default(saved_card, "Traits", "")
	%TypeOption.text = Global.set_or_default(saved_card, "Type", "Creature")
	%PowerNumber.value = Global.set_or_default(saved_card, "Power", 0)
	%HealthNumber.value = Global.set_or_default(saved_card, "Health", 0)
	%AbilitiesField.text = Global.set_or_default(saved_card, "Abilities", "")
	%XOffsetSlider.value = Global.set_or_default(saved_card, "ArtXOffset", 0)
	%YOffsetSlider.value = Global.set_or_default(saved_card, "ArtYOffset", 0)
	%ScaleSlider.value = Global.set_or_default(saved_card, "ArtScale", 1.0)
	%XCheckBox.button_pressed = Global.set_or_default(saved_card, "X", false)
	%CostNumber.value = Global.set_or_default(saved_card, "Tribute", 1)
	%FontSizeNumber.value = Global.set_or_default(saved_card, "FontSize", 32.0)
	%AutoFontSize.button_pressed = Global.set_or_default(saved_card, "AutoFontSize", true)
	%NameWidthNumber.value = Global.set_or_default(saved_card, "NameWidth", 10.0)
	%ArtistField.text = Global.set_or_default(saved_card, "Artist", "")
	
	var saved_guilds : Array = Global.set_or_default(saved_card, "Guilds", [true, true, true, true, true])
	var i : int = 0
	
	for child in %GuildContainer.get_children():
		child.button_pressed = saved_guilds[i]
		i += 1
	
	update_card(saved_guilds)


func save_card() -> void:
	saved_card["Art"] = art_path
	saved_card["Name"] = %NameField.text
	saved_card["Traits"] = %TraitsField.text
	saved_card["Type"] = %TypeOption.text
	saved_card["Power"] = %PowerNumber.value
	saved_card["Health"] = %HealthNumber.value
	saved_card["Abilities"] = %AbilitiesField.text
	saved_card["ArtXOffset"] = %XOffsetSlider.value
	saved_card["ArtYOffset"] = %YOffsetSlider.value
	saved_card["ArtScale"] = %ScaleSlider.value
	saved_card["X"] = %XCheckBox.button_pressed
	saved_card["Tribute"] = %CostNumber.value
	saved_card["FontSize"] = %FontSizeNumber.value
	saved_card["AutoFontSize"] = %AutoFontSize.button_pressed
	saved_card["NameWidth"] = %NameWidthNumber.value
	saved_card["Artist"] = %ArtistField.text
	
	var guilds : Array
	
	for child in %GuildContainer.get_children():
		if child.button_pressed == true:
			guilds.append(true)
		else:
			guilds.append(false)
	
	saved_card["Guilds"] = guilds


func _on_create_button_pressed() -> void:
	update_card()


func _on_save_button_pressed() -> void:
	%SaveFileDialog.popup_centered_clamped()


func _on_art_button_pressed() -> void:
	%ArtFileDialog.popup_centered_clamped()


func _on_art_file_dialog_file_selected(path: String) -> void:
	art_path = path
	art_file = ImageTexture.create_from_image(Image.load_from_file(path))


func _on_timer_timeout() -> void:
	update_text()
	update_card()


func _on_import_button_pressed() -> void:
	%ImportFileDialog.popup_centered_clamped()


func _on_export_button_pressed() -> void:
	%ExportFileDialog.popup_centered_clamped()


func _on_import_file_dialog_file_selected(path: String) -> void:
	saved_card = Global.parse_json(path)
	load_card()


func _on_export_file_dialog_dir_selected(dir: String) -> void:
	save_card()
	var file_name : String = %NameField.text.replace(" ","-").replace(",","").replace(".","").replace("!","").replace(":","").replace("?","")
	var path : String = dir + "/" + "tcrpg-card_" + file_name + "_" + saved_card["Type"] + ".json"
	Global.save_json(saved_card, path)


func _on_save_file_dialog_dir_selected(dir: String) -> void:
	await get_tree().create_timer(1).timeout
	%Screenshotter.TAKE_SCREENSHOT(%NameField.text, dir)
