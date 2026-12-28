extends Node3D

const SAVE_PATH := "user://santa_bruma_save.json"
const CHAPTERS := [
	{"id":"CH01","scene":"MANSION_01","title":"A Mansão","objective":"Instale três fusíveis cerâmicos e restaure a energia.","item":"FUSE","item_name":"Fusível cerâmico","intro":"Lia encontra a mansão às escuras. O rádio chama seu nome, mas Tomás deixou um aviso: restaure a energia e não responda às vozes."},
	{"id":"CH02","scene":"HOSPITAL_02","title":"Hospital São Dimas","objective":"Indexe três prontuários codificados nos terminais da ala.","item":"PATIENT_CHART","item_name":"Prontuário codificado","intro":"Os prontuários apontam para pacientes que nunca deram entrada. Helena revela que a evacuação foi ordenada antes do apagão."},
	{"id":"CH03","scene":"FOREST_03","title":"Mata de Santa Bruma","objective":"Encontre três fragmentos e alinhe os refletores da trilha.","item":"LENS_SHARD","item_name":"Fragmento refletor","intro":"Cabos enterrados conduzem à estação florestal. A criatura responde aos ruídos; caminhe com cuidado."},
	{"id":"CH04","scene":"TOWN_04","title":"Centro Abandonado","objective":"Reúna três bobinas e sintonize os relés do transmissor.","item":"RADIO_COIL","item_name":"Bobina de rádio","intro":"O transmissor municipal repete a voz de Miguel. A cidade foi isolada por ordem do laboratório."},
	{"id":"CH05","scene":"TUNNEL_05","title":"Túneis de Serviço","objective":"Encontre três volantes e estabilize a pressão dos túneis.","item":"VALVE_WHEEL","item_name":"Volante de válvula","intro":"Os túneis não aparecem nas plantas oficiais. A rota termina sob uma instalação que deveria estar desativada."},
	{"id":"CH06","scene":"LAB_06","title":"Laboratório Subterrâneo","objective":"Colete três células e reinicie os terminais do laboratório.","item":"POWER_CELL","item_name":"Célula de energia","intro":"O projeto estudava respostas humanas a transmissões artificiais. O sinal permaneceu ativo mesmo após o encerramento dos testes."},
	{"id":"CH07","scene":"FINAL_07","title":"Câmara de Contenção","objective":"Encontre três chaves e libere os selos do núcleo.","item":"SEAL_KEY","item_name":"Chave de contenção","intro":"Lia chega ao núcleo. Os selos isolam o transmissor e impedem que a voz alcance toda a cidade."}
]
const CHAPTER_TINTS := [
	Color(0.39,0.29,0.22), Color(0.42,0.47,0.48), Color(0.19,0.29,0.20),
	Color(0.32,0.35,0.31), Color(0.28,0.33,0.37), Color(0.25,0.37,0.40),
	Color(0.35,0.31,0.39)
]
const NPC_NAMES := ["Tomás","Helena","Elias","Marta","Ivo","Dr. Augusto Duarte","Gravação de Miguel"]
const NPC_LINES := [
	"Tomás: A energia da casa caiu por dentro. Encontre os três fusíveis e use o painel perto da porta. Não responda se o rádio chamar.",
	"Helena: A ala foi evacuada antes do apagão. Três prontuários foram escondidos; os terminais ainda reconhecem os códigos.",
	"Elias: A criatura reage a ruídos. Os refletores apontam para a torre, mas os fragmentos foram espalhados pela trilha.",
	"Marta: O transmissor municipal deveria estar desligado. A voz que você ouviu não veio do operador desaparecido.",
	"Ivo: As válvulas controlam a pressão de uma passagem subterrânea. Instale os três volantes antes de abrir a comporta.",
	"Dr. Augusto: O projeto estudava respostas a vozes sintetizadas. O sinal continuou funcionando sem autorização.",
	"Miguel: Lia, a voz no rádio não era minha. Era uma cópia. Desligue o núcleo e saia daqui."
]
const DOCUMENTS := [
	"A energia falhou pela terceira vez. O gerador não está quebrado: alguém está desligando os circuitos de dentro da casa. Ouvi três batidas no corredor depois que o rádio chamou meu nome. Não vou abrir a porta.",
	"A ala norte foi evacuada, mas os prontuários continuam chegando com datas futuras. Três arquivos codificados foram retirados do armário de registros. Os terminais só aceitam esses códigos.",
	"Os refletores da estação foram desmontados. Três fragmentos ainda podem ser encontrados na trilha. O alinhamento correto aponta para a torre escondida. Evite correr: os galhos secos denunciam qualquer movimento.",
	"A transmissão municipal foi repetida às 03:17. A voz parecia a do operador, mas ele desapareceu dois dias antes do primeiro apagão. Três relés mantêm a frequência estável.",
	"Os túneis não aparecem nas plantas públicas. A pressão é regulada por três válvulas, mas os volantes foram removidos. Há peças de reposição perto das antigas caixas de manutenção.",
	"O projeto não buscava curar doenças. O sinal foi criado para induzir respostas em pessoas isoladas. Três terminais de energia isolam o núcleo.",
	"O núcleo continua transmitindo. Três selos mantêm a contenção travada. Se alguém ouvir esta gravação, desligue o sistema e não responda às vozes do outro lado."
]

var world_root: Node3D
var ui_layer: CanvasLayer
var ui_root: Control
var player: CharacterBody3D
var player_visual: Node3D
var camera: Camera3D
var flashlight: SpotLight3D
var enemy: CharacterBody3D
var enemy_state := "patrol"
var enemy_patrol_index := 0
var enemy_state_timer := 0.0
var enemy_last_seen := 0.0
var enemy_next_contact := 0.0
var enemy_patrol_points: Array = []
var enemy_speed := 1.15
var player_health := 100.0
var player_stamina := 100.0
var flashlight_battery := 72.0
var flashlight_on := false
var player_hidden := false
var first_person := false
var camera_pitch := -0.10
var is_running := false
var is_crouching := false
var inventory: Dictionary = {}
var journal_entries: Array[String] = []
var chapter_index := 0
var puzzle_count := 0
var game_mode := "menu"
var virtual_actions: Dictionary = {}
var message_timer := 0.0
var footstep_timer := 0.0
var look_drag_enabled := false
var active_modal: Control
var ambient_player: AudioStreamPlayer
var footstep_player: AudioStreamPlayer3D
var health_bar: ProgressBar
var stamina_bar: ProgressBar
var battery_bar: ProgressBar
var objective_label: Label
var status_label: Label
var hint_label: Label
var message_label: Label
var inventory_label: Label
var campaign_json: Dictionary = {}
var respawn_position := Vector3(0, 0.1, -19)

func _ready() -> void:
	_setup_input_map()
	_create_ui_layer()
	_load_campaign_json()
	_build_menu_world()
	_show_main_menu()

func _setup_input_map() -> void:
	var bindings := {
		"move_left": KEY_A, "move_right": KEY_D, "move_forward": KEY_W, "move_back": KEY_S,
		"sprint": KEY_SHIFT, "crouch": KEY_C, "interact": KEY_E, "flashlight": KEY_F,
		"inventory": KEY_I, "journal": KEY_J, "map": KEY_M, "pause": KEY_ESCAPE,
		"camera_switch": KEY_V
	}
	for action in bindings:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		var key_event := InputEventKey.new()
		key_event.physical_keycode = bindings[action]
		InputMap.action_add_event(action, key_event)

func _create_ui_layer() -> void:
	ui_layer = CanvasLayer.new()
	ui_layer.layer = 20
	add_child(ui_layer)
	ui_root = Control.new()
	ui_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui_layer.add_child(ui_root)

