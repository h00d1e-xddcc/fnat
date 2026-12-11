extends Node

@export var teto : bool = true
signal _noise_in_office
signal _passed_hour
signal _passed_half_night
signal _last_hour

signal _raining
signal _earth_shaking
signal _electro_sphere

func connect_all():
	if _passed_hour.is_connected(hour_passed) : return
	_passed_hour.connect(hour_passed)
	_passed_half_night.connect(half_night)
	_last_hour.connect(last_hour)

func dissconect_all():
	_passed_hour.disconnect(hour_passed)
	_passed_half_night.disconnect(half_night)
	_last_hour.disconnect(last_hour)
#region sounds
func play_sfx(d : Dictionary = {"path" = "", "type" = "3d","sound" = 0, "delay" = 0.0, "max_distance" = 0, "second" = 0, "random" = false, "vector" = Vector2.ZERO, "position" = Vector3.ZERO, "format" = ".ogg", "pitch" = 1, "random_pitch" = true,}) -> float :
	var flags : Dictionary = {"path" = d.get("path", ""), "sound" = d.get("sound", 0), "delay" = d.get("delay", 0.0), "random" = d.get("random", false), "type" = d.get("type", "2d"), "second" = d.get("second", 0), "vector" = d.get("vector", Vector2.ZERO), "position" = d.get("position", Vector3.ZERO), "format" = d.get("format", ".ogg"), "pitch" = d.get("pitch", 1), "random_pitch" = d.get("random_pitch", true) }
	var source
	if flags.get("path") == "" : return -1
	#print("now play -> "+ flags["path"])
	var stream : AudioStream = load("res://audio/" + flags.get("path") + flags.get("format"))
	if stream == null : 
		arc.error_push(flags.get("path", "null_path"), "audio err")
		return 0
		#stream = preload("res://audio/user/alarm.ogg")
	match flags["type"] :
		"3d" : 
			source = AudioStreamPlayer3D.new()
			get_tree().root.add_child(source)
			source.max_distance = flags.get("max_distance", 0)
			source.global_position = flags["position"]
			source.attenuation_filter_db = -24
			#sfx.unit_size = 1
			source.attenuation_filter_cutoff_hz = 4000

		"2d" : 
			source = AudioStreamPlayer2D.new()
			get_tree().root.add_child(source)
			source.global_position = flags["vector"]
		_ : 
			source = AudioStreamPlayer.new()
			get_tree().root.add_child(source)

	source.pitch_scale = flags["pitch"]
	source.volume_db = flags.get("sound", 0)
	source.volume_db += (source.volume_db + 10)  * arc.save.nbt.get("sound", 0)
	source.stream = stream
	source.name = flags["path"]
	source.finished.connect(func() : source.queue_free())
	
	if flags["random_pitch"] == true : source.pitch_scale = randf_range(0.9,1.1)
	if flags["random"] == true : source.play(randf_range(0, stream.get_length()))
	if flags.get("delay") > 0 : await get_tree().create_timer(flags["delay"]).timeout
	else : source.play(flags["second"])
	return stream.get_length()

func play_some_event(event : String) :
	if arc.loss == true : return
	var path : String
	var sound : int
	match event :
		#"long" :
		"start" :
			var roll = randi_range(0,13)
			var amplify_vol = randi_range(-7,7)
			match roll :
				0 : 
					path = "ambient/short/dog" 
					sound = -15
				1 : 
					path = "ambient/short/impact" 
					sound = -18
				2 : 
					path = "ambient/short/horn" 
					sound = -12
				3 :
					path = "ambient/short/vent_tap" 
					sound = -17
				4 :
					path = "ambient/short/punch" 
					sound = -19
				5 :
					path = "ambient/long/roof_walk" 
					sound = -15
				6 :
					path = "ambient/short/siren" 
					sound = -18
				7 :
					path = "ambient/short/fall_pot" 
					sound = -20
				8 :
					path = "ambient/short/fall_armature" 
					sound = -20
				9 :
					path = "ambient/short/pipes" 
					sound = -15
				10 :
					path = "ambient/short/fire_alarm" 
					sound = -20
				_: arc.user.blink(randf_range(0.15, 2.56))
			sound += amplify_vol

		"mental":
			var roll = randi_range(0,6)
			sound = randi_range(-20, -6)
			match roll :
				0 : path = "anim/nchimera/sanity" + str(randi_range(0,2))
				1 : path = "ambient/short/deerclops" + str(randi_range(0,2))
				2 : path = "ambient/short/laugh"
				3 : path = "anim/nchimera/" + str(randi_range(0,3))
				4 : path = "anim/" + arc.user.anims[randi_range(0,3)].name + "/moved"
				5 : path = "anim/it/breath" + str(randi_range(-7,0))

	play_sfx({"path" = path, "sound" = sound})

