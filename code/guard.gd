extends Camera3D
class_name fnat_guard

enum action_type {SIT, HIDE, PEEK, PC, BACK, LOSS, WINDOW, STAND}

@export_group("misc")
@export var to_rotate : float
@export var action : action_type
@export var is_noclip : bool
@export_group("classes")
@export var cam : fnat_camera
@export var omnilight : OmniLight3D

#region master
func _ready() -> void:
	arc.guard = self

func _physics_process(delta):
	match action :
		action_type.STAND : 
			if  Input.is_action_just_pressed("forward") or Input.is_action_just_pressed("backward") :  
				var direction := Input.get_axis("backward", "forward")
				var motion = -global_transform.basis.z * direction * 100 * delta
				if vector_move(motion):
					global_position += motion
			if Input.is_action_just_pressed("left") : rotation_degrees.y += 90
			if Input.is_action_just_pressed("right") : rotation_degrees.y -= 90
		action_type.SIT :
			if Input.is_action_just_pressed("backward") :  change_state(1)
			

func _process(delta):
	if Input.is_action_just_pressed("pause") : arc.pause()
	if get_tree().paused or arc.loss : return
	INPUT()
	urotate(delta)
	flashlight_calculate(delta)
	if flashlight_charge < 0 : return
	flashlight.visible = Input.is_action_pressed("light")
	#if mental_sickness >= 40 :
		#arc_event.play_some_event("mental")
		#mental_sickness -= 40
#endregion

func urotate(delta) :
	if to_rotate == 0 : return
	match action :
		action_type.SIT, action_type.HIDE, action_type.WINDOW:
			if arc.loss : return
			rotation.y = lerp(rotation.y, rotation.y + to_rotate, delta * 1.57)
			#arc.screen.get_node("sub/ui/scheme/map/you/arrow").rotation = -rotation.y
		action_type.PC :
			if arc.screen.cam.visible == true:
				var rot = cam.rotation_degrees.y + to_rotate
				cam.rotation_degrees.y = lerp(cam.rotation_degrees.y, rot, delta * 100)
				if cam.rotation_degrees.y > cam.min : cam.rotation_degrees.y = cam.min
				if cam.rotation_degrees.y < cam.max : cam.rotation_degrees.y = cam.max

func vector_move(motion: Vector3) -> bool:
	if is_noclip : return true
	var space_state := get_world_3d().direct_space_state
	var query := PhysicsRayQueryParameters3D.create(global_position,global_position + motion)
	var result := space_state.intersect_ray(query)
	print(result.is_empty())
	if result.is_empty() == false :
		match result.collider.name :
			"sit" : change_state()
	return result.is_empty()

func change_state(numba : int = 0) :
	if arc.loss: return
	match numba :
		0 : 
			match action :
				action_type.STAND, action_type.SIT, action_type.PC :
					action = action_type.SIT
					position = Vector3(-7.7, 1.3, -17)
					to_rotate = 0
					global_rotation_degrees = Vector3(0, snappedf(global_rotation_degrees.y, 180), 0)
		3 : #pc
			match action :
				action_type.SIT :
					action = action_type.PC
					position = Vector3(-8, 1.21, -16.525)
					rotation_degrees = Vector3(6, 151, -3)
					flashlight.visible = false
				action_type.PC : change_state()
		1 : #stand
			action = action_type.STAND
			position = Vector3(-8, 1.765, -17.695)
			rotation_degrees = Vector3(0, 180, 0)
			
				#if randi_range(0, 100) > 70 : get_node("/root/main/office/decor/baguette").rotation_degrees.y -= 7
		#0, _ : # default
			#action = action_type.SIT
			#point = get_node("/root/dinner/points/guard/sit")
			#global_position = point.global_position
			#to_rotate = 0
	#arc.screen.get_node("sub/ui/scheme/map/you/arrow").rotation = -rotation.y

#region input
@export_group("input")
@export var cast : RayCast3D
var interaction

func INPUT() :
	if arc.loss : return
	#if Input.is_action_just_pressed("hide") : change_state(6)
	if Input.is_action_just_pressed("left") : to_rotate = 1
	if Input.is_action_just_released("left") : to_rotate = 0

	if Input.is_action_just_pressed("right") : to_rotate = -1
	if Input.is_action_just_released("right") : to_rotate = 0

	if Input.is_action_just_pressed("recharge") : recharge()
	if action == action_type.HIDE : return
	#
	##if Input.is_action_just_pressed("cancel") : cancel_call()
	if Input.is_action_just_pressed("pc") : change_state(3)
	#if Input.is_action_just_pressed("light") : _input()
	#if Input.is_action_just_pressed("spotlight") : spotlight()