func _load_campaign_json() -> void:
	var path := "res://Assets/Data/CampaignStory.json"
	if FileAccess.file_exists(path):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
		if parsed is Dictionary:
			campaign_json = parsed

func _process(delta: float) -> void:
	if message_timer > 0.0:
		message_timer -= delta
		if message_timer <= 0.0 and is_instance_valid(message_label):
			message_label.text = ""
	if game_mode == "playing":
		_update_camera(delta)
		_update_hud()
		_update_interact_hint()
		_handle_game_shortcuts()
	elif game_mode == "epilogue":
		if Input.is_action_just_pressed("pause"):
			_show_main_menu()

func _physics_process(delta: float) -> void:
	if game_mode != "playing" or not is_instance_valid(player) or is_instance_valid(active_modal):
		return
	if player_hidden:
		player.velocity = Vector3.ZERO
		player.move_and_slide()
		_update_enemy(delta)
		return
	_update_player(delta)
	_update_enemy(delta)
	_update_flashlight(delta)

func _input(event: InputEvent) -> void:
	if game_mode != "playing" or is_instance_valid(active_modal) or player_hidden:
		return
	if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		_apply_look(event.relative)
	elif event is InputEventScreenDrag and event.position.x > get_viewport().get_visible_rect().size.x * 0.43:
		_apply_look(event.relative)

func _apply_look(relative: Vector2) -> void:
	if not is_instance_valid(player):
		return
	if _is_fixed_camera_zone():
		return
	player.rotation.y -= relative.x * 0.0035
	camera_pitch = clamp(camera_pitch - relative.y * 0.0025, -0.62, 0.48)

func _action_pressed(action: String) -> bool:
	return Input.is_action_pressed(action) or bool(virtual_actions.get(action, false))

func _update_player(delta: float) -> void:
	var axis := Vector2(
		maxf(Input.get_action_strength("move_right"), 1.0 if virtual_actions.get("move_right", false) else 0.0) - maxf(Input.get_action_strength("move_left"), 1.0 if virtual_actions.get("move_left", false) else 0.0),
		maxf(Input.get_action_strength("move_forward"), 1.0 if virtual_actions.get("move_forward", false) else 0.0) - maxf(Input.get_action_strength("move_back"), 1.0 if virtual_actions.get("move_back", false) else 0.0)
	).limit_length(1.0)
	is_crouching = _action_pressed("crouch")
	is_running = _action_pressed("sprint") and not is_crouching and player_stamina > 1.0 and axis.length() > 0.05
	var speed := 2.2
	if is_crouching:
		speed = 1.15
	elif is_running:
		speed = 3.8
	var forward := -player.global_basis.z
	var right := player.global_basis.x
	var direction := (right * axis.x + forward * axis.y).normalized()
	if direction.length() > 0.05:
		var target_yaw := atan2(-direction.x, -direction.z)
		player.rotation.y = lerp_angle(player.rotation.y, target_yaw, delta * 7.0)
		player.velocity.x = direction.x * speed
		player.velocity.z = direction.z * speed
	else:
		player.velocity.x = move_toward(player.velocity.x, 0.0, 9.0 * delta)
		player.velocity.z = move_toward(player.velocity.z, 0.0, 9.0 * delta)
	if player.is_on_floor():
		player.velocity.y = 0.0
	else:
		player.velocity.y -= 18.0 * delta
	player.move_and_slide()
	if is_running:
		player_stamina = maxf(0.0, player_stamina - 22.0 * delta)
	else:
		player_stamina = minf(100.0, player_stamina + 15.0 * delta)
	if direction.length() > 0.1:
		footstep_timer -= delta
		if footstep_timer <= 0.0:
			_play_sound("footstep_run" if is_running else "footstep_soft", true)
			footstep_timer = 0.34 if is_running else 0.57
		if is_running and is_instance_valid(enemy) and enemy.global_position.distance_to(player.global_position) < 19.0:
			enemy_state = "investigate"
			enemy_state_timer = 3.0

func _update_flashlight(delta: float) -> void:
	if Input.is_action_just_pressed("flashlight") or virtual_actions.get("flashlight_pressed", false):
		virtual_actions["flashlight_pressed"] = false
		_toggle_flashlight()
	if flashlight_on:
		flashlight_battery = maxf(0.0, flashlight_battery - 0.12 * delta)
		if flashlight_battery <= 0.0:
			_set_flashlight(false)
			_show_message("A lanterna ficou sem bateria.")

func _toggle_flashlight() -> void:
	if flashlight_on:
		_set_flashlight(false)
	elif flashlight_battery > 0.5:
		_set_flashlight(true)
	else:
		_show_message("Sem bateria. Procure uma reposição.")

func _set_flashlight(value: bool) -> void:
	flashlight_on = value and flashlight_battery > 0.0
	if is_instance_valid(flashlight):
		flashlight.visible = flashlight_on
	if flashlight_on:
		_play_sound("switch_click", false)

func _update_camera(delta: float) -> void:
	if not is_instance_valid(player) or not is_instance_valid(camera):
		return
	var fixed := _is_fixed_camera_zone()
	if fixed:
		camera.global_position = camera.global_position.lerp(Vector3(0.0, 8.8, -5.2), clampf(delta * 4.8, 0.0, 1.0))
		camera.look_at(player.global_position + Vector3(0, 1.0, 0), Vector3.UP)
	elif first_person:
		camera.global_position = player.global_position + Vector3(0, 1.56, 0)
		camera.global_rotation = Vector3(camera_pitch, player.rotation.y, 0)
	else:
		var target := player.global_position + Vector3(0, 2.05, 0) + player.global_basis.z * 3.6
		camera.global_position = camera.global_position.lerp(target, clampf(delta * 7.0, 0.0, 1.0))
		camera.look_at(player.global_position + Vector3(0, 1.25, 0), Vector3.UP)

func _is_fixed_camera_zone() -> bool:
	if not is_instance_valid(player):
		return false
	return absf(player.global_position.x) < 8.5 and player.global_position.z > -7.0 and player.global_position.z < 10.0

func _handle_game_shortcuts() -> void:
	if Input.is_action_just_pressed("interact"):
		_interact()
	if Input.is_action_just_pressed("inventory"):
		_show_inventory()
	if Input.is_action_just_pressed("journal"):
		_show_journal()
	if Input.is_action_just_pressed("map"):
		_show_map()
	if Input.is_action_just_pressed("pause"):
		_show_pause_menu()
	if Input.is_action_just_pressed("camera_switch"):
		first_person = not first_person
		_show_message("Câmera em primeira pessoa." if first_person else "Câmera em terceira pessoa.")

func _build_menu_world() -> void:
	_clear_world()
	_setup_environment(Color(0.025, 0.035, 0.04), 0.018)
	_add_box("MenuGround", Vector3(0, -0.3, 0), Vector3(50, 0.5, 50), _make_material(Color(0.12,0.13,0.12), "concrete_floor_pixel"))
	_add_box("MenuWall", Vector3(0, 7, 10), Vector3(50, 15, 0.5), _make_material(Color(0.18,0.16,0.13), "plaster_wall_pixel"))
	_add_directional_light(0.42)
	_spawn_model("radio_console_lowpoly", Vector3(0, 0, 1), 1.3)
	_add_box("RadioGlow", Vector3(0, 1.2, 0.75), Vector3(0.12,0.08,0.1), _make_material(Color(0.65,0.82,0.68)))

