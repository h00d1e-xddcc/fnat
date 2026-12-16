extends Node3D

@export_group("nodes")
@export var user : fnat_user
@export var fan : fnat_static
@export var spotlight : fnat_static
@export var guard : fnat_guard
@export var world : WorldEnvironment
@export var screen : fnat_screen
#@export var kompukter : fnat_kompukter
@export_group("misc")
@export var usage : float = 1.75
@export var time : float
@export var batary : float = 57.9
@export var lang : fnat_lange
@export var diff : Array[int] = [0,0,0,0,0,0,0,0,0]
@export var rand_event : bool
@export var rand_pg : bool
@export var rand_ult : bool
@export var diff_static : bool
@export var fatass : Node3D
@export var is_can_pause : bool = true
@export var night : fnat_night
@export var save : fnat_save
@export var deads : int
@export var loss : bool = false
@export var iddqd : bool
@export var is_can_add_power : bool = true
@export var nbt : Dictionary = {"ver" = "fnat v26.13.0",}


signal retranslate
signal out_of_power
signal second_pass


func loadout(type : int = 0) -> void:
	match type :
		0 :
			user = get_node("/root/main/office/user")
			world = get_node("/root/main/world")
			screen = get_node("/root/main/office/screen")

			if save.nbt.get("debut", false):
				world.environment.background_color = Color.WHITE
			else :
				world.environment.background_color = Color.BLACK

			second_pass.connect(pass_time)
			if arc.user.state != arc.user.action.minigame :
				lang.retranslate_screen()
				out_of_power.connect(run_out_power)
				arc_event.connect_all()
				fatass = get_node("/root/main/office/decor/fatass")

				arc.screen.hour = 0
			loss = false
			arc.time = 0

			while loss == false :
				await get_tree().create_timer(1).timeout
				emit_signal("second_pass")

func deloadout() :
	arc_event.connect_all()
	user = null
	world = null
	screen = null
	
	out_of_power.disconnect(run_out_power)
	second_pass.disconnect(pass_time)

func pass_time() :
	if time > 999 : return
	else :time += 1

	if arc.user.state == arc.user.action.minigame :
		if time >= 999 :
			second_pass.disconnect(pass_time)
			arc.user.process_mode = Node.PROCESS_MODE_DISABLED
			await get_tree().create_timer(.257).timeout
			arc.loss = true
			SceneManager.change_scene("res://prefabs/misc/the_end.tscn", {"pattern" : "curtians"} )
	else :
		if time >= 480 : 
			second_pass.disconnect(pass_time)
			for i in arc.user.anims.size() :
				arc.user.anims[i].ai_lvl = 0
			arc.user.process_mode = Node.PROCESS_MODE_DISABLED
			await get_tree().create_timer(.257).timeout
			arc.loss = true
			SceneManager.set_title("")
			if arc.night.true_night : 
				arc.save.night += 1
				arc.save_settings()
			SceneManager.change_scene("res://prefabs/misc/the_end.tscn", {"pattern" : "curtians"} )
	match arc.user.state :
		arc.user.action.minigame : pass
		_ :
			arc.screen.update_text()
			if batary <= 0 : emit_signal("out_of_power")
			else : batary -= 1 * usage * .08
			if arc.save.one and randf_range(1,1000) == 1000 : arc_event.one_to_ten(randi_range(0,7))

func button_delay(button : Button, waiting : float) :
	var old_string = button.text
	var icon = button.icon
	button.icon = null
	button.disabled = true
	button.text = "."
	await get_tree().create_timer(waiting).timeout
	button.text = ".."
	await get_tree().create_timer(waiting).timeout
	button.text = "..."
	await get_tree().create_timer(waiting).timeout
	button.text = old_string
	button.icon = icon
	button.disabled = false
	if arc.user.spot_light.visible == true : arc_event.play_sfx({"path" = "user/math_correct", "volume" = 3})

