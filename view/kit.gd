extends Node3D
## Fabrique de volumes. Les éléments du décor sont groupés par tranche de rue
## pour limiter les appels de dessin sans rendre les îlots hors champ.

const INK := "0b141b"
const STEEL := "25343e"
const RUST := "784334"
const ICE := "bdffff"
const BRASS := "ffb95c"
const ORANGE := "ff6435"
var batch := {}
var paint := {}
var unit := BoxMesh.new()


func _init() -> void:
	unit.size = Vector3.ONE


func pivot(parent:Node, x:float, y:float, z:float) -> Node3D:
	var n := Node3D.new()
	parent.add_child(n)
	n.position = Vector3(x,y,z)
	return n


func box(parent:Node, x:float, y:float, z:float, w:float, h:float, d:float,
		tone, angle:float=0.0, rounded:bool=false) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	parent.add_child(n)
	n.position = Vector3(x,y,z)
	n.rotation.z = angle
	n.scale = Vector3(w,h,d)
	if rounded:
		var mesh := SphereMesh.new()
		mesh.height = 1
		mesh.radial_segments = 8
		mesh.rings = 4
		n.mesh = mesh
	else:
		n.mesh = unit
	if not tone in paint:
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(tone)
		mat.roughness = 0.67
		if mat.albedo_color.v > 0.93:
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		paint[tone] = mat
	n.material_override = paint[tone]
	return n


func block(x:float,y:float,z:float,w:float,h:float,d:float,tone,angle:float=0.0) -> void:
	var color := Color(tone)
	var key := Vector2i(floori(x/10.0), int(color.v > 0.93))
	if not key in batch:
		batch[key] = []
	var basis := Basis(Vector3.BACK,angle) * Basis.from_scale(Vector3(w,h,d))
	batch[key].append([Transform3D(basis,Vector3(x,y,z)),color])


func flush() -> void:
	for key in batch:
		var data:Array = batch[key]
		var mesh := MultiMesh.new()
		mesh.transform_format = MultiMesh.TRANSFORM_3D
		mesh.use_colors = true
		mesh.mesh = unit
		mesh.instance_count = data.size()
		for i in data.size():
			mesh.set_instance_transform(i,data[i][0])
			mesh.set_instance_color(i,data[i][1])
		var mat := StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo = true
		mat.vertex_color_is_srgb = true
		if key.y:
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		var m := MultiMeshInstance3D.new()
		m.multimesh = mesh
		m.material_override = mat
		add_child(m)
	batch.clear()


func letters(parent:Node,x:float,y:float,z:float,words:String,tone:String,size:float=0.4) -> void:
	var label := Label3D.new()
	label.font = preload("res://ui/DejaVuSans.ttf")
	label.position = Vector3(x,y,z)
	label.text = words
	label.font_size = 64
	label.pixel_size = size/52.0
	label.outline_size = 0
	label.modulate = Color(tone)
	label.visibility_range_end = 42
	parent.add_child(label)


# Volume lumineux doux sur un quad. La forme est paramétrée dans le matériau.
func haze(parent:Node,x:float,y:float,z:float,w:float,h:float,tone:String,
		opacity:float, spread:float=1.0, angle:float=0.0) -> MeshInstance3D:
	var quad := MeshInstance3D.new()
	parent.add_child(quad)
	quad.position = Vector3(x,y,z)
	quad.scale = Vector3(w,h,1.0)
	quad.rotation.z = angle
	quad.mesh = QuadMesh.new()
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://view/haze.gdshader")
	mat.set_shader_parameter("tint",Color(tone))
	mat.set_shader_parameter("opacity",opacity)
	mat.set_shader_parameter("spread",spread)
	quad.material_override = mat
	return quad