func _show_main_menu() -> void:
	game_mode = "menu"
	player = null
	enemy = null
	_build_menu_world()
	_clear_ui()
	var size := get_viewport().get_visible_rect().size
	var panel := _make_panel(ui_root, Vector2(size.x * 0.5 - 230, size.y * 0.5 - 245), Vector2(460, 490))
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	panel.add_child(column)
	_add_title(column, "ECOS DE SANTA BRUMA", 30)
	_add_label(column, "UM SINAL CHAMA NO ESCURO", 16, Color(0.68,0.76,0.7))
	_add_label(column, "Survival horror 3D • estilo PS1", 14, Color(0.72,0.72,0.68))
	_add_menu_button(column, "INICIAR JORNADA", start_new_game)
	var has_save := _has_recoverable_save()
	var continue_button := _add_menu_button(column, "CONTINUAR", continue_game)
	continue_button.disabled = not has_save
	_add_menu_button(column, "SOBRE A CAMPANHA", _show_campaign_info)
	_add_label(column, "Sete capítulos • exploração • puzzles • furtividade", 13, Color(0.58,0.63,0.62))
	_add_label(column, "Controles: WASD / E interagir / F lanterna / Shift correr", 12, Color(0.55,0.59,0.58))
	_add_label(column, "Port Godot 4.8 • versão de teste", 11, Color(0.42,0.48,0.48))

func _show_campaign_info() -> void:
	var text := "Lia Nogueira segue uma transmissão ligada ao desaparecimento de seu irmão Miguel. A jornada atravessa uma mansão, um hospital, a mata, o centro da cidade, túneis, um laboratório e uma câmara de contenção. Explore, leia documentos, resolva sistemas e evite a criatura."
	_show_modal("A CAMPANHA", text, "VOLTAR", _close_modal)

func start_new_game() -> void:
	chapter_index = 0
	puzzle_count = 0
	player_health = 100.0
	player_stamina = 100.0
	flashlight_battery = 72.0
	inventory.clear()
	journal_entries.clear()
	player_hidden = false
	_build_chapter()

func continue_game() -> void:
	var data := _load_save_data()
	if data.is_empty():
		_show_message("Nenhuma gravação válida encontrada.")
		return
	chapter_index = clampi(int(data.get("chapter_index", 0)), 0, 6)
	puzzle_count = clampi(int(data.get("puzzle_count", 0)), 0, 3)
	player_health = clampf(float(data.get("health", 100.0)), 1.0, 100.0)
	player_stamina = clampf(float(data.get("stamina", 100.0)), 0.0, 100.0)
	flashlight_battery = clampf(float(data.get("flashlight_battery", 72.0)), 0.0, 100.0)
	inventory = data.get("inventory", {})
	journal_entries.clear()
	for entry in data.get("journal", []):
		journal_entries.append(str(entry))
	_build_chapter()

func _build_chapter() -> void:
	game_mode = "playing"
	player_hidden = false
	first_person = false
	puzzle_count = clampi(puzzle_count, 0, 3)
	_clear_world()
	_clear_ui()
	var chapter: Dictionary = CHAPTERS[chapter_index]
	var tint: Color = CHAPTER_TINTS[chapter_index]
	var fog := Color(0.035,0.045,0.05)
	if chapter_index == 2:
		fog = Color(0.09,0.12,0.11)
	elif chapter_index == 3:
		fog = Color(0.055,0.07,0.07)
	_setup_environment(fog, 0.026 if chapter_index == 2 else 0.035)
	_add_directional_light(0.52 if chapter_index == 2 else 0.34)
	var floor_texture := "concrete_floor_pixel"
	if chapter_index == 1: floor_texture = "hospital_tile_pixel"
	elif chapter_index in [2,3]: floor_texture = "forest_dirt_pixel"
	elif chapter_index == 5: floor_texture = "lab_panel_pixel"
	_add_box("Ground", Vector3(0,-0.25,0), Vector3(54,0.5,54), _make_material(tint, floor_texture))
	_add_box("Boundary_Left", Vector3(-27,2.5,0), Vector3(0.5,5,54), _make_material(tint.darkened(0.3)))
	_add_box("Boundary_Right", Vector3(27,2.5,0), Vector3(0.5,5,54), _make_material(tint.darkened(0.3)))
	_add_box("Boundary_Back", Vector3(0,3,27.5), Vector3(54,6,0.5), _make_material(tint.darkened(0.3)))
	_build_chapter_dressing(chapter_index, tint)
	_spawn_player()
	_spawn_chapter_interactables(chapter_index)
	_spawn_enemy(chapter_index)
	_spawn_chapter_audio()
	_build_game_hud()
	_show_message(chapter["intro"])
	_save_game()

func _build_epilogue() -> void:
	game_mode = "epilogue"
	player = null
	enemy = null
	_clear_world()
	_clear_ui()
	_setup_environment(Color(0.25,0.29,0.27), 0.012)
	_add_directional_light(0.65)
	_add_box("EpilogueRoad", Vector3(0,-0.25,0), Vector3(22,0.5,80), _make_material(Color(0.22,0.23,0.22), "concrete_floor_pixel"))
	_add_box("Sidewalk_L", Vector3(-7.5,0,0), Vector3(4,0.18,80), _make_material(Color(0.48,0.48,0.43)))
	_add_box("Sidewalk_R", Vector3(7.5,0,0), Vector3(4,0.18,80), _make_material(Color(0.48,0.48,0.43)))
	for z in range(-24, 25, 12):
		_add_box("Building_L", Vector3(-16,3.5,z), Vector3(9,7,8), _make_material(Color(0.28,0.3,0.28)))
		_add_box("Building_R", Vector3(16,3.5,z+5), Vector3(9,7,8), _make_material(Color(0.31,0.29,0.25)))
	_spawn_model("radio_console_lowpoly", Vector3(0,0,4), 0.65)
	var epilogue_camera := Camera3D.new()
	world_root.add_child(epilogue_camera)
	epilogue_camera.position = Vector3(0,2.4,-8)
	epilogue_camera.look_at(Vector3(0,1,4), Vector3.UP)
	epilogue_camera.current = true
	var size := get_viewport().get_visible_rect().size
	var panel := _make_panel(ui_root, Vector2(size.x * 0.5 - 310, size.y * 0.5 - 205), Vector2(620, 410))
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 14)
	panel.add_child(col)
	_add_title(col, "EPÍLOGO — A ÚLTIMA FREQUÊNCIA", 25)
	_add_label(col, "Lia encontra a última gravação de Miguel, deixa Santa Bruma com os sobreviventes e encerra a jornada. Ao amanhecer, o rádio permanece silencioso. Por um instante, uma luz acende no mostrador. A origem do fenômeno ainda não foi explicada.", 16, Color(0.83,0.86,0.81))
	_add_label(col, "FIM DA CAMPANHA", 18, Color(0.64,0.82,0.69))
	_add_menu_button(col, "VOLTAR AO MENU", _show_main_menu)

