extends GdUnitTestSuite
## O projeto importa e a cena principal abre sem erro.

const MAIN_SCENE: String = "res://game/main.tscn"


func test_cena_principal_configurada() -> void:
	assert_str(ProjectSettings.get_setting("application/run/main_scene")).is_equal(MAIN_SCENE)


func test_cena_principal_abre() -> void:
	var runner: GdUnitSceneRunner = scene_runner(MAIN_SCENE)
	await runner.simulate_frames(2)
	assert_object(runner.scene()).is_not_null()
	assert_object(runner.find_child("Carrinho")).is_not_null()


func test_versao_definida() -> void:
	assert_str(ProjectSettings.get_setting("application/config/version")).is_not_empty()
