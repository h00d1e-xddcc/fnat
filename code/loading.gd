extends Control

enum load_type {jumping, picture, tscn, video, thanks}

@export var type : load_type
@export var nbt : Dictionary
@export var panel : Control

func _ready() -> void:
	if arc.save == null : 
		if FileAccess.file_exists("user://fnat.tres") :
			arc.settings_load()
		else : arc.settings_create()
		#if true : 
			#start()
			#return
		SceneManager.change_scene("res://prefabs/menu.tscn")
	else : start()

func start() -> void:
	match type :
		load_type.jumping :
			var fatass = $back/fattass
			fatass.visible = true
			$animation_player.play("jump")
		load_type.thanks :
			match arc.save.nbt.get("lange", "") :
				"wussian" :
					$ambient.volume_db = 10 * arc.save.nbt["ambient"]
					$ambient.stream = preload("res://audio/ambient/long/domofon.ogg")
					arc_event.toast_new("домофон фнаф мешап", "pcheloq (feat. моргенштерн)", preload("res://pics/authors/domofon.webp"), {"is_sound" = false, "background" = false, "time" = 10})
					#arc_event.popup(preload("res://pics/authors/domofon.webp"), "morgenshern", "домофон фнаф мешап", false, 10, false)
				"engliw" :
					$ambient.volume_db = 10 * arc.save.nbt["ambient"]
					$ambient.stream = preload("res://audio/ambient/long/freddy.ogg")
					arc_event.toast_new("Freddy x Josh Hutcherson", "SuperKek", preload("res://pics/authors/fnaf.webp"), {"is_sound" = false, "background" = false, "time" = 10})
					#arc_event.popup(preload("res://pics/authors/fnaf.webp"), "SuperKek", "Freddy Fazbear x Josh Hutcherson", false, 10, false)
				"russian", "englush", _ :
					$ambient.volume_db = 10 * arc.save.nbt["ambient"]
					arc_event.toast_new("Music Box", "MOMODORA OST", preload("res://pics/authors/momodora.webp"), {"is_sound" = false, "background" = false, "time" = 10})
					#arc_event.popup(preload("res://pics/authors/momodora.webp"), "Music Box", "MOMODORA OST", false, 10, false)
			$ambient.play()

func _process(delta: float) -> void:
	match type :
		load_type.thanks :
			panel.position.y = lerp(panel.position.y, panel.position.y - 10, delta * 1.5)
			if Input.is_action_just_pressed("cancel") : 
				SceneManager.change_scene("res://prefabs/menu.tscn")
				$ambient.stop()
				arc_event.toast_remove_all()
			#panel.position.y -= smoothstep(panel.position.y, panel.position.y - 1000, 1)

func play_sfx() :
	arc_event.play_sfx({"path" = "user/ui_step" + str(randi_range(0,2)), "format" = ".wav", "sound" = 30})
