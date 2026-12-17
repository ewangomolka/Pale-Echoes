extends MeshInstance3D

# The visible sector and hit test share the same radius and angle.
func configure(radius: float, half_angle: float, tint: Color) -> void:
	var surface := ImmediateMesh.new()
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.albedo_color = tint
	surface.surface_begin(Mesh.PRIMITIVE_TRIANGLES, mat)
	for i in 48:
		surface.surface_add_vertex(Vector3.ZERO)
		for j in [i, i + 1]:
			var angle := lerpf(-half_angle, half_angle, j / 48.0)
			surface.surface_add_vertex(Vector3.FORWARD.rotated(Vector3.UP, angle) * radius)
	surface.surface_end()
	mesh = surface
	visible = false

func show_direction(direction: Vector3) -> void:
	rotation.y = atan2(-direction.x, -direction.z)
	show()
