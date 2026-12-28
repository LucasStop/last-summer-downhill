extends GdUnitTestSuite
## US-05: jogar sozinho sem internet. A ladeira abre direto, sem menu, sem addon da
## Epic e sem credencial, e o carrinho desce da largada à chegada.

const MAIN_SCENE: String = "res://game/main.tscn"
const LADEIRAS: Array[String] = [
	"rua_de_casa",
	"ladeira_da_escola",
	"montanha_de_neve",
	"olinda",
	"ouro_preto",
	"vulcao",
]
const LIMITE_PASSOS: int = 60 * 600


func _descer(main: Node) -> Descida:
	var descida: Descida = main.descida
	while not descida.chegou and descida.passos < LIMITE_PASSOS:
		main.avancar(Piloto.virar(descida.carrinho), false)
	return descida


func test_abre_direto_na_ladeira_e_chega() -> void:
	var runner: GdUnitSceneRunner = scene_runner(MAIN_SCENE)
	await runner.simulate_frames(1)
	var main: Node = runner.scene()
	assert_str(main.descida.ladeira.nome).is_equal("Rua de casa")
	var descida: Descida = _descer(main)
	assert_bool(descida.chegou).is_true()
	await runner.simulate_frames(1)
	assert_str(main.texto_painel()).contains("CHEGOU")


func test_toda_ladeira_abre_e_chega_na_cena() -> void:
	var runner: GdUnitSceneRunner = scene_runner(MAIN_SCENE)
	await runner.simulate_frames(1)
	var main: Node = runner.scene()
	for nome: String in LADEIRAS:
		main.comecar(nome, "medio")
		assert_bool(_descer(main).chegou).override_failure_message(nome).is_true()


func test_nada_da_rede_nem_da_epic_e_carregado() -> void:
	var runner: GdUnitSceneRunner = scene_runner(MAIN_SCENE)
	await runner.simulate_frames(2)
	for no: Node in runner.scene().find_children("*", "", true, false):
		var script: Script = no.get_script() as Script
		if script:
			assert_str(script.resource_path).not_contains("res://net/")
	var main: Node = runner.scene()
	assert_object(main.session).is_null()
	assert_object(main.room).is_null()
	# A sala da Epic só é carregada pelo caminho, no modo online.
	assert_str(FileAccess.get_file_as_string("res://game/main.gd")).not_contains("EosRoom")
	var projeto: String = FileAccess.get_file_as_string("res://project.godot")
	assert_str(projeto).not_contains("epic-online-services-godot/plugin")
	assert_str(projeto).not_contains("credentials/")
	for autoload: String in ProjectSettings.get_property_list().map(
		func(p: Dictionary) -> String: return p.name
	):
		assert_str(autoload).not_contains("autoload/Eos")


func test_carrinho_desenhado_segue_a_conta() -> void:
	var runner: GdUnitSceneRunner = scene_runner(MAIN_SCENE)
	await runner.simulate_frames(1)
	var main: Node = runner.scene()
	for i: int in 600:
		main.avancar(0.0, false)
	await runner.simulate_frames(1)
	var esperado: Vector3 = main.pista.transformar(main.descida.carrinho.distancia, 0.0).origin
	var carrinho: Node3D = runner.find_child("Carrinho")
	assert_float(carrinho.global_position.distance_to(esperado)).is_less(0.5)


func test_piloto_pela_fisica_anda() -> void:
	var runner: GdUnitSceneRunner = scene_runner(MAIN_SCENE)
	var main: Node = runner.scene()
	main.piloto = true
	await runner.simulate_frames(120)
	assert_int(main.descida.passos).is_greater(0)
	assert_float(main.descida.carrinho.distancia).is_greater(0.0)
