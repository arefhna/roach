extends CharacterBody3D

@export var walk_speed: float = 5.2
@export var sprint_speed: float = 8.0
@export var jump_velocity: float = 9.0
@export var acceleration: float = 22.0

var health: int = 3
var food_count: int = 0
var is_sprinting: bool = false
var _gravity: float = 24.0
var _visual: Node3D
var _camera_pivot: Node3D

func _ready() -> void:
	add_to_group("player")
	_build_character()
	_build_camera()

func _physics_process(delta: float) -> void:
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	is_sprinting = Input.is_action_pressed("sprint")
	var speed := sprint_speed if is_sprinting else walk_speed

	var direction := Vector3(input_dir.x, 0.0, input_dir.y)
	if direction.length() > 1.0:
		direction = direction.normalized()

	var desired := direction * speed
	velocity.x = move_toward(velocity.x, desired.x, acceleration * delta)
	velocity.z = move_toward(velocity.z, desired.z, acceleration * delta)

	if not is_on_floor():
		velocity.y -= _gravity * delta
	else:
		if Input.is_action_just_pressed("jump"):
			velocity.y = jump_velocity

	if direction.length() > 0.12:
		_visual.rotation.y = lerp_angle(_visual.rotation.y, atan2(-direction.x, -direction.z), 12.0 * delta)

	move_and_slide()

func take_damage() -> void:
	health = maxi(0, health - 1)

func heal() -> void:
	health = mini(3, health + 1)

func _build_character() -> void:
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.42
	capsule.height = 1.65
	collision.shape = capsule
	collision.position.y = 0.83
	add_child(collision)

	_visual = Node3D.new()
	_visual.name = "CockroachCharacter"
	add_child(_visual)

	# Brown body and jacket, built from primitive meshes so no external assets are required.
	_add_capsule(_visual, Vector3(0, 0.83, 0), Vector3(0.52, 0.66, 0.72), Color(0.20, 0.085, 0.035))
	_add_sphere(_visual, Vector3(0, 1.42, -0.04), Vector3(0.42, 0.40, 0.40), Color(0.30, 0.12, 0.045))
	_add_capsule(_visual, Vector3(0, 0.95, 0.08), Vector3(0.64, 0.52, 0.52), Color(0.055, 0.09, 0.16))
	_add_sphere(_visual, Vector3(-0.15, 1.48, -0.37), Vector3(0.105, 0.12, 0.08), Color(1.0, 0.92, 0.70))
	_add_sphere(_visual, Vector3(0.15, 1.48, -0.37), Vector3(0.105, 0.12, 0.08), Color(1.0, 0.92, 0.70))
	_add_sphere(_visual, Vector3(-0.15, 1.49, -0.435), Vector3(0.045, 0.06, 0.035), Color(0.02, 0.02, 0.02))
	_add_sphere(_visual, Vector3(0.15, 1.49, -0.435), Vector3(0.045, 0.06, 0.035), Color(0.02, 0.02, 0.02))
	_add_box(_visual, Vector3(0, 1.20, -0.32), Vector3(0.10, 0.30, 0.055), Color(0.75, 0.08, 0.08))
	_add_cylinder(_visual, Vector3(-0.18, 1.82, -0.05), 0.025, 0.58, Color(0.22, 0.10, 0.04), Vector3(0, 0, -0.22))
	_add_cylinder(_visual, Vector3(0.18, 1.82, -0.05), 0.025, 0.58, Color(0.22, 0.10, 0.04), Vector3(0, 0, 0.22))
	for side in [-1.0, 1.0]:
		_add_capsule(_visual, Vector3(side * 0.31, 0.76, -0.02), Vector3(0.16, 0.48, 0.16), Color(0.24, 0.10, 0.04))
		_add_capsule(_visual, Vector3(side * 0.18, 0.22, 0.02), Vector3(0.17, 0.42, 0.18), Color(0.035, 0.04, 0.055))

func _build_camera() -> void:
	_camera_pivot = Node3D.new()
	_camera_pivot.position = Vector3(0, 2.2, 0)
	add_child(_camera_pivot)
	var spring := SpringArm3D.new()
	spring.spring_length = 6.0
	spring.margin = 0.25
	_camera_pivot.add_child(spring)
	var camera := Camera3D.new()
	camera.position = Vector3(0, 0, 0)
	camera.rotation_degrees.x = -12.0
	camera.current = true
	spring.add_child(camera)

func _add_sphere(parent: Node3D, pos: Vector3, scale_value: Vector3, color: Color) -> void:
	var mesh_instance := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	mesh_instance.mesh = mesh
	mesh_instance.position = pos
	mesh_instance.scale = scale_value
	mesh_instance.material_override = _mat(color)
	parent.add_child(mesh_instance)

func _add_capsule(parent: Node3D, pos: Vector3, scale_value: Vector3, color: Color) -> void:
	var mesh_instance := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.6
	mesh_instance.mesh = mesh
	mesh_instance.position = pos
	mesh_instance.scale = scale_value
	mesh_instance.material_override = _mat(color)
	parent.add_child(mesh_instance)

func _add_box(parent: Node3D, pos: Vector3, size: Vector3, color: Color) -> void:
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	mesh_instance.position = pos
	mesh_instance.material_override = _mat(color)
	parent.add_child(mesh_instance)

func _add_cylinder(parent: Node3D, pos: Vector3, radius: float, height_value: float, color: Color, tilt: Vector3) -> void:
	var mesh_instance := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height_value
	mesh_instance.mesh = mesh
	mesh_instance.position = pos
	mesh_instance.rotation = tilt
	mesh_instance.material_override = _mat(color)
	parent.add_child(mesh_instance)

func _mat(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.82
	return material