func play_random():
	if arc.loss : return
	while true :
		if arc.loss == true : break
		await get_tree().create_timer(randi_range(20, 50)).timeout
		if arc.loss == true : break
		play_some_event("start")
		if randi_range(0,100) > 85 : 
			await get_tree().create_timer(5,15).timeout
			play_some_event("start")
#endregion

#region screamer
#scream = path, audio = path; "volume = int; type = image || gif; pitch = float; color = Color, second = float, time = float; @xd
func funny_screamer(flags : Dictionary = {"scream" = "none", "audio" = "none", "volume" = 0, "type" = "image", "pitch" = 1.0, "color" = Color.WHITE, "second" = 0.0, "time" = .3}) :
	var node
	match flags.get("type", "") :
		"image" : 
			node = TextureRect.new()
			arc_console.ui.add_child(node)
			node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			#node.stretch_mode = TextureRect.STRETCH_SCALE
			node.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			node.texture = load(flags.get("scream"))
			node.self_modulate = flags.get("color", Color.WHITE)
		"gif" :
			node = GIFPlayer.new()
			arc_console.add_child(node)
			node.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			node.gif = load(flags.get("scream"))
			node.self_modulate = flags.get("color", Color.WHITE)
			node.play()
	if flags.get("evil", false) : 
		node.self_modulate = Color.RED
		flags.set("pitch", .7)
	play_sfx({"path" = flags.get("audio"), "pitch" = flags.get("pitch", 1), 
	"type" = "_", "second" = flags.get("second", 0.0), "random_pitch" = !flags.get("evil",false)})
	await get_tree().create_timer(flags.get("time", 1)).timeout
	node.queue_free()

func play_funny_screamer(scream : String, is_bad : bool) :
	match scream :
		"gaben" :
			funny_screamer({"scream" = "res://pics/screamers/gaben.jpg", 
			"audio" = "user/gaben", "type" = "image", "evil" = is_bad})
		"skibidi" : 
			funny_screamer({"scream" = "res://pics/screamers/skibidi.gif", 
			"audio" = "user/skibidi", "type" = "gif", "time" = 13, "evil" = is_bad})
		"mge" :
			funny_screamer({"scream" = "res://pics/screamers/mge.jpg", 
			"audio" = "user/mge", "type" = "image", "time" = 1, "evil" = is_bad})
		"baldi" :
			funny_screamer({"scream" = "res://pics/screamers/baldi.png", 
			"audio" = "user/baldi", "type" = "image", "time" = 2, "evil" = is_bad})
		"chicken" :
			funny_screamer({"scream" = "res://pics/screamers/chicken.jpg", 
			"audio" = "user/chicken", "type" = "image", "time" = 2, "second" = .6
			, "evil" = is_bad})
		"bad" : 
			funny_screamer({"scream" = "res://pics/screamers/bad.jpg", 
			"audio" = "user/bad", "type" = "image", "time" = 2, "evil" = is_bad})
			#gif.gif = GIFTexture.load_from_file("res://audio/ambient/long/1t10/chicka.gif")
			#to_play = "anim/noise/scream"
		#5 :
			#gif.gif = GIFTexture.load_from_file("res://audio/ambient/long/1t10/bon.gif")
			#to_play = "anim/noise/scream"
		#6:
			#gif.gif = GIFTexture.load_from_file("res://audio/ambient/long/1t10/foxy.gif")
			#to_play = "anim/noise/scream"
		#7 :
			#gif.gif = GIFTexture.load_from_file("res://audio/ambient/long/1t10/mar.gif")
			#to_play = "anim/noise/scream"
	#turn_off_one_to_ten(await arc_event.play_sfx({"path" = to_play, "sound" = 5, "sec" = sec}))
	#if value > 3 : 
		#gif.visible = true
		#gif.play()
	#else : image.visible = true
