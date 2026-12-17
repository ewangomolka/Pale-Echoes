extends Node3D

var elapsed := 0.0

func _ready() -> void:
	var floor_mesh := BoxMesh.new()
	floor_mesh.size = Vector3(60,0.3,48)
	place(floor_mesh,Vector3(0,-0.16,0),"30364a")
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	for row in 3:
		for i in 13:
			var x := -18.0 + i*2.1 + rng.randf_range(-0.6,0.6)
			var z := -5.5 - row*3.2 + rng.randf_range(-1,1)
			var h := rng.randf_range(2.7,6.0)
			cone(Vector3(x,h/3,z),0.16,0.16,h*0.7,"352c3c")
			for tier in 3:
				cone(Vector3(x,h*(0.5+tier*0.21),z),1.6-tier*0.31,0,h*0.75,["1a2335","233049","2e374d"][row])
	# Canvas tent and a dark opening facing the fire.
	var tent := PrismMesh.new()
	tent.size = Vector3(4,3,3)
	place(tent,Vector3(-6.7,1.5,-1.9),"ae784d")
	var opening := PrismMesh.new()
	opening.size = Vector3(1.8,2.25,0.08)
	place(opening,Vector3(-6.7,1.125,-0.37),"211829")
	for i in 12:
		var rock := SphereMesh.new()
		rock.radius = 0.24
		rock.height = 0.32
		place(rock,Vector3(-4.2,0.12,1.8)+Vector3.RIGHT.rotated(Vector3.UP,i*TAU/12)*1.05,"787081")
	for i in 3:
		var log_mesh := CylinderMesh.new()
		log_mesh.top_radius = 0.14
		log_mesh.bottom_radius = 0.14
		log_mesh.height = 1.75
		place(log_mesh,Vector3(-4.2,0.23+i*0.09,1.8),"703d2b").rotation = Vector3(0,i*1.05,PI/2)
	for i in 5:
		var flame := cone(Vector3(-4.2+0.32*cos(i*2.5),0.86,1.8+0.27*sin(i*2.5)),0.34,0,1.4,"ff7926" if i%2 else "ffce69")
		flame.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		flame.rotation.z = 0.22*cos(i*2.5)
		flames.append(flame)

var flames: Array[MeshInstance3D] = []

func place(mesh: Mesh, point: Vector3, tint: String) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(tint)
	part.material_override = mat
	part.position = point
	part.mesh = mesh
	add_child(part)
	return part

func cone(point: Vector3, radius: float, tip: float, height: float, tint: String) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = tip
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 7
	return place(mesh,point,tint)

func _process(delta: float) -> void:
	if not visible:
		return
	elapsed += delta
	$Fire.light_energy = 5.0 + 0.45*sin(elapsed*9) + 0.3*sin(elapsed*17)
	for i in flames.size():
		flames[i].scale.y = 0.9 + 0.21*sin(elapsed*(6+i)+i)
