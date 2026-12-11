extends Node3D
class_name menu

@export var light : SpotLight3D
@export var start_sfx : AudioStreamPlayer3D
@export var anims : Array[fnat_animatronic]
@export var stars : int = 0
@export var is_input : bool = true

## region_main
func _ready() -> void:
	var locale : String = arc.save.nbt.get("lange", "russian")
	match locale :
		"wussian", "engliw", "russian" : TranslationServer.set_locale(locale)
		_ : TranslationServer.set_locale("english")
	arc_console.reset()
	change_state("main")
	$ambient.volume_db = 10 * arc.save.nbt.get("ambient", 1.0)
	$ambient.play()

func change_state(state : String, time : float = 0) :
	$main.visible = false
	$build.visible = false
	$custom.visible = false

	$canvas/main.visible = false
	$canvas/custom.visible = false
	$canvas/build.visible = false

	get_node("canvas/" + state).visible = true
	get_node(state).visible = true
	await get_tree().create_timer(time).timeout
	get_node(state + "/camera").current = true

func entiry_spawn() :
	var kasane = preload("res://prefabs/anims/kasane.tscn").instantiate()

func INPUT() :
	if Input.is_action_just_pressed("cancel") : change_state("main")
	if Input.is_action_just_pressed("cam") : change_state("custom")
	if Input.is_action_just_pressed("scheme") : change_state("build")
	if Input.is_action_just_pressed("spotlight") : 
		$ambient.stop()
		SceneManager.change_scene("res://prefabs/misc/thanks.tscn")

func _physics_process(delta: float) -> void:
	if is_input : INPUT()

#endregion
func stars_load() :
	var stars = 0
	for i in arc.save.stars.size() :
		if arc.save.stars[i] : stars += 1
	#match stars :
		#4 :

func _on_continue_pressed() -> void:
	get_node("ui/loadout_back/continue").disabled = true
	is_input = false
	var n : fnat_night = fnat_night.new()

	for i in anims.size() :
		if anims[i].ai_lvl == -57 : anims[i].ai_lvl = randi_range(0, 25)
		n.diff.set(i, anims[i].ai_lvl)

	# сысл в этой секретке, если исходный код открыт?
	var passwd : String = str(anims[0].ai_lvl) + str(anims[1].ai_lvl) + str(anims[2].ai_lvl)
	print("passwd -> " + passwd)

	match passwd :
		"575757" :
			arc_event.play_sfx({"type" = "2d", "path" = "ambient/random/13"})
			await get_tree().create_timer(.57).timeout
		"257" :
			arc_event.play_sfx({"type" = "2d", "path" = "anim/nerd/random/6"})
			await get_tree().create_timer(2.57).timeout
			OS.crash("596F752073757373792062616B61")
	
	arc.night = n
	arc.night.start_night = 6
	arc_event.play_sfx({"path" = "user/start_shift"})
	SceneManager.change_scene("res://prefabs/misc/main.tscn", {"pattern" : "curtians"})
	SceneManager.set_title(arc.lang.get_word("night6"))

func _button_start_night() -> void:
	arc.night = load("res://resources/nights/night" + str(arc.save.night) + ".tres")
	arc_event.play_sfx({"path" = "user/start_shift"})
	SceneManager.change_scene("res://prefabs/misc/main.tscn", {"pattern" : "curtians"})
	SceneManager.set_title(arc.lang.get_word("night" + str(arc.night.start_night)))

func input(new_text: String, extra_arg_0: String) -> void:
	var old = anims[int(extra_arg_0)].ai_lvl
	var diff = int(new_text)
	if new_text == "" : diff = 0
	anims[int(extra_arg_0)].ai_lvl = diff
	
	if diff > 0 and old < 1 : 
		get_node("sub/custom/").get_child(int(extra_arg_0)).get_node("light").visible = true
		arc_event.play_sfx({"path" = "ambient/short/13", "volume" = 0})
	if diff < 1 and old > 0 :
		get_node("sub/custom/").get_child(int(extra_arg_0)).get_node("light").visible = false
		arc_event.play_sfx({"path" = "ambient/short/squek", "volume" = 0})
	if anims[7].ai_lvl > 0 or anims[8].ai_lvl > 0 : get_node("sub/custom/fnat_pc").visible = true
	else : get_node("sub/custom/fnat_pc").visible = false

func ovveride(extra_arg_0: int) -> void:
	for i in anims.size() :
		var old = anims[i].ai_lvl
		var diff = extra_arg_0
		anims[i].ai_lvl = diff
		match diff :
			-57 : get_node("ui/custom_night/diff/input/" + anims[i].name).text = "##"
			0 : get_node("ui/custom_night/diff/input/" + anims[i].name).text = ""
			_ : 
				get_node("ui/custom_night/diff/input/" + anims[i].name).text = str(diff)
		if diff > 0 and old < 1 : 
			get_node("sub/custom/").get_child(i).get_node("light").visible = true
			arc_event.play_sfx({"path" = "ambient/short/13", "volume" = -20})
		if diff < 1 and old > 0 :
			get_node("sub/custom/").get_child(i).get_node("light").visible = false
			arc_event.play_sfx({"path" = "ambient/short/squek", "volume" = -21})
	if anims[7].ai_lvl > 0 or anims[8].ai_lvl > 0 : get_node("sub/custom/fnat_pc").visible = true
	else : get_node("sub/custom/fnat_pc").visible = false

func add(extra_arg_0: int) -> void:
	for i in anims.size() :
		var old = anims[i].ai_lvl
		var diff = anims[i].ai_lvl + extra_arg_0
		anims[i].ai_lvl = diff
		match diff :
			-57 : get_node("ui/custom_night/diff/input/" + anims[i].name).text = "##"
			0 : get_node("ui/custom_night/diff/input/" + anims[i].name).text = ""
			_ : 
				get_node("ui/custom_night/diff/input/" + anims[i].name).text = str(diff)
		if diff > 0 and old < 1 : 
			get_node("sub/custom/").get_child(i).get_node("light").visible = true
			arc_event.play_sfx({"path" = "ambient/short/13", "volume" = -20})
		if diff < 1 and old > 0 :
			get_node("sub/custom/").get_child(i).get_node("light").visible = false
			arc_event.play_sfx({"path" = "ambient/short/squek", "volume" = -21})
	if anims[7].ai_lvl > 0 or anims[8].ai_lvl > 0 : get_node("sub/custom/fnat_pc").visible = true
	else : get_node("sub/custom/fnat_pc").visible = false