#endregion

#region time
func step_hour() :
	if arc.loss : return
	while true :
		if arc.loss == true : break
		await get_tree().create_timer(60).timeout
		if arc.loss == true : break
		emit_signal("_passed_hour")

func set_up_ambient() :
	if arc.loss : return
	var hiest_diff : int
	arc.user.source["fan"].volume_db = arc.save.volume - 20
	arc.user.source["spot"].volume_db = arc.save.volume - 5

	#for i in arc.night.diff.size() :
		#if arc.night.diff[i] > i : hiest_diff = arc.night.diff[i]
	if hiest_diff > 1 : 
		arc.user.source["amb"].stream = preload("res://audio/ambient/long/start/0.ogg")
		arc.user.source["whitout"].stream = preload("res://audio/ambient/long/whitout/1.ogg")
	if hiest_diff > 10 : 
		arc.user.source["amb"].stream = preload("res://audio/ambient/long/start/1.ogg")
		arc.user.source["whitout"].stream = preload("res://audio/ambient/long/whitout/4.ogg")
	if hiest_diff > 19 : 
		arc.user.source["amb"].stream = preload("res://audio/ambient/long/start/2.ogg")
		arc.user.source["whitout"].stream = preload("res://audio/ambient/long/whitout/4.ogg")

	arc.user.source["amb"].volume_db = arc.save.volume
	arc.user.source["amb"].play(randi_range(0,7))
	arc.user.source["whitout"].play(randi_range(0,7))
	arc.user.source["whitout"].volume_db = arc.save.volume - 10
	arc.user.source["whitout"].stream_paused = true
	arc.user.source["fan"].play()
	arc.user.source["spot"].play()
	arc.user.source["call"].volume_db = arc.save.volume

func hour_passed() :
	if arc.loss  : return
	var roll = randi_range(0, 100)
	if roll > 90 : free_bear()
	match arc.screen.hour :
		4 : emit_signal("_passed_half_night")
		7 : emit_signal("_last_hour")

func half_night() :
	arc_event.play_sfx({"path" = "anim/nerd/rage" + str(randi_range(0, 4)), "sound" = -10})

func last_hour() :
	var hiest_diff : int
	for i in arc.night.diff.size() :
		if arc.night.diff[i] > i : hiest_diff = arc.night.diff[i]
	print(hiest_diff)
	if hiest_diff > 16 :
		if arc.user.spot_light.visible == true :
			arc.user.source["amb"].stream = preload("res://audio/ambient/long/last_hour.ogg")
			arc.user.source["amb"].play()
		else : arc.user.source["amb"].stream = preload("res://audio/ambient/long/last_hour.ogg")
	if arc.night.diff[4] > 10 : free_bear()
#endregion

#region unitilities
func rotate_kitchen_door() :
	var door = get_node("/root/main/estab/door4/door")
	door.rotation = Quaternion.from_euler(Vector3(0,90,0))

func rand_temp_disable() :
	var roll = randi_range(0,4)
	var ai = arc.user.anims[roll].ai_lvl
	arc.user.anims[roll].ai_lvl = -1
	await get_tree().create_timer(60).timeout
	arc.user.anims[roll].ai_lvl = ai

func free_bear() : 
	if get_node("/root/main/bear").is_lock == true and arc.night.diff[4] < 10 : return
	var door = get_node("/root/main/estab/door4/door")
	door.rotation_degrees = Vector3(90,90,0)
	door.position = Vector3(0.463, 0, -.4)
	arc_event.play_sfx({"path" = "anim/door_brake", "sound" = -3})
	get_node("/root/main/bear").is_lock = false
	get_node("/root/main/bear").move()

