extends GdUnitTestSuite
## Os números do GDD, seção 4, moram em data/balanco.tres.

const BALANCO: String = "res://data/balanco.tres"


func test_dado_carrega() -> void:
	assert_object(load(BALANCO) as Balanco).is_not_null()


func test_numeros_do_gdd_no_dado() -> void:
	var balanco: Balanco = load(BALANCO) as Balanco
	assert_float(balanco.atrito_rodas).is_equal_approx(0.02, 0.0001)
	assert_float(balanco.resistencia_ar).is_equal_approx(0.004, 0.0001)
	assert_float(balanco.empurrao_ate_ms).is_equal_approx(3.0, 0.0001)
	assert_float(balanco.freio).is_equal_approx(5.0, 0.0001)
	assert_float(balanco.passo_s).is_equal_approx(1.0 / 60.0, 0.000001)


func test_aviso_vem_antes_do_tombo() -> void:
	var balanco: Balanco = load(BALANCO) as Balanco
	assert_float(balanco.aviso_equilibrio).is_between(0.01, 0.99)
	assert_float(balanco.aderencia_lateral).is_greater(balanco.limite_equilibrio)