func _build_chapter_dressing(index: int, tint: Color) -> void:
	var wall_mat := _make_material(tint.darkened(0.22), "plaster_wall_pixel")
	var wood_mat := _make_material(Color(0.24,0.17,0.11), "wood_planks_pixel")
	var metal_mat := _make_material(Color(0.24,0.28,0.29), "rusty_metal_pixel")
	for x in [-1,1]:
		_add_box("HallWall_" + str(x), Vector3(x*10,2.1,0), Vector3(0.45,4.2,50), wall_mat)
	for z in range(-18, 19, 9):
		_add_box("CeilingBeam_" + str(z), Vector3(0,4.25,z), Vector3(18,0.25,0.35), wood_mat, false)
		_add_box("Lamp_" + str(z), Vector3(0,3.82,z), Vector3(0.7,0.08,0.7), _make_material(Color(0.55,0.57,0.43)), false)
	match index:
		0:
			_add_box("MansionFireplace", Vector3(-15,1.15,1.8), Vector3(3.2,2.3,0.65), metal_mat)
			_add_box("MansionWainscotL", Vector3(-25.8,0.65,-1), Vector3(0.08,1.3,45), wood_mat, false)
			_spawn_model("radio_console_lowpoly", Vector3(14,0,-2), 1.0)
			_spawn_model("wood_crate_lowpoly", Vector3(-21,0,-12), 1.15)
			_spawn_model("wardrobe_lowpoly", Vector3(-7,0,0), 1.0)
		1:
			_spawn_model("hospital_bed_lowpoly", Vector3(-15,0,15), 1.0)
			_spawn_model("hospital_bed_lowpoly", Vector3(15,0,15), 1.0)
			_spawn_model("hospital_bed_lowpoly", Vector3(-15,0,-12), 1.0)
			_spawn_model("medical_cart_lowpoly", Vector3(-19,0,2), 1.0)
			_spawn_model("hospital_screen_lowpoly", Vector3(18.5,0,5), 1.0)
			_spawn_model("server_terminal_lowpoly", Vector3(-19,0,16), 0.85)
			_add_box("NurseStation", Vector3(-19,0.85,19), Vector3(5.5,1.7,1), wall_mat)
		2:
			_add_box("ForestPath", Vector3(0,0.03,1), Vector3(5.5,0.08,49), _make_material(Color(0.26,0.22,0.15),"forest_dirt_pixel"), false)
			_add_box("CabinBody", Vector3(13,1.6,12), Vector3(8,3.2,7), wood_mat)
			_add_box("CabinRoof", Vector3(13,3.8,12), Vector3(9,0.4,8), wall_mat, false)
			_spawn_model("forest_signpost_lowpoly", Vector3(4,0,6), 1.0)
			_spawn_model("fallen_log_lowpoly", Vector3(-12,0,-4), 1.0)
			_spawn_model("wooden_barrel_lowpoly", Vector3(9.4,0,9.5), 0.9)
			for i in range(34):
				var x := sin(float(i)*2.17)*23.0
				var z := cos(float(i)*1.73)*23.0
				if absf(x) < 5 and z < 4: continue
				if Vector2(x,z).distance_to(Vector2(-9,16)) < 3.2: continue
				if Vector2(x,z).distance_to(Vector2(13,12)) < 5.5: continue
				if Vector2(x,z).distance_to(Vector2(4,6)) < 2.5: continue
				_spawn_model("pine_tree_lowpoly", Vector3(x,0,z), randf_range(0.82,1.18))
		3:
			_add_box("TownRoad", Vector3(0,0.02,0), Vector3(9,0.1,52), _make_material(Color(0.14,0.16,0.16),"concrete_floor_pixel"), false)
			_spawn_model("abandoned_car_lowpoly", Vector3(-14,0,5), 1.4)
			_spawn_model("bus_shelter_lowpoly", Vector3(15,0,12), 1.0)
			_spawn_model("street_sign_lowpoly", Vector3(5,0,19), 1.0)
			for z in [-18,-6,7,19]:
				_spawn_model("streetlamp_lowpoly", Vector3(-10,0,z), 1.0)
				_add_box("TownBuilding_" + str(z), Vector3(20,3,z), Vector3(12,6,8), wall_mat)
		4:
			for z in range(-20,21,5):
				_add_box("TunnelSupportL_" + str(z), Vector3(-10,2.5,z), Vector3(0.35,5,0.4), metal_mat)
				_add_box("TunnelSupportR_" + str(z), Vector3(10,2.5,z), Vector3(0.35,5,0.4), metal_mat)
				_spawn_model("valve_assembly_lowpoly", Vector3(-5.7,0,z), 0.85)
			_add_box("TunnelRailL", Vector3(-1.3,0.1,0), Vector3(0.12,0.2,50), metal_mat, false)
			_add_box("TunnelRailR", Vector3(1.3,0.1,0), Vector3(0.12,0.2,50), metal_mat, false)
			_spawn_model("generator_lowpoly", Vector3(15,0,17), 1.15)
		5:
			for z in [-16,-8,0,8,16]:
				_spawn_model("containment_tank_lowpoly", Vector3(-14,0,z), 0.9)
				_spawn_model("server_terminal_lowpoly", Vector3(20,0,z), 1.0)
			_spawn_model("lab_table_lowpoly", Vector3(0,0,7), 1.0)
			_spawn_model("lab_centrifuge_lowpoly", Vector3(13,0,7), 0.9)
			_spawn_model("generator_lowpoly", Vector3(0,0,-13), 1.0)
			_spawn_model("industrial_vent_lowpoly", Vector3(-24.4,0,15), 1.0)
			_add_box("LabCableTray", Vector3(0,3.6,0), Vector3(1,0.18,48), metal_mat, false)
		6:
			_spawn_model("containment_console_lowpoly", Vector3(0,0,-10), 1.0)
			_spawn_model("generator_lowpoly", Vector3(-18,0,-12), 1.0)
			_spawn_model("generator_lowpoly", Vector3(18,0,-12), 1.0)
			for i in range(8):
				var a := float(i)*PI/4.0
				var p := Vector3(sin(a)*12,2.3,7+cos(a)*12)
				_add_cylinder("ContainmentPillar", p, 0.7, 4.6, metal_mat, false)
			_add_cylinder("ContainmentCore", Vector3(0,2,7), 2.2, 4.0, _make_material(Color(0.42,0.68,0.58)), false)

func _spawn_player() -> void:
	player = CharacterBody3D.new()
	player.name = "Lia_Player"
	player.position = Vector3(0,0.1,-19)
	player.rotation.y = PI
	world_root.add_child(player)
	var shape_node := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.33
	capsule.height = 1.8
	shape_node.shape = capsule
	shape_node.position.y = 0.9
	player.add_child(shape_node)
	player_visual = Node3D.new()
	player_visual.name = "VisualRoot"
	player.add_child(player_visual)
	var coat := _make_material(Color(0.22,0.28,0.31))
	var body := MeshInstance3D.new()
	var body_mesh := CapsuleMesh.new()
	body_mesh.radius = 0.31
	body_mesh.height = 1.22
	body_mesh.material = coat
	body.mesh = body_mesh
	body.position.y = 0.87
	player_visual.add_child(body)
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.21
	head_mesh.height = 0.42
	head_mesh.material = _make_material(Color(0.55,0.42,0.32))
	head.mesh = head_mesh
	head.position = Vector3(0,1.62,0)
	player_visual.add_child(head)
	camera = Camera3D.new()
	camera.name = "SurvivalCamera"
	camera.fov = 58.0
	world_root.add_child(camera)
	camera.global_position = player.global_position + Vector3(0,2.05,3.6)
	camera.look_at(player.global_position + Vector3(0,1.25,0), Vector3.UP)
	camera.current = true
	flashlight = SpotLight3D.new()
	flashlight.name = "FlashlightBeam"
	flashlight.position = Vector3(0,-0.03,-0.1)
	flashlight.rotation = Vector3.ZERO
	flashlight.spot_range = 15.0
	flashlight.spot_angle = 54.0
	flashlight.light_energy = 1.35
	flashlight.visible = false
	camera.add_child(flashlight)
	footstep_player = AudioStreamPlayer3D.new()
	footstep_player.name = "Footsteps"
	footstep_player.volume_db = -8.0
	player.add_child(footstep_player)
	respawn_position = player.global_position

