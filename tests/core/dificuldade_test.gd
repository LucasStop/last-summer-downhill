extends GdUnitTestSuite
## Dificuldade: números do GDD nos três arquivos de dados.

const ESPERADO: Dictionary[String, Array] = {
	"facil": [9.0, 8],
	"medio": [7.0, 6],
	"dificil": [5.0, 4],
}


func test_tres_dificuldades_com_os_numeros_do_gdd() -> void:
	for nome: String in ESPERADO:
		var dificuldade: Dificuldade = load("res://data/dificuldades/%s.tres" % nome)
		assert_float(dificuldade.batida_derruba_ms).is_equal(ESPERADO[nome][0])
		assert_int(dificuldade.pecas_achadas).is_equal(ESPERADO[nome][1])


func test_padrao_e_o_medio() -> void:
	var padrao: Dificuldade = Dificuldade.new()
	assert_float(padrao.batida_derruba_ms).is_equal(7.0)
	assert_int(padrao.pecas_achadas).is_equal(6)
