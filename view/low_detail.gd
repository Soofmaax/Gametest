extends RefCounted
## Variante créée une seule fois à la première demande. Seuls les enfants
## rigides d'un même pivot partagent un appel de dessin. Les poses, indices,
## alertes et interactions continuent à animer normalement leurs pivots.

const DROPS := 500
var road := ShaderMaterial.new()
var originals: Array[Node3D] = []
var groups: Array[MultiMeshInstance3D] = []
var materials: Dictionary[int, StandardMaterial3D] = {}
var enabled := false


func _init() -> void:
	road.shader = preload("res://view/low_road.gdshader")


func setup(street: Node3D) -> void:
	for child in street.get_children():
		# Les halos lointains sont décoratifs. Ceux des Agents, téléphones,
		# lampes, échelles et objets sont attachés à leur pivot ou au sol.
		if child is MeshInstance3D and child.mesh is QuadMesh and child.position.z < -4.:
			originals.append(child)
		elif child.get_child_count():
			collect(child)


func collect(parent: Node) -> void:
	var batches := {}
	for part in parent.get_children():
		if part is OmniLight3D:
			# Les trois quads lumineux de la lampe restent actifs, y compris
			# les deux secondes d'avertissement avant allumage.
			originals.append(part)
		elif part is MeshInstance3D and (part.mesh is BoxMesh or part.mesh is SphereMesh):
			var material := part.material_override as StandardMaterial3D
			if material == null:
				continue
			var key := Vector2i(int(part.mesh is SphereMesh), material.shading_mode)
			if not batches.has(key):
				batches[key] = []
			batches[key].append(part)
		elif part.get_child_count():
			collect(part)
	for key in batches:
		if batches[key].size() >= 3:
			combine(parent,batches[key],key.y)


func combine(parent: Node, parts: Array, shading: int) -> void:
	var mesh := MultiMesh.new()
	mesh.transform_format = MultiMesh.TRANSFORM_3D
	mesh.use_colors = true
	mesh.mesh = parts[0].mesh
	mesh.instance_count = parts.size()
	for i in parts.size():
		var part: MeshInstance3D = parts[i]
		mesh.set_instance_transform(i,part.transform)
		mesh.set_instance_color(i,part.material_override.albedo_color)
		originals.append(part)
	if not materials.has(shading):
		var material := StandardMaterial3D.new()
		material.vertex_color_use_as_albedo = true
		material.vertex_color_is_srgb = true
		material.shading_mode = shading
		material.roughness = .67
		materials[shading] = material
	var group := MultiMeshInstance3D.new()
	group.multimesh = mesh
	group.material_override = materials[shading]
	parent.add_child(group)
	groups.append(group)


func apply(street: Node3D, low: bool) -> void:
	enabled = low
	street.road.material_override = road if enabled else street.asphalt
	street.shower.multimesh.visible_instance_count = DROPS if enabled else -1
	for original in originals:
		original.visible = not enabled
	for group in groups:
		group.visible = enabled