func _spawn_chapter_interactables(index: int) -> void:
	var chapter: Dictionary = CHAPTERS[index]
	var item_id: String = chapter["item"]
	var item_name: String = chapter["item_name"]
	var supply_positions := [Vector3(-3.6,0.7,-10), Vector3(3.6,0.7,2), Vector3(0,0.7,17)]
	var station_positions := [Vector3(-3.8,1.0,14), Vector3(3.8,1.0,14), Vector3(0,1.0,-3)]
	var station_labels := ["Painel esquerdo","Painel direito","Terminal central"]
	var supply_color := _make_material(Color(0.75,0.69,0.42))
	var station_color := _make_material(Color(0.27,0.48,0.43))
	for i in range(puzzle_count, 3):
		_create_interactable("Supply_" + str(i), supply_positions[i], item_name, "pickup", {"item_id":item_id,"display_name":item_name}, "sphere", supply_color)
		_create_interactable("Puzzle_" + str(i), station_positions[i], station_labels[i], "station", {"item_id":item_id}, "box", station_color)
	_create_interactable("ExitDoor", Vector3(0,1.2,24.5), "Porta de saída", "door", {}, "box", _make_material(Color(0.35,0.23,0.14)))
	_create_interactable("StoryDocument", Vector3(8,0.7,-5), "Documento importante", "document", {"title":"Registro " + chapter["id"],"body":DOCUMENTS[index]}, "box", _make_material(Color(0.72,0.68,0.52)))
	_create_interactable("ChapterNPC", Vector3(7,0.1,6), NPC_NAMES[index], "npc", {"dialogue":NPC_LINES[index]}, "box", _make_material(Color(0.25,0.34,0.38)))
	_create_interactable("HidingSpot", Vector3(-7,0.1,0), "Armário para se esconder", "hide", {}, "box", _make_material(Color(0.24,0.18,0.12)))
	_create_interactable("MedkitPickup", Vector3(8,0.7,-13), "Kit médico", "pickup", {"item_id":"MEDKIT","display_name":"Kit médico"}, "sphere", _make_material(Color(0.66,0.35,0.32)))
	_create_interactable("BatteryPickup", Vector3(-8,0.7,8), "Bateria", "pickup", {"item_id":"BATTERY","display_name":"Bateria"}, "sphere", _make_material(Color(0.55,0.68,0.73)))
	_create_interactable("BandagePickup", Vector3(5,0.7,18), "Curativo", "pickup", {"item_id":"BANDAGE","display_name":"Curativo"}, "sphere", _make_material(Color(0.76,0.72,0.61)))
	_add_label3d("SAÍDA", Vector3(0,3.7,24.5), Color(0.76,0.82,0.72))

func _create_interactable(node_name: String, pos: Vector3, display_label: String, kind: String, data: Dictionary, shape_kind: String, material: Material) -> Node3D:
	var node := Node3D.new()
	node.name = node_name
	node.position = pos
	node.add_to_group("interactable")
	node.set_meta("kind", kind)
	node.set_meta("display_label", display_label)
	for key in data:
		node.set_meta(key, data[key])
	world_root.add_child(node)
	var mesh_instance := MeshInstance3D.new()
	if shape_kind == "sphere":
		var sphere := SphereMesh.new()
		sphere.radius = 0.38
		sphere.height = 0.76
		mesh_instance.mesh = sphere
	elif shape_kind == "cylinder":
		var cylinder := CylinderMesh.new()
		cylinder.top_radius = 0.42
		cylinder.bottom_radius = 0.42
		cylinder.height = 0.8
		mesh_instance.mesh = cylinder
	else:
		var box := BoxMesh.new()
		box.size = Vector3(0.85,0.85,0.55)
		mesh_instance.mesh = box
	mesh_instance.material_override = material
	node.add_child(mesh_instance)
	var label := Label3D.new()
	label.text = display_label
	label.position.y = 0.78
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.font_size = 32
	label.pixel_size = 0.0035
	label.modulate = Color(0.83,0.88,0.81)
	node.add_child(label)
	return node

func _spawn_enemy(index: int) -> void:
	enemy = CharacterBody3D.new()
	enemy.name = "TheListener"
	enemy.position = Vector3(0,0,13)
	world_root.add_child(enemy)
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.48
	capsule.height = 2.6
	collision.shape = capsule
	collision.position.y = 1.25
	enemy.add_child(collision)
	var visual := Node3D.new()
	enemy.add_child(visual)
	var body := MeshInstance3D.new()
	var body_mesh := CapsuleMesh.new()
	body_mesh.radius = 0.44
	body_mesh.height = 2.3
	body_mesh.material = _make_material(Color(0.12,0.15,0.14))
	body.mesh = body_mesh
	body.position.y = 1.22
	visual.add_child(body)
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.34
	head_mesh.height = 0.65
	head_mesh.material = _make_material(Color(0.17,0.2,0.18))
	head.mesh = head_mesh
	head.position = Vector3(0,2.25,0.08)
	visual.add_child(head)
	for x in [-0.13,0.13]:
		var eye := MeshInstance3D.new()
		var eye_mesh := SphereMesh.new()
		eye_mesh.radius = 0.055
		eye_mesh.height = 0.11
		eye_mesh.material = _make_material(Color(0.72,0.79,0.65))
		eye.mesh = eye_mesh
		eye.position = Vector3(x,2.28,-0.2)
		visual.add_child(eye)
	enemy_patrol_points = [Vector3(-4,0,12),Vector3(4,0,12),Vector3(4,0,21),Vector3(-4,0,21)]
	enemy_patrol_index = 0
	enemy_state = "patrol"
	enemy_state_timer = 0.0
	enemy_last_seen = 0.0
	var chase_speeds := [1.95,1.82,2.15,2.0,2.28,2.38,2.5]
	enemy_speed = [0.95,1.05,1.28,1.12,1.2,1.32,1.48][index]
	enemy.set_meta("chase_speed", chase_speeds[index])

func _update_enemy(delta: float) -> void:
	if not is_instance_valid(enemy) or not is_instance_valid(player) or player_hidden:
		return
	var now := float(Time.get_ticks_msec()) / 1000.0
	var distance := enemy.global_position.distance_to(player.global_position)
	var to_player := (player.global_position - enemy.global_position).normalized()
	var forward := -enemy.global_basis.z
	var view_distance: float = [9.5,12.0,10.0,13.5,9.0,14.0,15.0][chapter_index]
	var archetype := "listener" if chapter_index in [0,2,4] else ("hunter" if chapter_index in [3,6] else "watcher")
	if archetype == "watcher": view_distance *= 1.18
	if archetype == "hunter": view_distance *= 1.08
	var sees: bool = distance < view_distance and forward.dot(to_player) > (0.2 if archetype == "hunter" else 0.42)
	if is_running and distance < view_distance * 1.45:
		sees = true
	if sees:
		enemy_state = "chase"
		enemy_last_seen = now
		enemy.set_meta("last_known", player.global_position)
	elif enemy_state == "chase" and now - enemy_last_seen > 4.0:
		enemy_state = "search"
		enemy_state_timer = 3.5
	var target := enemy.global_position
	var speed := enemy_speed
	match enemy_state:
		"patrol":
			target = enemy_patrol_points[enemy_patrol_index]
			if enemy.global_position.distance_to(target) < 0.7:
				enemy_patrol_index = (enemy_patrol_index + 1) % enemy_patrol_points.size()
				target = enemy_patrol_points[enemy_patrol_index]
		"investigate":
			target = player.global_position if distance < 12.0 else enemy.global_position + forward * 2.0
			speed *= 1.12
			enemy_state_timer -= delta
			if enemy_state_timer <= 0.0:
				enemy_state = "search"
				enemy_state_timer = 3.0
		"chase":
			target = enemy.get_meta("last_known", player.global_position)
			speed = float(enemy.get_meta("chase_speed", 2.0))
		"search":
			enemy_state_timer -= delta
			enemy.rotation.y += delta * 0.55
			if enemy_state_timer <= 0.0:
				enemy_state = "patrol"
		"return":
			target = enemy_patrol_points[enemy_patrol_index]
			if enemy.global_position.distance_to(target) < 1.0:
				enemy_state = "patrol"
	if enemy_state in ["patrol","investigate","chase","return"]:
		var direction := target - enemy.global_position
		direction.y = 0
		if direction.length() > 0.35:
			direction = direction.normalized()
			enemy.velocity.x = direction.x * speed
			enemy.velocity.z = direction.z * speed
			enemy.look_at(Vector3(target.x, enemy.global_position.y, target.z), Vector3.UP)
		else:
			enemy.velocity.x = 0
			enemy.velocity.z = 0
		enemy.move_and_slide()
	if enemy_state == "chase" and distance < 1.35 and now >= enemy_next_contact:
		enemy_next_contact = now + 2.0
		player_health = maxf(0.0, player_health - 18.0)
		_show_message("A criatura alcançou Lia. Recue e procure um esconderijo.")
		if player_health <= 0.0:
			_respawn_player()

