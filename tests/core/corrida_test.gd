extends GdUnitTestSuite
## Corrida: batida entre carrinhos e ordem de chegada, decididas por quem hospeda.

const BALANCO: String = "res://data/balanco.tres"

var balanco: Balanco


func before_test() -> void:
	balanco = load(BALANCO) as Balanco


func _descida(distancia: float, desvio: float, velocidade: float) -> Descida:
	var descida: Descida = Descida.new(balanco, Ladeira.reta(2000.0, 8.0))
	descida.carrinho.distancia = distancia
	descida.carrinho.desvio = desvio
	descida.carrinho.velocidade = velocidade
	return descida


func test_longe_nao_bate() -> void:
	var a: Descida = _descida(100.0, 0.0, 10.0)
	var b: Descida = _descida(105.0, 0.0, 10.0)
	var c: Descida = _descida(100.5, 2.0, 10.0)
	assert_int(Corrida.bater_entre([a, b, c], balanco)).is_equal(0)


func test_encostar_devagar_separa_sem_derrubar() -> void:
	var a: Descida = _descida(100.0, 0.0, 10.0)
	var b: Descida = _descida(100.8, 0.3, 8.0)
	assert_int(Corrida.bater_entre([a, b], balanco)).is_equal(1)
	assert_int(a.tombos + b.tombos).is_equal(0)
	assert_float(a.carrinho.velocidade).is_equal(8.0)
	assert_float(a.carrinho.velocidade_lateral).is_less(0.0)
	assert_float(b.carrinho.velocidade_lateral).is_greater(0.0)


func test_batida_forte_derruba_os_dois() -> void:
	var a: Descida = _descida(100.0, 0.0, 15.0)
	var b: Descida = _descida(100.5, 0.0, 6.0)
	Corrida.bater_entre([a, b], balanco)
	assert_int(a.tombos).is_equal(1)
	assert_int(b.tombos).is_equal(1)


func test_quem_ja_chegou_nao_bate() -> void:
	var a: Descida = _descida(100.0, 0.0, 15.0)
	var b: Descida = _descida(100.5, 0.0, 6.0)
	b.chegou = true
	assert_int(Corrida.bater_entre([a, b], balanco)).is_equal(0)


func test_ordem_de_chegada_com_empate() -> void:
	var a: Descida = _descida(0.0, 0.0, 0.0)
	var b: Descida = _descida(0.0, 0.0, 0.0)
	var c: Descida = _descida(0.0, 0.0, 0.0)
	var d: Descida = _descida(0.0, 0.0, 0.0)
	a.chegou = true
	a.passos = 7200
	b.chegou = true
	b.passos = 7000
	c.chegou = true
	c.passos = 7202
	assert_array(Corrida.ordem_de_chegada([a, b, c, d], balanco)).is_equal([[1], [0, 2]])


func test_acaba_quando_todos_chegam() -> void:
	var a: Descida = _descida(0.0, 0.0, 0.0)
	var b: Descida = _descida(0.0, 0.0, 0.0)
	a.chegou = true
	a.passos = 3000
	assert_bool(Corrida.acabou([a, b], 3100, balanco)).is_false()
	b.chegou = true
	b.passos = 3100
	assert_bool(Corrida.acabou([a, b], 3100, balanco)).is_true()


func test_quem_chegou_espera_no_maximo_um_minuto() -> void:
	var a: Descida = _descida(0.0, 0.0, 0.0)
	var b: Descida = _descida(0.0, 0.0, 0.0)
	a.chegou = true
	a.passos = 3000
	var um_minuto: int = roundi(balanco.espera_chegada_s / balanco.passo_s)
	assert_bool(Corrida.acabou([a, b], 3000 + um_minuto - 1, balanco)).is_false()
	assert_bool(Corrida.acabou([a, b], 3000 + um_minuto, balanco)).is_true()


func test_quem_saiu_nao_segura_a_corrida_nem_bate() -> void:
	var a: Descida = _descida(100.0, 0.0, 15.0)
	var b: Descida = _descida(100.5, 0.0, 6.0)
	b.abandonou = true
	assert_int(Corrida.bater_entre([a, b], balanco)).is_equal(0)
	a.chegou = true
	assert_bool(Corrida.acabou([a, b], 10, balanco)).is_true()
	b.passo(0.0, false)
	assert_float(b.carrinho.distancia).is_equal(100.5)
