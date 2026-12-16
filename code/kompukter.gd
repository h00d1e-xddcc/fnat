extends Node3D
class_name VirtualMonitor

@export var camera: Camera3D
@export var sub_viewport: SubViewport

var interaction_enabled := true
var pointer_inside := false
var mouse_captured := false


func _ready() -> void:
	camera = $/root/dinner/guard
	if not self.mesh is QuadMesh:
		push_error("Monitor must use QuadMesh!")
		return

	if camera == null:
		push_error("Camera is not assigned!")
		return

	if sub_viewport == null:
		push_error("SubViewport is not assigned!")
		return


func _input(event: InputEvent) -> void:
	if not interaction_enabled:
		return

	# Передача событий мыши
	if event is InputEventMouse:
		_handle_mouse(event)
		return

	# Передача клавиатуры только при наличии GUI-фокуса
	if event is InputEventKey:
		var focus := sub_viewport.gui_get_focus_owner()

		if focus != null:
			sub_viewport.push_input(event)
			get_viewport().set_input_as_handled()


func _handle_mouse(event: InputEventMouse) -> void:
	var mouse_position := event.position

	var ray_origin := camera.project_ray_origin(mouse_position)
	var ray_direction := camera.project_ray_normal(mouse_position)

	var normal := global_transform.basis.z.normalized()

	# Не принимаем попадания с обратной стороны монитора
	if ray_direction.dot(normal) >= 0.0:
		_leave_screen()
		return

	var screen_plane := Plane(normal, global_position)
	var hit = screen_plane.intersects_ray(ray_origin, ray_direction)

	if hit == null:
		_leave_screen()
		return

	# Переводим мировую точку в локальные координаты монитора
	var local_hit: Vector3 = global_transform.affine_inverse() * hit

	var quad := self.mesh as QuadMesh
	var screen_size := quad.size

	# Переводим координаты плоскости в координаты SubViewport
	var uv := Vector2(
		local_hit.x / screen_size.x + 0.5,
		0.5 - local_hit.y / screen_size.y
	)

	var inside := (
		uv.x >= 0.0 and uv.x <= 1.0
		and uv.y >= 0.0 and uv.y <= 1.0
	)

	if not inside and not mouse_captured:
		_leave_screen()
		return

	# При перетаскивании разрешаем координатам выходить за экран,
	# чтобы кнопка мыши могла корректно получить отпускание.
	uv.x = clampf(uv.x, 0.0, 1.0)
	uv.y = clampf(uv.y, 0.0, 1.0)

	var viewport_position := uv * Vector2(sub_viewport.size)

	if not pointer_inside:
		pointer_inside = true
		sub_viewport.notify_mouse_entered()

	var forwarded := event.duplicate() as InputEventMouse
	forwarded.position = viewport_position

	if forwarded is InputEventMouseMotion:
		var motion := forwarded as InputEventMouseMotion
		var scale_factor := (
			Vector2(sub_viewport.size) / screen_size
		)
		motion.relative *= scale_factor

	sub_viewport.push_input(forwarded, true)

	if event is InputEventMouseButton:
		var button := event as InputEventMouseButton

		if button.pressed and inside:
			mouse_captured = true

		if not button.pressed:
			mouse_captured = false

	get_viewport().set_input_as_handled()


func _leave_screen() -> void:
	if pointer_inside and not mouse_captured:
		pointer_inside = false
		sub_viewport.notify_mouse_exited()
