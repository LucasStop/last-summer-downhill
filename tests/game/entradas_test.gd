extends GdUnitTestSuite
## Entradas: cada ação da seção 5 do GDD responde no teclado e no controle.

const MAIN_SCENE: String = "res://game/main.tscn"
const ACOES_DO_CONTROLE: Array[StringName] = [
	&"virar_esquerda", &"virar_direita", &"frear", &"jogar", &"olhar_tras", &"pausar", &"pegar"
]


func before() -> void:
	Controls.register()


func after_test() -> void:
	for acao: StringName in Controls.KEYS:
		Input.action_release(acao)


func _tecla(key: Key) -> InputEventKey:
	var event: InputEventKey = InputEventKey.new()
	event.physical_keycode = key
	event.pressed = true
	return event


func _botao(button: JoyButton) -> InputEventJoypadButton:
	var event: InputEventJoypadButton = InputEventJoypadButton.new()
	event.device = 0
	event.button_index = button
	event.pressed = true
	return event


func _eixo(axis: JoyAxis, valor: float) -> InputEventJoypadMotion:
	var event: InputEventJoypadMotion = InputEventJoypadMotion.new()
	event.device = 0
	event.axis = axis
	event.axis_value = valor
	return event


func test_teclas_do_gdd() -> void:
	assert_bool(InputMap.event_is_action(_tecla(KEY_A), &"virar_esquerda")).is_true()
	assert_bool(InputMap.event_is_action(_tecla(KEY_D), &"virar_direita")).is_true()
	assert_bool(InputMap.event_is_action(_tecla(KEY_S), &"frear")).is_true()
	assert_bool(InputMap.event_is_action(_tecla(KEY_SPACE), &"frear")).is_true()
	assert_bool(InputMap.event_is_action(_tecla(KEY_E), &"jogar")).is_true()
	assert_bool(InputMap.event_is_action(_tecla(KEY_Q), &"olhar_tras")).is_true()
	assert_bool(InputMap.event_is_action(_tecla(KEY_ESCAPE), &"pausar")).is_true()
	assert_bool(InputMap.event_is_action(_tecla(KEY_SPACE), &"pegar")).is_true()


func test_controle_do_gdd() -> void:
	assert_bool(InputMap.event_is_action(_eixo(JOY_AXIS_LEFT_X, -0.8), &"virar_esquerda")).is_true()
	assert_bool(InputMap.event_is_action(_eixo(JOY_AXIS_LEFT_X, 0.8), &"virar_direita")).is_true()
	assert_bool(InputMap.event_is_action(_eixo(JOY_AXIS_TRIGGER_LEFT, 0.9), &"frear")).is_true()
	assert_bool(InputMap.event_is_action(_botao(JOY_BUTTON_A), &"jogar")).is_true()
	assert_bool(InputMap.event_is_action(_botao(JOY_BUTTON_Y), &"olhar_tras")).is_true()
	assert_bool(InputMap.event_is_action(_botao(JOY_BUTTON_START), &"pausar")).is_true()
	assert_bool(InputMap.event_is_action(_botao(JOY_BUTTON_A), &"pegar")).is_true()


func test_toda_acao_tem_teclado_e_controle() -> void:
	for acao: StringName in ACOES_DO_CONTROLE:
		var teclado: bool = false
		var controle: bool = false
		for event: InputEvent in InputMap.action_get_events(acao):
			teclado = teclado or event is InputEventKey
			controle = controle or event is InputEventJoypadButton
			controle = controle or event is InputEventJoypadMotion
		assert_bool(teclado and controle).override_failure_message(str(acao)).is_true()


func test_virar_na_cena_vai_para_o_lado() -> void:
	var runner: GdUnitSceneRunner = scene_runner(MAIN_SCENE)
	var main: Node = runner.scene()
	main.descida.carrinho.velocidade = 8.0
	Input.action_press(&"virar_direita")
	await runner.simulate_frames(30)
	assert_float(main.descida.carrinho.desvio).is_greater(0.0)


func test_frear_na_cena_tira_velocidade() -> void:
	var runner: GdUnitSceneRunner = scene_runner(MAIN_SCENE)
	var main: Node = runner.scene()
	main.descida.carrinho.velocidade = 10.0
	Input.action_press(&"frear")
	await runner.simulate_frames(60)
	assert_float(main.descida.carrinho.velocidade).is_less(8.0)


func test_soltar_tudo_para_de_virar() -> void:
	Input.action_press(&"virar_esquerda")
	assert_float(Controls.virar()).is_less(0.0)
	Input.action_release(&"virar_esquerda")
	assert_float(Controls.virar()).is_equal(0.0)
	assert_bool(Controls.frear()).is_false()
