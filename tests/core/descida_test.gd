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


func test_salvar_e_carregar_voltam_ao_mesmo_estado() -> void:
	var ladeira: Ladeira = load("res://data/ladeiras/rua_de_casa.tres")
	var original: Descida = Descida.new(balanco, ladeira)
	original.carrinho.pecas.faltando.assign([Pecas.Peca.ENFEITE, Pecas.Peca.RODA_1])
	for i: int in _segundos(30.0):
		original.passo(Piloto.virar(original.carrinho), i % 200 < 20)
	var copia: Descida = Descida.new(balanco, ladeira)
	copia.carregar(original.salvar())
	assert_array(copia.salvar()).is_equal(original.salvar())
	for i: int in _segundos(30.0):
		var virar: float = Piloto.virar(original.carrinho)
		original.passo(virar, false)
		copia.passo(virar, false)
	assert_array(copia.salvar()).is_equal(original.salvar())


func test_carregar_dado_estranho_nao_muda_nada() -> void:
	var descida: Descida = Descida.new(balanco, Ladeira.reta(200.0, 8.0))
	var antes: Array = descida.salvar()
	descida.carregar([1, 2, 3])
	assert_array(descida.salvar()).is_equal(antes)


func test_pegando_alcanca_peca_ao_lado() -> void:
	var ladeira: Ladeira = Ladeira.reta(400.0, 8.0)
	ladeira.pecas_rua = PackedVector2Array([Vector2(50.0, 2.5)])
	var sozinho: Descida = Descida.new(balanco, ladeira)
	var pegando: Descida = Descida.new(balanco, ladeira)
	pegando.pegando = true
	while sozinho.carrinho.distancia < 60.0:
		sozinho.passo(0.0, false)
		pegando.passo(0.0, false)
	assert_int(sozinho.achadas).is_equal(0)
	assert_int(pegando.achadas).is_equal(1)
