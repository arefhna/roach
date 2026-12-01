extends CharacterBody3D

var target: Node3D
var active: bool = true
var speed: float = 2.7
var _gravity: float = 24.0
var _damage_timer: float = 0.0

func _ready() -> void:
	_build_body()

func _physics_process(delta: float) -> void:
	if not active or target == null:
		return
	_damage_timer = maxf(0.0, _damage_timer - delta)
	var offset: Vector3 = target.global_position - global_position
	offset.y = 0.0
	var distance := offset.length()
	if distance > 1.5 and distance < 24.0:
		var direction := offset.normalized()
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
		look_at(Vector3(target.global_position.x, global_position.y, target.global_position.z), Vector3.UP)
	elif distance <= 1.5:
		velocity.x = 0.0
		velocity.z = 0.0
		if _damage_timer <= 0.0 and target.has_method("take_damage"):
			target.call("take_damage")
			_damage_timer = 1.5
	else:
		velocity.x = move_toward(velocity.x, 0.0, 8.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 8.0 * delta)

	if not is_on_floor():
		velocity.y -= _gravity * delta
	move_and_slide()

func _build_body() -> void:
	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.55
	shape.height = 2.0
	collision.shape = shape
	collision.position.y = 1.0
	add_child(collision)

	var body := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.55
	mesh.height = 2.0
	body.mesh = mesh
	body.position.y = 1.0
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.75, 0.16, 0.12)
	body.material_override = material
	add_child(body)

	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.42
	head.mesh = head_mesh
	head.position = Vector3(0, 2.05, 0)
	head.material_override = material
	add_child(head)