func start_night(night_to_paste : fnat_night) :
	if night_to_paste == null : return
	arc.night = night_to_paste

	rand_event = night.is_can_random_event
	rand_pg = night.is_can_be_more_difficult
	rand_ult = night.is_can_be_ultimate_difficult
	diff_static = night.is_static_diffucult

	arc.batary = night.start_power
	arc.usage = night.start_usage
	arc.time = night.start_time

	for i in arc.diff.size() :
		arc.user.anims[i].ai_lvl = night.diff[i]

func start_custom_night() :
	for i in arc.diff.size() :
		arc.user.anims[i].ai_lvl = arc.diff[i]

func pause() :
	match get_tree().paused :
		false :
			if is_can_pause == true :
				is_can_pause = false
				Engine.time_scale = 0
				get_tree().paused = true
				arc_event.play_sfx({"type" = "2d", "path" = "user/pause"})
				#arc.user.audios["pause"].playing = true
				get_node("/root/dinner/guard/triggers/vhs").visible = true
			else : arc_event.play_sfx({"type" = "2d", "path" = "user/pause_error"})
		true :
			Engine.time_scale = 1
			get_tree().paused = false
			#arc.user.audios["pause"].playing = false
			arc_event.play_sfx({"path" = "user/pause_un"})
			get_node("/root/dinner/guard/triggers/vhs").visible = false
			await get_tree().create_timer(3.1).timeout
			is_can_pause = true
		_ :
			print("ляяя, надо сделать, чтобы bool имел третье свойство, maybe, вот смеха будет XD")
	#user.source["pause"].volume_db = arc.save.volume - 5

func run_out_power() :
	out_of_power.disconnect(run_out_power)
	if arc.user.spot_light.visible :
		arc.user.source["fan"].stream_paused = true
		arc.user.source["spot"].stream_paused = true
		arc.user.source["amb"].stream_paused = true
		arc.screen.ad_source.stream_paused = true
		arc.user.source["whitout"].stream_paused = false
		arc.screen.mute_channel()
		arc.user.spot_light.visible = false
		arc.screen.visible = false
		arc.usage -= 1.75
	arc_event.play_sfx({"type" = "2d", "path" = "user/power_down", "volume" = -7})

func run_back_power() :
	out_of_power.connect(run_out_power)

func room_check(anim_id : int, room : String) -> bool :
	match anim_id :
		-1 :
			for i in user.anims.size() :
				if user.anims[i].current_point.name == room : return true
		_ :
			if user.anims[anim_id].current_point.name == room : return true
	return false

func change_da_note(value : int = -1, size : int = 18) :
	var note : Label3D = get_node("/root/main/office/decor/fnat_note/label_3d")
	var splash = preload("res://resources/local/splash.tres")
	if value == -1 : note.text = splash.dictionary.values().pick_random()
	else : note.text = str(splash.dictionary.values().get(value))
	print(note.text)
	note.text = note.text.replace("\\n", "\n")
	note.font_size = size
	DisplayServer.window_set_title(note.text)

func rand() -> int :
	return randi_range(0,100)

#region settings
func settings_load() -> bool : 
	if FileAccess.file_exists("user://fnat.tres") : 
		arc.save = ResourceLoader.load("user://fnat.tres") as fnat_save
		if arc.save.nbt.get("fullscreen", false) : get_window().mode = Window.MODE_FULLSCREEN
		if arc.save.nbt.get("vsync", false) : DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
		else : DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		return true
	return false

func settings_create() :
	arc.save = fnat_save.new()

func settings_save() :
	ResourceSaver.save(save, "user://fnat.tres")
#endregion

func warning_push() -> void:
	arc_event.popup(preload("res://pics/entity/b5.svg"), tr("ui_warning"), tr("ui_case") + tr("ui_case_uk"), true)
	push_warning("someting did wrong")

func error_push(desc : String, title: String = "unknow") -> void:
	arc_event.popup(preload("res://pics/entity/b7.svg"), title, desc, true)
	push_warning(tr("ui_error") + " > " + desc + " ; " + title)
