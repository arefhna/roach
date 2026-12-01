extends Node3D

const PlayerScript = preload("res://scripts/player.gd")
const ChaserScript = preload("res://scripts/chaser.gd")
const FoodScript = preload("res://scripts/food.gd")
const PortalScript = preload("res://scripts/portal.gd")

var player: CharacterBody3D
var chaser: CharacterBody3D
var hud: CanvasLayer
var status_label: Label
var objective_label: Label
var chaos_label: Label
var food_label: Label
var health_label: Label
var dialogue_label: Label
var chaos: float = 0.0
var food_total: int = 0
var in_city: bool = false
var _dialogue_timer: float = 0.0
var _last_health: int = 3
var _event_timer: float = 0.0

func _ready() -> void:
	_build_environment()
	_build_kitchen()
	_build_hidden_city()
	_build_player()
	_build_chaser()
	_build_hud()
	_say("ROACH: Bu evdə mənim qaydalarım keçərlidir!")
	_update_hud()

func _process(delta: float) -> void:
	if player == null:
		return
	_dialogue_timer = maxf(0.0, _dialogue_timer - delta)
	_event_timer += delta
	if bool(player.get("is_sprinting")):
		chaos = minf(100.0, chaos + delta * 1.5)
	if chaser != null and chaser.active and player.global_position.distance_to(chaser.global_position) < 7.0:
		chaos = minf(100.0, chaos + delta * 2.0)
	if _event_timer >= 12.0:
		_event_timer = 0.0
		if randf() < 0.45:
			_trigger_random_event()
	if int(player.get("health")) != _last_health:
		_last_health = int(player.get("health"))
		_say("ROACH: Auts! Bir az ehtiyatlı olmalıyam!")
		if int(player.get("health")) <= 0:
			player.set("health", 3)
			player.global_position = Vector3(0, 1.5, 0)
			chaos = maxf(0.0, chaos - 15.0)
			_say("ROACH: Yenidən başladıq! Bu dəfə məni tuta bilməyəcəksən!")
	_update_hud()

func _build_environment() -> void:
	var world_env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.10, 0.15, 0.24)
	sky_material.sky_horizon_color = Color(0.48, 0.52, 0.58)
	sky_material.ground_bottom_color = Color(0.07, 0.07, 0.08)
	sky_material.ground_horizon_color = Color(0.28, 0.27, 0.25)
	environment.sky.sky_material = sky_material
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.72, 0.75, 0.82)
	environment.ambient_light_energy = 0.7
	world_env.environment = environment
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -28, 0)
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	add_child(sun)

func _build_kitchen() -> void:
	_add_box_static("KitchenFloor", Vector3(0, -0.25, 0), Vector3(24, 0.5, 24), Color(0.52, 0.48, 0.40))
	_add_box_static("BackWall", Vector3(0, 3.0, -12), Vector3(24, 6, 0.4), Color(0.78, 0.73, 0.64))
	_add_box_static("LeftWall", Vector3(-12, 3.0, 0), Vector3(0.4, 6, 24), Color(0.72, 0.68, 0.59))
	_add_box_static("RightWall", Vector3(12, 3.0, 0), Vector3(0.4, 6, 24), Color(0.72, 0.68, 0.59))
	_add_box_static("KitchenIsland", Vector3(2.8, 1.0, -1.5), Vector3(4.0, 2.0, 2.0), Color(0.30, 0.22, 0.17))
	_add_box_static("Fridge", Vector3(-7.5, 2.2, -8.5), Vector3(3.0, 4.4, 2.6), Color(0.72, 0.78, 0.82))
	_add_box_static("Cupboard", Vector3(7.5, 2.0, -8.8), Vector3(5.0, 4.0, 2.0), Color(0.35, 0.20, 0.12))
	_add_box_static("TableTop", Vector3(-3.0, 1.7, 3.0), Vector3(5.0, 0.25, 3.2), Color(0.35, 0.18, 0.10))
	_add_box_static("TrashBin", Vector3(8.0, 0.65, 6.5), Vector3(1.5, 1.3, 1.5), Color(0.16, 0.25, 0.20))
	_add_box_static("KitchenRug", Vector3(0, 0.015, 5.0), Vector3(5.0, 0.04, 3.0), Color(0.28, 0.18, 0.14))

	for pos in [Vector3(-5, 0.5, -3), Vector3(0, 0.5, 7), Vector3(5, 0.5, 4), Vector3(-8, 0.5, 5), Vector3(6, 0.5, -4), Vector3(1, 0.5, -8)]:
		_add_food(pos)

	var portal := Area3D.new()
	portal.set_script(PortalScript)
	portal.position = Vector3(9.0, 0.0, -2.5)
	portal.connect("activated", _on_portal_activated)
	add_child(portal)
	_add_label_3d(portal, "GİZLİ ŞƏHƏR", Vector3(0, 3.0, 0), Color(0.2, 0.95, 1.0))

