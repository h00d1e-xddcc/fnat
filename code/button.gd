extends Node
class_name fnat_button

enum button_type {DEFAULT, INPUT, LABLE, CHECK, DROP, CAM, QUIT, TAB}

@export var button : button_type
@export var nbt : Dictionary = {"trans" = true, "hover" = true, "input" = false}
#region main
func _ready() -> void:
	if nbt.get("trans", false) : 
		arc.retranslate.connect(redraw)
		connect("visibility_changed", redraw)
		redraw()

	if nbt.get("hover", false) :
		connect("mouse_entered", oversize)
		connect("mouse_exited", desize)


func oversize() -> void:
	self.scale *= nbt.get("size", 1.2)

func desize() -> void:
	self.scale = Vector2.ONE

#endregion

func _pressed() -> void:
	match button :
		button_type.DEFAULT :
			match name :
				"ui_build" : $/root/menu.change_state("build")
				"ui_start" :
					SceneManager.change_scene("res://prefabs/maps/dinner.tscn")
					self.disabled = true
				"main" : $/root/menu.change_state("main")
				"ui_custom" : $/root/menu.change_state("custom")
				"ui_thx" :
					SceneManager.change_scene("res://prefabs/misc/thanks.tscn")
					self.disabled = true
		button_type.QUIT : get_tree().quit(1)
		button_type.TAB :
			match name :
				"main" :
					arc_console.get_node("panel/main").visible = true
					arc_console.get_node("panel/debug").visible = false
				"debug" :
					arc_console.get_node("panel/main").visible = false
					arc_console.get_node("panel/debug").visible = true

		button_type.CHECK : 
			if self.button_pressed : self.text = "1"
			else : self.text = "0"
			match name :
				"ui_vsync" :
					if self.text == "1" : 
						DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
						arc.save.nbt["vsync"] = true
					else : 
						DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
						arc.save.nbt["vsync"] = false
				"ui_fullscreen" : 
					if self.text == "1" : 
						get_window().mode = Window.MODE_FULLSCREEN
						arc.save.nbt["fullscreen"] = true
					else : 
						get_window().mode = Window.MODE_WINDOWED
						arc.save.nbt["fullscreen"] = false
				"ui_show_audio" : 
					if self.text == "1" : arc.save.nbt["show_audio"] = true
					else : arc.save.nbt["show_audio"] = false
			arc.settings_save()

func redraw() :
	match button :
		button_type.CHECK : 
			match name :
				"ui_vsync" :
					if arc.save.nbt.get("vsync", false) : input_set(tr(name), "1")
					else : input_set(tr(name), "0")
				"ui_fullscreen" :
					if arc.save.nbt.get("fullscreen", false) : input_set(tr(name), "1")
					else : input_set(tr(name), "0")
		button_type.DEFAULT, button_type.LABLE : self.text = tr(name)
		button_type.INPUT :
			$label.text = tr(name)
			match name :
				"ui_sound" : input_set(arc.save.nbt.get("sound", 1.0), 1.0)
				"ui_ambient" : input_set(arc.save.nbt.get("ambient", 1.0), 1.0)
		button_type.DROP :
			match name :
				"lange" :
					var drop : OptionButton = get_parent().get_node("lange")
					drop.clear()
					drop.add_item(tr("l_english"), 0)
					drop.add_item(tr("l_russian"), 1)
					drop.add_item(tr("l_engliw"), 2)
					drop.add_item(tr("l_wussian"), 3)
#region input
func input_set(text = "", placeholder = "") :
	match button :
		button_type.INPUT :
			self.placeholder_text = str(placeholder)
			self.text = str(text)
		button_type.CHECK :
			$label.text = text
			self.text = placeholder

func _on_reset_pressed() -> void:
	match name :
		"ui_sound" : 
			input_set(1.0, 1.0)
			arc.save.nbt.set("sound", 1.0)
			arc.settings_save()
			arc_event.play_sfx({"path" = "user/teto", "type" = ""})
		"ui_ambient" : 
			input_set(1.0, 1.0)
			arc.save.nbt.set("ambient", 1.0)
			arc.settings_save()

func _on_text_submitted(new_text: String) -> void:
	#if nbt.get("input", false) :
		#Input.action
	match name :
		"ui_sound" : 
			var value : float = float(new_text)
			self.text = str(value)
			arc.save.nbt.set("sound", value)
			arc.settings_save()
			arc_event.play_sfx({"path" = "user/teto", "type" = ""})
		"ui_ambient" : 
			var value : float = float(new_text)
			self.text = str(value)
			arc.save.nbt.set("ambient", value)
			arc.settings_save()
			$/root/menu/ambient.volume_db = 10 * arc.save.nbt["ambient"]

func item_selected(index: int) :
	var to_lange : String
	match index :
		3 : to_lange = "wussian"
		2 : to_lange = "engliw"
		1 : to_lange = "russian"
		0, _ : to_lange = "english"
	TranslationServer.set_locale(to_lange)
	arc.save.nbt.set("lange", to_lange)
	arc.settings_save()
	arc.emit_signal("retranslate")
	var drop : OptionButton = get_parent().get_node("lange")
	drop.selected = index
	
#endregion
