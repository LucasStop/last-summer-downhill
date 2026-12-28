extends GdUnitTestSuite
## US-01: descer e frear. Só a ladeira acelera; abaixo de 3 m/s a criança empurra
## com o pé; virar demais avisa antes de tombar.

const BALANCO: String = "res://data/balanco.tres"

var balanco: Balanco


func before_test() -> void:
	balanco = load(BALANCO) as Balanco


func _carrinho(inclinacao: float, velocidade: float = 0.0) -> Carrinho:
	var carrinho: Carrinho = Carrinho.new(balanco, Ladeira.reta(5000.0, inclinacao))
	carrinho.velocidade = velocidade
	return carrinho


func _segundos(s: float) -> int:
	return roundi(s / balanco.passo_s)


func test_na_largada_a_ladeira_acelera_sem_comando() -> void:
	var carrinho: Carrinho = _carrinho(8.0)
	var anterior: float = 0.0
	for i: int in _segundos(20.0):
		carrinho.passo(0.0, false)
		assert_float(carrinho.velocidade).is_greater_equal(anterior)
		anterior = carrinho.velocidade
	assert_float(carrinho.velocidade).is_greater(balanco.empurrao_ate_ms + 3.0)


func test_no_plano_nao_ganha_velocidade_acima_do_empurrao() -> void:
	var carrinho: Carrinho = _carrinho(0.0, 6.0)
	for i: int in _segundos(60.0):
		carrinho.passo(0.0, false)
		assert_float(carrinho.velocidade).is_less_equal(6.0)
	assert_float(carrinho.velocidade).is_between(2.5, balanco.empurrao_ate_ms + 0.05)


func test_virar_nao_acelera() -> void:
	var reto: Carrinho = _carrinho(7.0, 8.0)
	var virando: Carrinho = _carrinho(7.0, 8.0)
	for i: int in _segundos(10.0):
		reto.passo(0.0, false)
		virando.passo(0.4 if i % 120 < 60 else -0.4, false)
	assert_float(virando.velocidade).is_less_equal(reto.velocidade + 0.0001)


func test_abaixo_de_3_ms_empurra_com_o_pe() -> void:
	var carrinho: Carrinho = _carrinho(0.0)
	carrinho.passo(0.0, false)
	assert_bool(carrinho.empurrando).is_true()
	for i: int in _segundos(30.0):
		carrinho.passo(0.0, false)
	assert_float(carrinho.velocidade).is_between(2.5, balanco.empurrao_ate_ms + 0.05)


func test_freando_nao_empurra() -> void:
	var carrinho: Carrinho = _carrinho(0.0)
	for i: int in _segundos(5.0):
		carrinho.passo(0.0, true)
	assert_bool(carrinho.empurrando).is_false()
	assert_float(carrinho.velocidade).is_equal(0.0)


func test_frear_tira_velocidade() -> void:
	var solto: Carrinho = _carrinho(6.0, 10.0)
	var freando: Carrinho = _carrinho(6.0, 10.0)
	for i: int in _segundos(1.0):
		solto.passo(0.0, false)
		freando.passo(0.0, true)
	assert_float(freando.velocidade).is_less(solto.velocidade - 4.0)


func test_virar_para_a_direita_vai_para_a_direita() -> void:
	var carrinho: Carrinho = _carrinho(6.0, 8.0)
	for i: int in _segundos(1.0):
		carrinho.passo(0.3, false)
	assert_float(carrinho.desvio).is_greater(0.0)


func test_virar_demais_avisa_antes_de_tombar() -> void:
	var carrinho: Carrinho = _carrinho(12.0, 15.0)
	var aviso: int = -1
	var tombo: int = -1
	for i: int in _segundos(10.0):
		carrinho.passo(1.0, false)
		if carrinho.avisando and aviso < 0:
			aviso = i
		if carrinho.tombou:
			tombo = i
			break
	assert_int(tombo).is_greater(0)
	assert_int(aviso).is_between(0, tombo - _segundos(0.25))


func test_curva_leve_nao_avisa_nem_tomba() -> void:
	var carrinho: Carrinho = _carrinho(6.0, 10.0)
	for i: int in _segundos(10.0):
		carrinho.passo(0.3, false)
		assert_bool(carrinho.avisando).is_false()
		assert_bool(carrinho.tombou).is_false()


func test_equilibrio_volta_quando_endireita() -> void:
	var carrinho: Carrinho = _carrinho(10.0, 14.0)
	while not carrinho.avisando:
		carrinho.passo(1.0, false)
	for i: int in _segundos(3.0):
		carrinho.passo(0.0, false)
	assert_bool(carrinho.avisando).is_false()
	assert_float(carrinho.equilibrio).is_equal(1.0)


func test_peso_manual_certo_aguenta_mais_que_o_errado() -> void:
	var certo: Carrinho = _carrinho(10.0, 12.0)
	var errado: Carrinho = _carrinho(10.0, 12.0)
	for carrinho: Carrinho in [certo, errado]:
		carrinho.peso_manual = true
	certo.peso = 1.0
	errado.peso = -1.0
	for i: int in _segundos(0.5):
		certo.passo(0.85, false)
		errado.passo(0.85, false)
	assert_bool(certo.avisando).is_false()
	assert_bool(errado.avisando).is_true()


func test_sem_peso_no_carrinho_dividido_perde_a_folga_automatica() -> void:
	var individual: Carrinho = _carrinho(10.0, 12.0)
	var dividido: Carrinho = _carrinho(10.0, 12.0)
	dividido.peso_manual = true
	individual.passo(0.5, false)
	dividido.passo(0.5, false)
	assert_float(dividido.limite_equilibrio()).is_less(individual.limite_equilibrio())
