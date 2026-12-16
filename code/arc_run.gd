@tool
extends EditorScript


func _run():
	var root = EditorInterface.get_edited_scene_root()
	if root == null:
		return

	var body = root.get_node_or_null("WorldCollision")

	if body == null:
		body = StaticBody3D.new()
		body.name = "WorldCollision"
		root.add_child(body)
		body.owner = root

	if not body is StaticBody3D:
		push_error("WorldCollision must be a StaticBody3D!")
		return

	var meshes: Array[MeshInstance3D] = []
	_collect_box_meshes(root, meshes)

	var generated := 0

	for mesh_instance in meshes:
		var box_mesh := mesh_instance.mesh as BoxMesh

		var collision := CollisionShape3D.new()
		collision.name = mesh_instance.name + "_Collision"

		var shape := BoxShape3D.new()
		shape.size = box_mesh.size

		collision.shape = shape

		# Переносим глобальную трансформацию меша
		# в локальную систему общего StaticBody3D.
		collision.transform = (
			body.global_transform.affine_inverse()
			* mesh_instance.global_transform
		)

		body.add_child(collision)
		collision.owner = root

		generated += 1

	print("Generated ", generated, " box collisions.")


func _collect_box_meshes(
	node: Node,
	result: Array[MeshInstance3D]
):
	if node is MeshInstance3D:
		var mesh_instance := node as MeshInstance3D

		if mesh_instance.mesh is BoxMesh:
			result.append(mesh_instance)

	for child in node.get_children():
		_collect_box_meshes(child, result)
