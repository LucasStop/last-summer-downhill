extends GdUnitTestSuite
## Trecho: ângulo e curva em graus nos dados, radiano só na conta.


func test_inclinacao_em_radianos() -> void:
	var trecho: Trecho = Trecho.criar(100.0, 10.0)
	assert_float(trecho.inclinacao_rad()).is_equal_approx(atan(0.1), 0.000001)


func test_curva_vira_curvatura() -> void:
	var trecho: Trecho = Trecho.criar(90.0, 6.0, 90.0)
	assert_float(trecho.curvatura()).is_equal_approx(PI / 2.0 / 90.0, 0.000001)


func test_curva_para_a_esquerda_e_negativa() -> void:
	assert_float(Trecho.criar(100.0, 6.0, -30.0).curvatura()).is_less(0.0)


func test_trecho_vazio_nao_divide_por_zero() -> void:
	assert_float(Trecho.criar(0.0, 6.0, 30.0).curvatura()).is_equal(0.0)
