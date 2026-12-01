extends Area3D

signal activated(portal: Area3D)

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	var collision := CollisionShape3D.new()
	var cylinder := CylinderShape3D.new()
	cylinder.radius = 1.35
	cylinder.height = 3.0
	collision.shape = cylinder
	add_child(collision)

	var visual := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.85
	torus.outer_radius = 1.05
	visual.mesh = torus
	visual.position.y = 1.5
	visual.rotation_degrees.x = 90.0
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.12, 0.85, 0.95)
	material.emission_enabled = true
	material.emission = Color(0.05, 0.65, 0.9)
	visual.material_override = material
	add_child(visual)

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		activated.emit(self)
