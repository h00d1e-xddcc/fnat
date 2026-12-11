@tool
extends Node
class_name arc_builder

@export var array : Array[String] = ["kasane", "hatsune", "akita", "megapoid", "nightmare", "phantom", "yi_xi", "endo"]
@export var selected : String
@warning_ignore("unused_private_class_variable")
@export_tool_button("build_one") var _build_one = build_one
@warning_ignore("unused_private_class_variable")
@export_tool_button("build_all") var _build_all = build_all
@warning_ignore("unused_private_class_variable")
@export_tool_button("update", "Reload") var _update = update

func build_one() -> bool :
	match name :
		"kasane", "hatsune", "akita", "megapoid", "nightmare", "phantom", "yi_xi", "endo" : pass
		"virus", "vissy" : return false
	var ist = preload("res://anims.blend").instantiate()
	add_child(ist)
	var scrpit : Script = preload("res://code/entity.gd") as Script
	ist.set_script(scrpit)
	var meshes : Array[String]
	var save = ResourceLoader.load("user://fnat.tres") as fnat_save
	if save.nbt.get(selected, [""]) != [""] :
		var meshes_append = save.nbt.get(selected)
		meshes.append_array(meshes_append)
	match selected :
		"kasane", "hatsune", "akita", "megapoid", "nightmare", "phantom", "yi_xi" : 
			meshes.append("face")
			meshes.append(selected + "_acc")
	meshes.append("Skeleton3D")
	meshes.append("AnimationPlayer")
	meshes.append("skelet")
	meshes.append(selected)
	ist.name = selected
	
	var childs = ist.find_children("*")
	for i in range(childs.size() - 1, -1, -1) :
		var child = childs[i]
		if !meshes.has(child.name) : child.free()

	var color
	match selected :
		"kasane", "yi_xi" : color = Color("e74e5f")
		"nightmare" : color = Color("3d394b")
		"megapoid" : color = Color("90e0b1")
		"phantom" : color = Color("fff764")
		"hatsune" : color = Color("96ade7")
		"endo" : color = Color("5c5c5c")
		"akita" : color = Color("e7d08c")
		#"xxddcc" : color = Color("e7d08c")
		#"placeholder" : color = Color("e2e2e5")
	ist.nbt.set("color", color)
	ist.get_node("skelet/Skeleton3D/face").set_instance_shader_parameter("f_coloring", color)
	var static_body = StaticBody3D.new()
	ist.add_child(static_body)
	static_body.owner = ist
	static_body.name = selected
	var collision = CollisionShape3D.new()
	static_body.add_child(collision)
	collision.owner = ist
	collision.shape = BoxShape3D.new()
	collision.shape.size = Vector3(1, 2.5, .3)
	collision.position.y += 1.25
	collision.name = selected

	#ist.nbt["animator"] = ist.get_node("AnimationPlayer")

	var pack : PackedScene = PackedScene.new()
	pack.pack(ist)
	ResourceSaver.save(pack, "res://prefabs/anims/" + selected + ".tscn")
	ist.free()
	return true

func build_all() :
	for i in array.size() :
		selected = array[i]
		if build_one() == false : 
			print("pass")
			return
		else : print("you stupid")
	EditorInterface.get_resource_filesystem().scan()

func update() :
	EditorInterface.get_resource_filesystem().scan()
