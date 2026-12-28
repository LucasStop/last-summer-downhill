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


func test_numeros_do_gdd_no_dado() -> void:
	assert_float(balanco.atrito_rodas).is_equal_approx(0.02, 0.0001)
	assert_float(balanco.resistencia_ar).is_equal_approx(0.004, 0.0001)
	assert_float(balanco.empurrao_ate_ms).is_equal_approx(3.0, 0.0001)
	assert_float(balanco.freio).is_equal_approx(5.0, 0.0001)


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


func test_descida_chega_e_para_de_contar() -> void:
	var descida: Descida = Descida.new(balanco, Ladeira.reta(200.0, 8.0))
	while not descida.chegou and descida.passos < _segundos(300.0):
		descida.passo(0.0, false)
	assert_bool(descida.chegou).is_true()
	var passos: int = descida.passos
	descida.passo(0.0, false)
	assert_int(descida.passos).is_equal(passos)
	assert_float(descida.tempo_s()).is_between(10.0, 120.0)
