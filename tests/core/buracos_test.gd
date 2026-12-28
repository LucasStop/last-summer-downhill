extends GdUnitTestSuite
## US-06: no carrinho dividido, buraco sem ninguém segurando solta a peça mais frouxa
## (GDD, Segurar e pegar).

const BALANCO: String = "res://data/balanco.tres"
const P := Pecas.Peca

var balanco: Balanco


func before_test() -> void:
	balanco = load(BALANCO) as Balanco


func _ate_passar(descida: Descida, distancia: float) -> void:
	while descida.carrinho.distancia < distancia and not descida.chegou:
		descida.passo(0.0, false)


func _com_buraco() -> Ladeira:
	var ladeira: Ladeira = Ladeira.reta(400.0, 8.0)
	ladeira.buracos = PackedFloat32Array([50.0])
	return ladeira


func test_buraco_sem_segurar_solta_a_peca_mais_frouxa() -> void:
	var descida: Descida = Descida.new(balanco, _com_buraco())
	descida.buracos_soltam = true
	_ate_passar(descida, 60.0)
	assert_int(descida.ultima_solta).is_equal(P.ENFEITE)
	assert_int(descida.tombos).is_equal(0)


func test_segurando_o_buraco_nao_solta_nada() -> void:
	var descida: Descida = Descida.new(balanco, _com_buraco())
	descida.buracos_soltam = true
	descida.pegando = true
	_ate_passar(descida, 60.0)
	assert_array(descida.carrinho.pecas.faltando).is_empty()


func test_no_carrinho_individual_o_buraco_nao_solta() -> void:
	var descida: Descida = Descida.new(balanco, _com_buraco())
	_ate_passar(descida, 60.0)
	assert_array(descida.carrinho.pecas.faltando).is_empty()


func test_buraco_que_solta_a_ultima_roda_volta_ao_risco() -> void:
	var descida: Descida = Descida.new(balanco, _com_buraco())
	descida.buracos_soltam = true
	descida.carrinho.pecas.faltando.assign(
		[P.ENFEITE, P.ASSENTO, P.FREIO, P.RODA_1, P.RODA_2, P.RODA_3]
	)
	while descida.estado == Descida.Estado.DESCENDO and descida.carrinho.distancia < 60.0:
		descida.passo(0.0, false)
	assert_int(descida.ultima_solta).is_equal(P.RODA_4)
	assert_int(descida.estado).is_equal(Descida.Estado.VOLTANDO)