func _respawn_player() -> void:
	player_health = 65.0
	player_stamina = 55.0
	player.global_position = respawn_position
	player.velocity = Vector3.ZERO
	enemy.global_position = Vector3(0,0,13)
	enemy_state = "patrol"
	_show_message("Lia recuperou o fôlego no último ponto seguro.")
	_save_game()

func _closest_interactable() -> Node3D:
	if not is_instance_valid(player):
		return null
	var best: Node3D = null
	var best_distance := 2.9
	for node in get_tree().get_nodes_in_group("interactable"):
		if not is_instance_valid(node) or not node.visible:
			continue
		var distance := player.global_position.distance_to(node.global_position)
		if distance < best_distance:
			best_distance = distance
			best = node
	return best

func _update_interact_hint() -> void:
	if not is_instance_valid(hint_label):
		return
	if player_hidden:
		hint_label.text = "USAR • SAIR DO ESCONDERIJO"
		return
	var target := _closest_interactable()
	if target == null:
		hint_label.text = ""
	else:
		hint_label.text = "E / USAR  •  " + str(target.get_meta("display_label","Interagir"))

func _interact() -> void:
	if game_mode != "playing" or is_instance_valid(active_modal):
		return
	if player_hidden:
		player_hidden = false
		player.visible = true
		player.global_position = Vector3(-7,0.1,1.4)
		_show_message("Você saiu do esconderijo.")
		return
	var target := _closest_interactable()
	if target == null:
		_show_message("Não há nada ao alcance.")
		return
	var kind := str(target.get_meta("kind",""))
	match kind:
		"pickup":
			var id := str(target.get_meta("item_id",""))
			var display_name := str(target.get_meta("display_name",id))
			inventory[id] = int(inventory.get(id,0)) + 1
			target.queue_free()
			_show_message(display_name + " adicionado ao inventário.")
			_play_sound("pickup_soft", false)
			_save_game()
		"station":
			var id := str(target.get_meta("item_id",""))
			if int(inventory.get(id,0)) <= 0:
				_show_message("Você precisa encontrar: " + str(CHAPTERS[chapter_index]["item_name"]) + ".")
			else:
				inventory[id] = int(inventory[id]) - 1
				if int(inventory[id]) <= 0: inventory.erase(id)
				puzzle_count += 1
				target.queue_free()
				_play_sound("switch_click", false)
				if puzzle_count >= 3:
					_show_message("Sistema restaurado. A saída está liberada.")
				else:
					_show_message("Mecanismo ativado: " + str(puzzle_count) + "/3.")
				_save_game()
		"door":
			if puzzle_count >= 3:
				_advance_chapter()
			else:
				_show_message("A saída está bloqueada. Restaure o sistema primeiro.")
		"document":
			var title := str(target.get_meta("title","Documento"))
			var body := str(target.get_meta("body",""))
			var entry := title + "\n" + body
			if not journal_entries.has(entry):
				journal_entries.append(entry)
			_show_modal(title, body, "FECHAR", _close_modal)
			_save_game()
		"npc":
			_show_modal(str(target.get_meta("display_label","Sobrevivente")), str(target.get_meta("dialogue","")), "FECHAR", _close_modal)
		"hide":
			player_hidden = true
			player.visible = false
			_show_message("Você está escondida. A criatura não consegue vê-la aqui.")
		_:
			_show_message("Nada acontece.")

func _advance_chapter() -> void:
	if chapter_index >= 6:
		_build_epilogue()
		return
	chapter_index += 1
	puzzle_count = 0
	player_health = minf(100.0, player_health + 25.0)
	player_stamina = 100.0
	flashlight_battery = minf(100.0, flashlight_battery + 12.0)
	_build_chapter()

func _show_inventory() -> void:
	var lines := ["Itens carregados:"]
	if inventory.is_empty():
		lines.append("Inventário vazio.")
	else:
		for id in inventory.keys():
			lines.append(str(id) + "  × " + str(inventory[id]))
	_show_modal("INVENTÁRIO", "\n".join(lines), "FECHAR", _close_modal)
	var buttons := _modal_button_container()
	if buttons:
		_add_menu_button(buttons, "USAR CURA", _use_healing_item)
		_add_menu_button(buttons, "RECARREGAR LANTERNA", _recharge_flashlight)
		_add_menu_button(buttons, "FABRICAR KIT (2 CURATIVOS)", _craft_medkit)

func _use_healing_item() -> void:
	if player_health >= 100.0:
		_show_message("A saúde já está completa.")
		return
	var id := "MEDKIT" if int(inventory.get("MEDKIT",0)) > 0 else ("BANDAGE" if int(inventory.get("BANDAGE",0)) > 0 else "")
	if id == "":
		_show_message("Você não possui itens de cura.")
		return
	inventory[id] = int(inventory[id]) - 1
	if int(inventory[id]) <= 0: inventory.erase(id)
	player_health = minf(100.0, player_health + (55.0 if id == "MEDKIT" else 28.0))
	_close_modal()
	_show_message("Item utilizado. Saúde recuperada.")
	_save_game()

func _recharge_flashlight() -> void:
	if flashlight_battery >= 99.0 or int(inventory.get("BATTERY",0)) <= 0:
		_show_message("Não há bateria disponível ou a lanterna já está carregada.")
		return
	inventory["BATTERY"] = int(inventory["BATTERY"]) - 1
	if int(inventory["BATTERY"]) <= 0: inventory.erase("BATTERY")
	flashlight_battery = minf(100.0, flashlight_battery + 42.0)
	_close_modal()
	_show_message("Lanterna recarregada.")
	_save_game()

func _craft_medkit() -> void:
	if int(inventory.get("BANDAGE",0)) < 2:
		_show_message("São necessários dois curativos.")
		return
	inventory["BANDAGE"] = int(inventory["BANDAGE"]) - 2
	if int(inventory["BANDAGE"]) <= 0: inventory.erase("BANDAGE")
	inventory["MEDKIT"] = int(inventory.get("MEDKIT",0)) + 1
	_close_modal()
	_show_message("Kit médico fabricado.")
	_save_game()

func _show_journal() -> void:
	var body := "DIÁRIO DE LIA\n\n"
	if journal_entries.is_empty():
		body += "Nenhum documento foi encontrado. Explore os ambientes e procure registros."
	else:
		body += "\n\n".join(journal_entries)
	_show_modal("DIÁRIO", body, "FECHAR", _close_modal)

