extends GdUnitTestSuite
## Ladeira: linha central em trechos.


func _ladeira() -> Ladeira:
	var ladeira: Ladeira = Ladeira.new()
	ladeira.trechos = [Trecho.criar(100.0, 5.0), Trecho.criar(50.0, 9.0, 20.0)]
	return ladeira


func test_comprimento_soma_os_trechos() -> void:
	assert_float(_ladeira().comprimento()).is_equal(150.0)


func test_trecho_em_cada_distancia() -> void:
	var ladeira: Ladeira = _ladeira()
	assert_float(ladeira.trecho_em(0.0).inclinacao_pct).is_equal(5.0)
	assert_float(ladeira.trecho_em(99.9).inclinacao_pct).is_equal(5.0)
	assert_float(ladeira.trecho_em(100.0).inclinacao_pct).is_equal(9.0)
	assert_float(ladeira.trecho_em(9999.0).inclinacao_pct).is_equal(9.0)


func test_reta() -> void:
	var ladeira: Ladeira = Ladeira.reta(300.0, 7.0, 6.0)
	assert_float(ladeira.comprimento()).is_equal(300.0)
	assert_float(ladeira.trecho_em(10.0).largura_m).is_equal(6.0)
