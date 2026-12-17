extends Node3D

func _ready() -> void:
	var stone := Color("394256")
	var trim := Color("a58c63")
	var wall := Color("53627a")
	block(Vector3(0,-0.2,0), Vector3(24,0.4,14), stone, true)
	for side in [-1, 1]:
		block(Vector3(12.25*side,0.45,0), Vector3(0.5,0.9,15), wall, true)
		block(Vector3(0,0.45,7.25*side), Vector3(24,0.9,0.5), wall, true)
		block(Vector3(11.5*side,0,0), Vector3(0.06,0.02,13), trim)
		block(Vector3(0,0,6.5*side), Vector3(23,0.02,0.06), trim)
		for x in [-11.9,-6.0,0.0,6.0,11.9]:
			block(Vector3(x,0.64,7.35*side), Vector3(0.65,1.28,0.65), stone)
			block(Vector3(x,1.3,7.35*side), Vector3(0.72,0.1,0.72), trim)
	for x in range(-10,11,2):
		block(Vector3(x,0,0), Vector3(0.025,0.01,14), Color("262e40"))
	for z in range(-6,7,2):
		block(Vector3(0,0,z), Vector3(24,0.01,0.025), Color("262e40"))

func block(center: Vector3, size: Vector3, tint: Color, solid := false) -> void:
	var collision_center := center
	var mesh := BoxMesh.new()
	mesh.size = size
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	mesh.material = material
	var instance := MeshInstance3D.new()
	# Lower foreground parapets visually while keeping collision unchanged.
	if center.y > 0 and (center.x <= -12 or center.z >= 7):
		mesh.size.y *= 0.2
		center.y *= 0.2
	instance.mesh = mesh
	instance.position = center
	$VisualRoot.add_child(instance)
	if solid:
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		collision.shape = shape
		collision.position = collision_center
		$World.add_child(collision)