func _build_hidden_city() -> void:
	var center := Vector3(0, -0.1, 60)
	_add_box_static("CityFloor", center + Vector3(0, -0.2, 0), Vector3(34, 0.4, 34), Color(0.12, 0.16, 0.19))
	_add_box_static("CityBackWall", center + Vector3(0, 4.0, -17), Vector3(34, 8, 0.5), Color(0.08, 0.12, 0.17))
	_add_box_static("CityLeftWall", center + Vector3(-17, 4.0, 0), Vector3(0.5, 8, 34), Color(0.08, 0.12, 0.17))
	_add_box_static("CityRightWall", center + Vector3(17, 4.0, 0), Vector3(0.5, 8, 34), Color(0.08, 0.12, 0.17))
	for i in range(6):
		var x := -12.0 + float(i) * 4.8
		_add_box_static("NeonTower" + str(i), center + Vector3(x, 1.3, -5), Vector3(2.4, 2.6, 2.4), Color(0.16, 0.22, 0.30))
	_add_box_static("CityHall", center + Vector3(0, 2.0, -12), Vector3(7, 4, 4), Color(0.20, 0.12, 0.22))
	var back_portal := Area3D.new()
	back_portal.set_script(PortalScript)
	back_portal.position = center + Vector3(0, 0, 12)
	back_portal.connect("activated", _on_portal_activated)
	add_child(back_portal)
	_add_label_3d(back_portal, "EVƏ QAYIT", Vector3(0, 3.0, 0), Color(0.3, 1.0, 0.8))
	_add_label_3d(self, "ROACH CITY", center + Vector3(0, 6.0, -12), Color(0.3, 0.9, 1.0))

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "Player"
	player.set_script(PlayerScript)
	player.position = Vector3(0, 1.2, 8)
	add_child(player)

func _build_chaser() -> void:
	chaser = CharacterBody3D.new()
	chaser.name = "HumanChaser"
	chaser.set_script(ChaserScript)
	chaser.position = Vector3(-8, 0.1, -5)
	chaser.set("target", player)
	add_child(chaser)

func _build_hud() -> void:
	hud = CanvasLayer.new()
	add_child(hud)

	var panel := PanelContainer.new()
	panel.position = Vector2(16, 14)
	panel.custom_minimum_size = Vector2(310, 145)
	hud.add_child(panel)
	var info := VBoxContainer.new()
	info.add_theme_constant_override("separation", 5)
	panel.add_child(info)

	status_label = _make_label("ROACH CHAOS  |  PROTOTİP 0.1", 20, Color(1.0, 0.78, 0.25))
	info.add_child(status_label)
	health_label = _make_label("Can: ♥ ♥ ♥", 17, Color(1.0, 0.45, 0.4))
	info.add_child(health_label)
	food_label = _make_label("Yemək: 0", 17, Color(1.0, 0.85, 0.4))
	info.add_child(food_label)
	chaos_label = _make_label("XAOS: 0%", 17, Color(0.4, 0.9, 1.0))
	info.add_child(chaos_label)
	objective_label = _make_label("Missiya: 5 yemək topla və gizli şəhəri tap.", 15, Color.WHITE)
	objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_child(objective_label)

	dialogue_label = _make_label("", 20, Color(1.0, 0.9, 0.55))
	dialogue_label.position = Vector2(330, 18)
	dialogue_label.size = Vector2(620, 54)
	dialogue_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hud.add_child(dialogue_label)

	_add_control_button("↑", Vector2(-580, -170), "move_forward", false)
	_add_control_button("↓", Vector2(-580, -70), "move_back", false)
	_add_control_button("←", Vector2(-655, -95), "move_left", false)
	_add_control_button("→", Vector2(-505, -95), "move_right", false)
	_add_control_button("QAÇ", Vector2(-245, -180), "sprint", false)
	_add_control_button("TULLA", Vector2(-245, -95), "jump", true)
	_add_control_button("E", Vector2(-110, -95), "interact", true)

	var hint := _make_label("WASD / joystick • Space / TULLA • E / portal", 13, Color(0.85, 0.88, 0.92))
	hint.position = Vector2(16, 165)
	hint.size = Vector2(440, 28)
	hud.add_child(hint)