@export_group("toast") 
@export var toast_active: Array[Control] = []
@export var toast_queue: Array[Dictionary] = []
@export var toast_maximum : int = 7
@export var toast_prefab = preload("res://prefabs/ui/toast.tscn")

#create new toast
func toast_new(title: String, description: String, texture: Texture2D, 
flags = {"background" = true, "background_color" = Color.WHITE, "is_sound" = true,
"sound" = "user/popup", "format" = ".ogg", "time" = 7.0, "height" = 80, "width" = 270}) :
	toast_queue.append({
		"title" = title, "description" = description,"texture" = texture, "background" = true,
		"is_sound" = flags.get("is_sound", true), "sound" = flags.get("path","user/popup"),
		"time" = flags.get("time",7), "height" = flags.get("height",80),
		 "width" = flags.get("width",270),})
	toast_process_queue()

func toast_process_queue():
	while toast_active.size() < toast_maximum and !toast_queue.is_empty():
		var data = toast_queue.pop_front()
		var toast = toast_prefab.instantiate()
		arc_console.ui.add_child(toast)

		#deploying
		toast.size = Vector2(data.get("width", 270),data.get("height", 80))
		toast.get_node("title").text = data.get("title", "")
		toast.get_node("description").text = data.get("description", "")
		toast.get_node("texture").texture = data.get("texture", "")
		toast.get_node("background").visible = data.get("background", true)
		toast.get_node("background").color = data.get("color", Color.WHITE)

		toast_active.append(toast)
		toast.position = Vector2(arc_console.ui.size.x - data.get("width", 270),
		0 - data.get("height", 80) - data.get("offset", 30))

		if data.get("is_sound", true) : arc_event.play_sfx({"path" = "user/popup", "type" = "_", "sound" = 5})
		toast_enter(toast)
		toast_show(toast, data.get("time", 7))

func toast_show(toast: Control, time : float) :
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(toast, "position:y",
		toast_get_y(toast_active.find(toast)), 
		0.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	await get_tree().create_timer(time).timeout

	if is_instance_valid(toast) : toast_remove(toast)

func toast_remove(toast: Control) :
	if not toast_active.has(toast) : return
	toast_active.erase(toast)

	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(toast, "position:y", toast.position.y - 100,
	0.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)

	toast_enter()
	await tween.finished
	if is_instance_valid(toast) : toast.queue_free()
	toast_process_queue()

func toast_remove_all() :
	toast_queue.clear()
	for toast in toast_active:
		if is_instance_valid(toast):
			toast.queue_free()
	toast_active.clear()

func toast_enter(toast_except : Control = null) :
	for i in range(toast_active.size()):
		var toast = toast_active[i]
		if toast == toast_except:
			continue

		var target_position = Vector2(toast_get_x(), toast_get_y(i))
		var tween = create_tween()
		tween.set_trans(Tween.TRANS_CUBIC)
		tween.set_ease(Tween.EASE_OUT)
		tween.tween_property(toast, "position", target_position, 0.3)

func toast_get_y(index: int) -> float :
	return index * (80)

func toast_get_x() -> float :
	return arc_console.ui.size.x - 270

#toast_legacy
func popup(texture : Texture, title : String, descr : String, background : bool = false, time : int = 7, sound : bool = true) :
	var _popup = preload("res://prefabs/ui/popup.tscn").instantiate()
	_popup.get_node("image").texture = texture
	_popup.get_node("background").visible = background
	_popup.get_node("title").text = title
	_popup.get_node("descr").text = descr
	get_node("/root").add_child(_popup)
	if sound :
		arc_event.play_sfx({"path" = "user/popup", "type" = "_", "sound" = 15})

	var tween = create_tween()
	var old_pos = _popup.position
	tween.tween_property(_popup, "position", old_pos + Vector2(0, -83), .15)
	tween.play()
	await get_tree().create_timer(time).timeout
	var tween1 = create_tween()
	tween1.tween_property(_popup, "position", old_pos, .23)
	tween1.play()
	await get_tree().create_timer(3).timeout
	_popup.queue_free()

#endregion
#func summin_nir()

#func summon_rin()
