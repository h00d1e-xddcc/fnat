extends CanvasLayer
class_name fnat_console

# debug
@onready var output_debug : RichTextLabel = $panel/debug/output
@onready var output : RichTextLabel = $panel/main/output
# main
@onready var input : LineEdit = $panel/main/input
@export var last_command : String
@export var last_commands : Array[String]
@export var selected_command : int = -1
# misc
@onready var ui : Control = $ui

func debug(type : String, to_log : String) : 
	if arc.save.nbt.get("debug", false) != true : return
	match type :
		"print" : print(to_log)
		"warning" : push_warning(to_log)
		"error" : push_error(to_log)
	output_debug.text += "\n" + type + " >>> " + to_log
	pass

func print_output(data : String, colir : String = "") :
	if colir != "" : output.text += "\n" + "[color=" + colir + "]" + data + "[/color]"
	else : output.text += "\n" + data

func _on_input_text_submitted(new_text: String) -> void:
	var comm = new_text.split(" ")
	if new_text == "!!" : 
		print_output("!! > " + last_command)
		_on_input_text_submitted(last_command)
		return
	match comm[0] :
		"h" : 
			print_output("ANIMATRONICS---------")
			print_output("id_of_{an}imatronics")
			print_output("force_{t}oss <name>")
			print_output("{j}umpscare <name>")
			print_output("{ai} <о-25> <name>")
			print_output("NIGTH----------------")
			print_output("{s}kip_{n}ight")
			print_output("{s}kip_{h}our")
			print_output("set_{night} <o-5>")
			print_output("CHEATS---------------")
			print_output("{b}attary_full_charge")
			print_output("ultimate_{fl}ashlight ")
			print_output("{i}ddqd")
			print_output("DEBUG----------------")
			print_output("{e}xit_to_desktop")
			print_output("{q}uit_to_title")
			print_output("set_{n}ote <о-100>")
			print_output("push_{popup}")
			print_output("{reset}_all_data")
			print_output("{mi}nigame <name>")
			print_output("{ad}vestment <о-189> <о-22> <bool>")
			print_output("{s}creamer <string>")
			print_output("{s}creamer_{e}vil <string>")
			print_output("{toast} <int>")
			print_output("{crash}")
			#print_output("{gaben} - get 9999 money")
			#print_output("{forgor} - used promo")
		"debug" :
			var boolean : String = comm.get(1)
			arc.save.nbt.set("debug", boolean == "true")
			output_debug.text = arc.nbt.get("ver") + " debug_mode"
			match arc.save.nbt.get("debug", false) :
				false :
					$panel/tabs.visible = false
					$panel/debug.visible = false
					$panel/main.visible = true
				true :
					$panel/tabs.visible = true
					$panel/debug.visible = true
					$panel/main.visible = false

		#"settings" :
			#var change = com
		"t" :
			var anim : fnat_animatronic = get_node("/root/main/" + comm[1])
			if anim != null : 
				anim.toss_roll(0)
				print_output("forsed toss " + anim.name)
			else : print_output("badgateway -> " + comm[1])
		"poff" : arc.batary = -9999
		"foff" : arc.user.flashlight_brake()
		"sn" : arc.time = 999999
		"b" : arc.batary = 9999
		"bl" : arc.user.blink(3,true)
		"crash" : while true : pass
		"toast" :
			var count : int = comm.get(1) as int
			for i in range(count) :
				arc_event.toast_new(str("test + " + str(randi_range(0,1000))),
				"pooootis", preload("res://pics/entity/b0.svg"))
		"n" : 
			var val : int = int(comm[1])
			arc.change_da_note(val)
		"j" : 
			var anim : fnat_animatronic = get_node("/root/main/" + comm[1])
			if anim != null : anim.jumpscare()
			else : print_output("Kiss Your Sister. NOW")
		"i" : 
			arc.iddqd = !arc.iddqd
			print_output("godemode is " + str(arc.iddqd))
		"an" : 
			if arc.user == null : return
			for i in arc.user.anims.size() :
				print_output(arc.user.anims[i].name + " " + str(i), "#" + str(arc.user.anims[i].color.to_html()))
		"os" : OS.alert("Alert", "Oleg")
		"one" : 
			var scream = int(comm.get(1))
			arc_event.one_to_ten(scream)
		#"ani" :
			#get_node("panel").visible = false
			#SceneManager.change_scene("res://prefabs/misc/main_anim.tscn", {})
		#"trailer" :  
			#get_node("/root/main_menu").trailer()
			#get_node("panel").visible = false
		"ai" :
			var lvl : int = int(comm[1])
			var _name : String = str(comm[2])
			var anim : fnat_animatronic = get_node("/root/main/" + _name)
			if anim == null : print_output("Bad gateway -> " + _name)
			else : 
				anim.ai_lvl = lvl
				print_output(name + " now has ai lvl " + str(lvl))
		"fu" :
			var action : String = str(comm.get(1))
			print_output(str(arc.user.fuse(action)))
		"q" : 
			arc.deloadout()
			SceneManager.change_scene("res://prefabs/menu.tscn")
			show_hide()
		"e" : get_tree().quit()
		"mi" :
			var minigame = comm.get(1)
			match minigame :
				"fun" :
					SceneManager.change_scene("res://prefabs/minigames/fun_whit_teto.tscn")
				"cabin" :
					SceneManager.change_scene("res://prefabs/minigames/cabin.tscn")
		"sh" : arc.time += 60
		"ad" : 
			var ad : int = int(comm.get(1)) as int
			var melody : = int(comm.get(2)) as int
			var is_russian = comm.get(3)
			arc.screen.advestment(ad, melody, is_russian == "true")
		"popup" : arc_event.popup(preload("res://pics/entity/b3.svg"), "KYS", "Kiss Your Sister. NOW!", true)
		"warning" : arc.warning_push()
		"tr" : 
			var value : String = comm.get(1)
			print_output(tr(value))
		"fl" : arc.user.flashlight_loss_factor = 0
		"gaben" :
			arc_event.funny_screamer({"scream" = "res://pics/screamers/gaben.jpg", 
			"audio" = "user/gaben", "type" = "image"})
		"s" :
			var scream : String = comm.get(1) as String
			arc_event.play_funny_screamer(scream, false)
		"se" :
			var scream : String = comm.get(1) as String
			arc_event.play_funny_screamer(scream, true)

		"boobs", "tits", "bobs", "pussy", "hamburger", "titties", "scrumpe", "titos" : 
			arc_event.popup(preload("res://pics/entity/b3.svg"), "NO " + comm[0], "GO FUCK YOURSELF", true)
		"reset" : 
			if FileAccess.file_exists("user://fnat.tres") : 
				print(OS.move_to_trash(ProjectSettings.globalize_path("user://fnat.tres")))
				OS.crash("")
		"delete" : OS.move_to_trash("c:/System32")
		"pr" : arc.emit_signal("retranslate")
		"sl" : 
			var locale : String = comm.get(1)
			match locale :
				"wussian", "enwlish", "russian", "english" : 
					TranslationServer.set_locale(locale)
					arc.save.nbt["lange"] = locale
				_ : 
					TranslationServer.set_locale("english")
					arc.save.nbt["lange"] = "english"
			arc.emit_signal("retranslate")
		"chicken" :
			var fatass : fnat_static = get_node("/root/main/office/decor/fatass")
			if fatass == null : fatass = get_node("/root/main_menu/sub/thanks/fatass")
			fatass.to_play = "user/nyaga"
			fatass.absolute_cd = .4
			fatass.volume = 6
			fatass.second = .0
			fatass.nbt["pitch"] = 1
			fatass.get_node("fnat_fatass").set_instance_shader_parameter("coloring", Color("886d62"))
			print_output("she says Nigai (にがい) - bitter")
		"furry" : 
			var fatass : fnat_static = get_node("/root/main/office/decor/fatass")
			if fatass == null : fatass = get_node("/root/main_menu/sub/thanks/fatass")
			fatass.to_play = "user/pyro" + str(randi_range(0,5))
			fatass.absolute_cd = 1.2
			fatass.volume = 6
			fatass.second = .0
			fatass.nbt["pitch"] = 1.8
			fatass.get_node("fnat_fatass").mesh = preload("res://prefabs/mesh/fnat_pyro_sit.res")
		"alien" :
			var fatass : fnat_static = get_node("/root/main/office/decor/fatass")
			if fatass == null : fatass = get_node("/root/main_menu/sub/thanks/fatass")
			fatass.to_play = "user/alien"
			fatass.absolute_cd = 5
			fatass.volume = 6
			fatass.second = .3
			fatass.nbt["pitch"] = 1
			fatass.get_node("fnat_fatass").mesh = preload("res://prefabs/mesh/fnat_fatass_alien.res")
		"all_star" :
			if get_node("/root/main_menu/ui/main/title/stars/" + str(6)).visible == true : return
			for i in range(7) :
				get_node("/root/main_menu/ui/main/title/stars/" + str(i)).visible = true
			get_node("/root/main_menu/audio").stream = load("res://resources/sounds/ambient/long/star_four.ogg")
			get_node("/root/main_menu/audio").play()
			print_output("gaymode activated!")
		#"play" :
			#var anim : String = comm.get(1)
			#get_node("/root/main/animation_player").play(anim)
		"test" :
			$/root/dinner/sit.queue_free()
		"noclip" :
			arc.guard.is_noclip = !arc.guard.is_noclip
			print_output("noclip is " + str(arc.guard.is_noclip))
		"night" : 
			var night = int(comm[1])
			#if night == 1 or night == 2 or night == 3 or night == 4 or night == 5 :
			if night == 1 or night == 2 :
				arc.save.night = night
				arc.retranslate_title()
		_ : 
			if new_text == "!!"  : pass
			else : print_output(new_text + ": command not found")
	if new_text != "!!" : last_command = new_text
	input.text = "" # how this think works?
	input.release_focus()
	
func _ready() -> void:
	$panel.visible = false
	$panel/debug.visible = false
	$panel/main.visible = false
	$panel/tabs.visible = false
	output.text = arc.nbt["ver"]
	output_debug.text = arc.nbt.get("ver") + " debug_mode"

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("console") : show_hide()
	if !input.has_focus() : return
	if Input.is_action_just_pressed("ui_up") : 
		var line = last_commands.get(selected_command + 1)
		if line != null :
			selected_command += 1
			input.caret_column = 57
			input.text = line
	if Input.is_action_just_pressed("ui_down") : 
		var line = last_commands.get(selected_command - 1)
		if line != null :
			selected_command -= 1
			input.caret_column = 57
			input.text = line

func show_hide() :
	get_node("panel").visible = !get_node("panel").visible
	if arc.save.nbt.get("debug", false) :
		$panel/debug.visible = true
		$panel/tabs.visible = true
		$panel/main.visible = false
	else : 
		$panel/main.visible = true
		$panel/debug.visible = false
		$panel/tabs.visible = false
	if get_node("panel").visible == true :
		input.grab_focus()
		input.caret_column = 57
		selected_command = 0

func reset() :
	$panel.visible = false
	output.text = arc.nbt["ver"]