func _add_control_button(text_value: String, offset: Vector2, action: String, one_shot: bool) -> void:
	var button := Button.new()
	button.text = text_value
	button.custom_minimum_size = Vector2(68, 62)
	button.add_theme_font_size_override("font_size", 17)
	button.position = Vector2(get_viewport().get_visible_rect().size.x, get_viewport().get_visible_rect().size.y) + offset
	button.anchor_left = 1.0
	button.anchor_right = 1.0
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	button.offset_left = offset.x
	button.offset_right = offset.x + 68
	button.offset_top = offset.y
	button.offset_bottom = offset.y + 62
	hud.add_child(button)
	button.button_down.connect(func() -> void:
		Input.action_press(action)
	)
	button.button_up.connect(func() -> void:
		Input.action_release(action)
	)

func _make_label(text_value: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text_value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label

func _add_food(pos: Vector3) -> void:
	var food := Area3D.new()
	food.set_script(FoodScript)
	food.position = pos
	food.connect("collected", _on_food_collected)
	add_child(food)

func _on_food_collected(food: Area3D) -> void:
	if not is_instance_valid(food):
		return
	food_total += 1
	player.set("food_count", food_total)
	chaos = minf(100.0, chaos + 5.0)
	food.queue_free()
	_say("ROACH: Əla! Bu pendir deyil, sərvətdir!")
	_update_hud()

func _on_portal_activated(_portal: Area3D) -> void:
	in_city = not in_city
	if in_city:
		player.global_position = Vector3(0, 1.2, 48)
		chaser.set("active", false)
		_say("ROACH: Gizli şəhərə xoş gəldin! Burada başmaq yoxdur... yəqin ki.")
	else:
		player.global_position = Vector3(7.0, 1.2, -5.0)
		chaser.set("active", true)
		_say("ROACH: Evə qayıtdıq. Təhlükə yenidən başlayır!")
	_update_hud()

func _trigger_random_event() -> void:
	var events := [
		"EVENT: PENDİR YAĞIŞI! Ətrafı yoxla!",
		"EVENT: BAŞMAQ HÜCUMU! Qaç, ROACH!",
		"EVENT: DİSKOTEKA REJİMİ! Rəqs etmək üçün əla vaxtdır!",
		"EVENT: SÜD DAŞQINI! Sürüşməməyə çalış!",
		"EVENT: TOZSORAN SƏSİ EŞİDİLDİ! Gizlən!"
	]
	var event_text: String = events[randi_range(0, events.size() - 1)]
	_say(event_text)
	chaos = minf(100.0, chaos + 8.0)

func _say(message: String) -> void:
	if dialogue_label != null:
		dialogue_label.text = message
		_dialogue_timer = 4.0

func _update_hud() -> void:
	if hud == null or player == null:
		return
	health_label.text = "Can: " + "♥ ".repeat(int(player.get("health"))) + "♡ ".repeat(3 - int(player.get("health")))
	food_label.text = "Yemək: " + str(food_total) + " / 5"
	chaos_label.text = "XAOS: " + str(int(chaos)) + "%"
	if in_city:
		objective_label.text = "Məkan: Gizli Hamamböcəyi Şəhəri. Portal ilə evə qayıt."
	elif food_total < 5:
		objective_label.text = "Missiya: " + str(5 - food_total) + " yemək daha topla, sonra şəhərə get."
	else:
		objective_label.text = "Missiya: Mavi portala gir və gizli şəhəri kəşf et."

func _add_box_static(node_name: String, pos: Vector3, size: Vector3, color: Color) -> void:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = pos
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	var visual := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	visual.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.9
	visual.material_override = material
	body.add_child(visual)
	add_child(body)

func _add_label_3d(parent: Node3D, text_value: String, pos: Vector3, color: Color) -> void:
	var label := Label3D.new()
	label.text = text_value
	label.position = pos
	label.font_size = 48
	label.modulate = color
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	parent.add_child(label)
