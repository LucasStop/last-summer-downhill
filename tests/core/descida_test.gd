extends GdUnitTestSuite
## Descida: passos, tombo e chegada.

const BALANCO: String = "res://data/balanco.tres"

var balanco: Balanco


func before_test() -> void:
	balanco = load(BALANCO) as Balanco


func _segundos(s: float) -> int:
	return roundi(s / balanco.passo_s)


func test_descida_chega_e_para_de_contar() -> void:
	var descida: Descida = Descida.new(balanco, Ladeira.reta(200.0, 8.0))
	while not descida.chegou and descida.passos < _segundos(300.0):
		descida.passo(0.0, false)
	assert_bool(descida.chegou).is_true()
	var passos: int = descida.passos
	descida.passo(0.0, false)
	assert_int(descida.passos).is_equal(passos)
	assert_float(descida.tempo_s()).is_between(10.0, 120.0)


func test_tombo_e_contado() -> void:
	var descida: Descida = Descida.new(balanco, Ladeira.reta(5000.0, 12.0))
	descida.carrinho.velocidade = 15.0
	for i: int in _segundos(5.0):
		descida.passo(1.0, false)
	assert_int(descida.tombos).is_greater(0)
