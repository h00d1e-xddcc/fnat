extends Node3D
class_name fnat_static
enum interact_type {TOUCH, SWICH, BUTTON,FAN, SPOTLIGHT}

@export var nbt : Dictionary = {
	
}

@export_group("main")
@export var type : interact_type
@export var absolute_cd : float
@export var current_cd : float
@export var to_play : String
@export var is_loop : bool
@export_group("wobbly")
@export var shake_scale : float
@export var angle_jump : int = -10
@export var jump : float = .05
@export_group("sound")
@export var second : float = 0
@export var pitch : = 1.0
@export var volume : int
@export var is_sound : bool = true
@export var is_pitch : bool = true
@export_group("misc")
@export var flag : String
@export var cout : int
@export var return_to_old_pos : bool = true

func _ready() -> void:
	current_cd = absolute_cd
	match type :
		interact_type.FAN :
			var source : AudioStreamPlayer3D = AudioStreamPlayer3D.new()
			add_child(source)
			source.volume_db = 10 * arc.save.nbt.get("ambient")
			source.stream = preload("res://audio/user/fan.ogg")
			source.play()
			arc.fan = self
		interact_type.SPOTLIGHT :
			var source : AudioStreamPlayer3D = AudioStreamPlayer3D.new()
			add_child(source)
			source.volume_db = 10 * arc.save.nbt.get("ambient")
			source.stream = preload("res://audio/user/light.ogg")
			source.play()
			arc.spotlight = self
	if is_loop :
		while true :
			await get_tree().create_timer(absolute_cd).timeout
			touch()

func _process(delta: float) -> void:
	if current_cd > 0 : current_cd -= delta
	match type : 
		interact_type.FAN :
			if arc.spotlight.visible :
				rotation_degrees.y += 700 * delta
				if rotation_degrees.y > 57000: rotation_degrees.y = 0

func touch() :
	match type :
		interact_type.TOUCH :
			if current_cd < .1 :
				current_cd = absolute_cd
				if is_sound : arc_event.play_sfx({"path" = to_play, "sound" = volume, "second" = second, "pitch" = pitch, "random_pitch" = is_pitch})
				if shake_scale > 0 :
					var old_rot = self.global_rotation_degrees
					self.global_rotation_degrees =+ Vector3(
					randi_range(-angle_jump,angle_jump), 31, randi_range(-angle_jump,angle_jump)) * shake_scale
					self.global_position.y += jump
					await get_tree().create_timer(.257).timeout
					self.global_position.y -= jump
					if return_to_old_pos :
						self.global_rotation_degrees = old_rot
				cout += 1

				match to_play :
					"anim/noise/bass/slep" :
						arc_event.popup(preload("res://pics/entity/b8.svg"), "p_star", "p_gui", true)
						arc.save.stars[3] = true
						arc.save_settings()
						arc_event.popup(preload("res://pics/entity/b8.svg"), arc.lang.get_word("p_star"), arc.lang.get_word("p_gui"), true)
					"user/teto", "user/nyaga", "user/alien"  :
						angle_jump = int(arc.time / 60) + 1
						if cout == 257 :
							arc.save.stars[4] = true
							arc.save_settings()
							arc_event.popup(preload("res://pics/entity/fatass.png"), arc.lang.get_word("p_star"), arc.lang.get_word("p_fat"))
					"user/pyro0", "user/pyro1", "user/pyro2", "user/pyro3", "user/pyro4", "user/pyro5" :
						angle_jump = int(arc.time / 60) + 2
						to_play = "user/pyro" + str(randi_range(0,5))

		interact_type.SWICH :
			if arc.is_can_add_power == false : 
				arc_event.play_sfx({"path" = "user/power_error", "volume" = 0})
				return
			self.visible = false
			arc.is_can_add_power = false
			if randf() < arc.batary / 90 : arc.user.fuse("r")
			else :
				arc.batary += randi_range(10, 15)
				arc.out_of_power.connect(arc.run_out_power)
				arc_event.play_sfx({"path" = "user/power_add", "volume" = 18})

			await get_tree().create_timer(15).timeout
			arc.is_can_add_power = true
			self.visible = true
