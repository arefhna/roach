extends Area3D

signal collected(food: Area3D)

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	var collision := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 0.8
	collision.shape = sphere
	add_child(collision)

	var visual := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.32
	visual.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(1.0, 0.65, 0.12)
	material.emission_enabled = true
	material.emission = Color(0.45, 0.18, 0.015)
	visual.material_override = material
	add_child(visual)

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		collected.emit(self)