#
	##if Input.is_action_just_pressed("peek") : change_state(2)
	##if Input.is_action_just_released("peek") : change_state(0)

	match  action :
		action_type.PC :
			if Input.is_action_just_pressed("scheme") : arc.screen._on_scheme_pressed()
			if Input.is_action_just_pressed("cam") : arc.screen._on_cam_pressed()
			#if Input.is_action_just_pressed("garbage") : arc.screen._on_garbage_pressed()

func _input(event):
	print(1)
	if event.is_action_pressed("ui_cancel"): get_tree().quit()
	print(2)
	if Input.is_action_just_pressed("light") and interaction:
		print("light_pressed")
		interaction.set_select(false)
		interaction = null
		set_physics_process(true)
	elif event.is_action_pressed("light") and cast.is_colliding():
		print("elif")
		var collider = cast.get_collider()
		interaction = collider
		
		if collider is fnat_screen:
			cast.get_collider().set_select(true)
			set_physics_process(false)
			print("screen")
	print("end")

func input_pc(event) :
	if action != action_type.PC or arc.spotlight.visible == false : return
	if interaction :
		interaction = null
		set_physics_process(true)

	elif cast.is_colliding() :
		var collider = cast.get_collider()
		interaction = collider
		set_physics_process(false)

	if event is InputEventKey and event.pressed :
		if arc.screen.teto_input.visible == true :
			var line = get_node("/root/main/office/screen/sub/ui/word_minigame/back/teto_word/input")
			var text = char(event.unicode)
			if event.unicode != 0 :
				if text == " " : return
				line.text += str(text)
				if line.text == "gimmestar" :
					arc.save.stars[5] = true
					arc.save_settings()
					arc_event.popup(preload("res://pics/entity/b0.svg"), arc.lang.get_word("p_star"), arc.lang.get_word("p_cho"), true)
				if line.text == arc.screen.teto_word :
					arc.screen.teto_input.visible = false

			if event.keycode == KEY_BACKSPACE or line.text.length() == 18 :
				line.text = ""
				line.visible = true
				arc.batary -= 1
				arc.screen.teto_input.get_node("back/teto_word/teto_right").texture = load("res://pics/vi" + str(randi_range(0,8)) + ".svg")
				arc.screen.teto_input.get_node("back/teto_word/teto_left").texture = load("res://pics/vi" + str(randi_range(0,8)) + ".svg")
				get_node("/root/main/office/screen/sub/ui/word_minigame/back/teto_word/bozo").visible = true
				arc_event.play_sfx({"path" = "user/fish_miss"})
#endregion
#region flashlight
@export_group("flashlight")
@export var flashlight : SpotLight3D
@export var flashlight_charge : float = 100
@export var flashlight_rate : float = 2
@export var flashlight_break : int = 1000

func recharge() :
	if randi_range(0,100) < flashlight_break :
		flashlight_discharge()
		return
	if flashlight_charge >= 90: 
		arc.guard.flashlight_charge = 100
		arc_event.play_sfx({"path" = "user/flashlight_full", "sec" = .28})
		return
	arc.guard.flashlight_charge += randf_range(7, 20)
	arc_event.play_sfx({"path" = "user/flashlight_charge", "volume" = -3})

func flashlight_discharge() :
	arc.guard.flashlight.visible = false
	arc.guard.flashlight_charge = -1
	arc_event.play_sfx({"path" = "user/flashlight_die", "volume" = -3})

func flashlight_calculate(delta) :
	if flashlight.visible :
		flashlight_charge -= delta * flashlight_rate
		flashlight.light_energy = flashlight_charge / 100
		var mouse_pos = get_viewport().get_mouse_position()
		var ray_origin = project_ray_origin(mouse_pos)
		var ray_direction = project_ray_normal(mouse_pos)
		var ray_length = 1000
		var query = PhysicsRayQueryParameters3D.create(
		ray_origin,
		ray_origin + ray_direction * ray_length)
		var result = get_world_3d().direct_space_state.intersect_ray(query)
		var target_point: Vector3 = result.get("position", query.to)
		flashlight.look_at(target_point)
		if result.is_empty() == false :
			print(result.collider.name)
			match result.collider.name :
				"kasane" : result.collider.interact()
#endregion