func _show_map() -> void:
	var chapter: Dictionary = CHAPTERS[chapter_index]
	var body := "LOCAL: " + str(chapter["title"]) + "\n\n"
	body += "ENTRADA  →  ITENS  →  TERMINAIS  →  SAÍDA\n\n"
	body += "Objetivo: " + str(chapter["objective"]) + "\n"
	body += "Terminais ativados: " + str(puzzle_count) + "/3\n"
	body += "Dica: documentos e sobreviventes podem revelar informações úteis."
	_show_modal("MAPA E OBJETIVO", body, "FECHAR", _close_modal)

func _show_pause_menu() -> void:
	_show_modal("PAUSADO", "A jornada está pausada.", "CONTINUAR", _close_modal)
	var buttons := _modal_button_container()
	if buttons:
		_add_menu_button(buttons, "SALVAR PARTIDA", _save_and_close_modal)
		_add_menu_button(buttons, "VOLTAR AO MENU", _show_main_menu)

func _save_and_close_modal() -> void:
	_save_game()
	_close_modal()
	_show_message("Partida salva.")

func _build_game_hud() -> void:
	_clear_ui()
	var size := get_viewport().get_visible_rect().size
	var stats := _make_panel(ui_root, Vector2(18,18), Vector2(285,142))
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 4)
	stats.add_child(col)
	_add_label(col, "LIA NOGUEIRA", 16, Color(0.8,0.85,0.79))
	_add_label(col, "SAÚDE", 11, Color(0.78,0.72,0.68))
	health_bar = ProgressBar.new()
	health_bar.max_value = 100
	health_bar.custom_minimum_size = Vector2(255,14)
	col.add_child(health_bar)
	_add_label(col, "RESISTÊNCIA", 11, Color(0.72,0.78,0.73))
	stamina_bar = ProgressBar.new()
	stamina_bar.max_value = 100
	stamina_bar.custom_minimum_size = Vector2(255,12)
	col.add_child(stamina_bar)
	_add_label(col, "BATERIA DA LANTERNA", 11, Color(0.72,0.78,0.73))
	battery_bar = ProgressBar.new()
	battery_bar.max_value = 100
	battery_bar.custom_minimum_size = Vector2(255,12)
	col.add_child(battery_bar)
	var chapter: Dictionary = CHAPTERS[chapter_index]
	var objective_panel := _make_panel(ui_root, Vector2(size.x*0.5-245,18), Vector2(490,70))
	var objective_col := VBoxContainer.new()
	objective_panel.add_child(objective_col)
	_add_label(objective_col, str(chapter["title"]), 16, Color(0.82,0.86,0.79))
	objective_label = _add_label(objective_col, str(chapter["objective"]) + " (" + str(puzzle_count) + "/3)", 13, Color(0.75,0.79,0.73))
	status_label = _add_label(ui_root, "", 12, Color(0.64,0.73,0.68))
	status_label.position = Vector2(size.x-290,18)
	status_label.size = Vector2(270,38)
	hint_label = _add_label(ui_root, "", 16, Color(0.94,0.88,0.69))
	hint_label.position = Vector2(size.x*0.5-280,size.y-92)
	hint_label.size = Vector2(560,34)
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_label = _add_label(ui_root, "", 15, Color(0.9,0.91,0.83))
	message_label.position = Vector2(size.x*0.5-330,size.y-135)
	message_label.size = Vector2(660,36)
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_build_touch_controls(size)
	_update_hud()

func _build_touch_controls(size: Vector2) -> void:
	_add_hold_button("↑", "move_forward", Vector2(82,size.y-214), Vector2(66,62))
	_add_hold_button("↓", "move_back", Vector2(82,size.y-78), Vector2(66,62))
	_add_hold_button("←", "move_left", Vector2(12,size.y-146), Vector2(66,62))
	_add_hold_button("→", "move_right", Vector2(152,size.y-146), Vector2(66,62))
	var right_x := size.x - 300
	_add_hold_button("CORRER", "sprint", Vector2(right_x,size.y-155), Vector2(92,52))
	_add_hold_button("AGACHAR", "crouch", Vector2(right_x+98,size.y-155), Vector2(92,52))
	_add_action_button("USAR", Vector2(right_x+196,size.y-155), Vector2(92,52), _interact)
	_add_action_button("LANTERNA", Vector2(right_x,size.y-96), Vector2(92,48), _toggle_flashlight)
	_add_action_button("BOLSA", Vector2(right_x+98,size.y-96), Vector2(92,48), _show_inventory)
	_add_action_button("DIÁRIO", Vector2(right_x+196,size.y-96), Vector2(92,48), _show_journal)
	_add_action_button("MAPA", Vector2(right_x+98,size.y-42), Vector2(92,38), _show_map)
	_add_action_button("PAUSA", Vector2(right_x+196,size.y-42), Vector2(92,38), _show_pause_menu)
	_add_action_button("CÂMERA", Vector2(right_x,size.y-42), Vector2(92,38), _switch_camera)

func _switch_camera() -> void:
	first_person = not first_person
	_show_message("Câmera alterada.")

func _add_hold_button(text_value: String, action: String, pos: Vector2, button_size: Vector2) -> void:
	var button := Button.new()
	button.text = text_value
	button.position = pos
	button.size = button_size
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 15)
	button.modulate = Color(0.82,0.88,0.84,0.92)
	ui_root.add_child(button)
	button.button_down.connect(_set_virtual_action.bind(action,true))
	button.button_up.connect(_set_virtual_action.bind(action,false))

func _set_virtual_action(action: String, value: bool) -> void:
	virtual_actions[action] = value

func _add_action_button(text_value: String, pos: Vector2, button_size: Vector2, callback: Callable) -> void:
	var button := Button.new()
	button.text = text_value
	button.position = pos
	button.size = button_size
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 13)
	button.modulate = Color(0.82,0.88,0.84,0.92)
	ui_root.add_child(button)
	button.pressed.connect(callback)

func _update_hud() -> void:
	if is_instance_valid(health_bar): health_bar.value = player_health
	if is_instance_valid(stamina_bar): stamina_bar.value = player_stamina
	if is_instance_valid(battery_bar): battery_bar.value = flashlight_battery
	if is_instance_valid(objective_label):
		objective_label.text = str(CHAPTERS[chapter_index]["objective"]) + " (" + str(puzzle_count) + "/3)"
	if is_instance_valid(status_label):
		var state := "ESCONDIDA" if player_hidden else ("PERSEGUIÇÃO" if enemy_state == "chase" else "EXPLORAÇÃO")
		status_label.text = state + "  •  " + ("LANTERNA LIGADA" if flashlight_on else "LANTERNA DESLIGADA")

func _show_message(text_value: String) -> void:
	if not is_instance_valid(message_label):
		return
	message_label.text = text_value
	message_timer = 4.0

func _show_modal(title_text: String, body_text: String, button_text: String, callback: Callable) -> void:
	if is_instance_valid(active_modal):
		active_modal.queue_free()
	active_modal = Control.new()
	active_modal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui_root.add_child(active_modal)
	var shade := ColorRect.new()
	shade.color = Color(0,0,0,0.72)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	active_modal.add_child(shade)
	var size := get_viewport().get_visible_rect().size
	var panel := _make_panel(active_modal, Vector2(size.x*0.5-260,size.y*0.5-210), Vector2(520,420))
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	panel.add_child(col)
	_add_title(col, title_text, 22)
	var body := _add_label(col, body_text, 15, Color(0.82,0.85,0.8))
	body.custom_minimum_size = Vector2(470,230)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_add_menu_button(col, button_text, callback)
	if active_modal:
		active_modal.set_meta("button_container", col)

func _modal_button_container() -> VBoxContainer:
	if not is_instance_valid(active_modal):
		return null
	return active_modal.get_meta("button_container", null) as VBoxContainer

func _close_modal() -> void:
	if is_instance_valid(active_modal):
		active_modal.queue_free()
	active_modal = null
	_update_hud()

func _make_panel(parent: Control, pos: Vector2, panel_size: Vector2) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.position = pos
	panel.size = panel_size
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.035,0.05,0.052,0.94)
	style.border_color = Color(0.35,0.43,0.39,0.95)
	style.set_border_width_all(2)
	style.set_corner_radius_all(5)
	style.content_margin_left = 18
	style.content_margin_right = 18
	style.content_margin_top = 16
	style.content_margin_bottom = 16
	panel.add_theme_stylebox_override("panel", style)
	parent.add_child(panel)
	return panel

func _add_title(parent: Control, value: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = value
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color(0.83,0.88,0.81))
	parent.add_child(label)
	return label

func _add_label(parent: Control, value: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(label)
	return label

func _add_menu_button(parent: Control, value: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = value
	button.custom_minimum_size = Vector2(380,42)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 16)
	button.pressed.connect(callback)
	parent.add_child(button)
	return button

func _clear_ui() -> void:
	if not is_instance_valid(ui_root):
		return
	for child in ui_root.get_children():
		child.queue_free()
	active_modal = null
	health_bar = null
	stamina_bar = null
	battery_bar = null
	objective_label = null
	status_label = null
	hint_label = null
	message_label = null

func _clear_world() -> void:
	if is_instance_valid(world_root):
		remove_child(world_root)
		world_root.queue_free()
	world_root = Node3D.new()
	world_root.name = "World"
	add_child(world_root)
	ambient_player = null
	footstep_player = null
	flashlight = null

func _setup_environment(fog_color: Color, fog_density: float) -> void:
	var world_environment := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = fog_color
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.22,0.24,0.23)
	environment.ambient_light_energy = 0.42
	environment.fog_enabled = true
	environment.fog_light_color = fog_color
	environment.fog_density = fog_density
	world_environment.environment = environment
	world_root.add_child(world_environment)

func _add_directional_light(energy: float) -> void:
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(38,-28,0)
	light.light_energy = energy
	light.shadow_enabled = false
	world_root.add_child(light)

func _make_material(color: Color, texture_name: String = "") -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.92
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	if texture_name != "":
		var path := "res://Assets/Textures/" + texture_name + ".png"
		if ResourceLoader.exists(path):
			material.albedo_texture = load(path)
	return material

func _add_box(node_name: String, pos: Vector3, size: Vector3, material: Material, collision: bool = true) -> Node3D:
	var parent: Node3D
	if collision:
		var body := StaticBody3D.new()
		body.name = node_name
		world_root.add_child(body)
		var shape_node := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		shape_node.shape = shape
		body.add_child(shape_node)
		parent = body
	else:
		parent = Node3D.new()
		parent.name = node_name
		world_root.add_child(parent)
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = material
	mesh_instance.mesh = mesh
	parent.add_child(mesh_instance)
	parent.position = pos
	return parent

func _add_cylinder(node_name: String, pos: Vector3, radius: float, height: float, material: Material, collision: bool = true) -> Node3D:
	var parent := Node3D.new()
	parent.name = node_name
	world_root.add_child(parent)
	var mesh_instance := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.material = material
	mesh_instance.mesh = mesh
	parent.add_child(mesh_instance)
	parent.position = pos
	if collision:
		var shape_node := CollisionShape3D.new()
		var shape := CylinderShape3D.new()
		shape.radius = radius
		shape.height = height
		shape_node.shape = shape
		parent.add_child(shape_node)
	return parent

func _spawn_model(model_name: String, pos: Vector3, scale_value: float) -> Node3D:
	var path := "res://Assets/Models/" + model_name + ".obj"
	var instance: Node3D = null
	if ResourceLoader.exists(path):
		var resource = load(path)
		if resource is PackedScene:
			instance = resource.instantiate() as Node3D
		elif resource is Mesh:
			var mesh_instance := MeshInstance3D.new()
			mesh_instance.mesh = resource
			instance = mesh_instance
	if instance == null:
		instance = Node3D.new()
		var fallback := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(1.2,1.2,1.2)
		box.material = _make_material(Color(0.28,0.31,0.29))
		fallback.mesh = box
		instance.add_child(fallback)
	instance.name = model_name
	instance.position = pos
	instance.scale = Vector3.ONE * scale_value
	world_root.add_child(instance)
	return instance

func _add_label3d(value: String, pos: Vector3, color: Color) -> void:
	var label := Label3D.new()
	label.text = value
	label.position = pos
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.modulate = color
	label.font_size = 36
	label.pixel_size = 0.004
	world_root.add_child(label)

func _spawn_chapter_audio() -> void:
	var path := "res://Assets/Audio/ambience_loop.wav"
	if not ResourceLoader.exists(path):
		return
	ambient_player = AudioStreamPlayer.new()
	ambient_player.stream = load(path)
	ambient_player.volume_db = -16.0
	world_root.add_child(ambient_player)
	ambient_player.play()

func _play_sound(sound_name: String, spatial: bool) -> void:
	var path := "res://Assets/Audio/" + sound_name + ".wav"
	if not ResourceLoader.exists(path):
		return
	var stream = load(path)
	if spatial and is_instance_valid(footstep_player):
		footstep_player.stream = stream
		footstep_player.play()
	elif is_instance_valid(ambient_player):
		var one_shot := AudioStreamPlayer.new()
		one_shot.stream = stream
		one_shot.volume_db = -7.0
		world_root.add_child(one_shot)
		one_shot.finished.connect(one_shot.queue_free)
		one_shot.play()

func _has_recoverable_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH) or FileAccess.file_exists(SAVE_PATH + ".bak")

func _read_save_file(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
	if parsed is Dictionary and int(parsed.get("version",0)) >= 1:
		return parsed
	return {}

func _load_save_data() -> Dictionary:
	var data := _read_save_file(SAVE_PATH)
	if not data.is_empty():
		return data
	data = _read_save_file(SAVE_PATH + ".bak")
	if not data.is_empty():
		_show_message("Gravação principal inválida; backup recuperado.")
	return data

func _save_game() -> void:
	if game_mode != "playing":
		return
	var data := {
		"version": 1,
		"chapter_index": chapter_index,
		"puzzle_count": puzzle_count,
		"health": player_health,
		"stamina": player_stamina,
		"flashlight_battery": flashlight_battery,
		"inventory": inventory,
		"journal": journal_entries,
		"saved_at": Time.get_datetime_string_from_system()
	}
	if FileAccess.file_exists(SAVE_PATH):
		var old_text := FileAccess.get_file_as_string(SAVE_PATH)
		if old_text != "":
			var backup := FileAccess.open(SAVE_PATH + ".bak", FileAccess.WRITE)
			if backup:
				backup.store_string(old_text)
				backup.close()
	var temp := FileAccess.open(SAVE_PATH + ".tmp", FileAccess.WRITE)
	if temp == null:
		_show_message("Não foi possível salvar nesta pasta.")
		return
	temp.store_string(JSON.stringify(data, "\t"))
	temp.close()
	var rename_error := DirAccess.rename_absolute(ProjectSettings.globalize_path(SAVE_PATH + ".tmp"), ProjectSettings.globalize_path(SAVE_PATH))
	if rename_error != OK:
		var output := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
		if output:
			output.store_string(JSON.stringify(data, "\t"))
			output.close()

func _show_campaign_info_button() -> void:
	_show_campaign_info()
