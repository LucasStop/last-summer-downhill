extends GdUnitTestSuite
## Ladeira: linha central em trechos. US-04: com uma roda só, toda ladeira chega ao fim
## nas três dificuldades, e nenhum trecho para o carrinho.

const Piloto := preload("res://tests/core/piloto.gd")
const BALANCO: String = "res://data/balanco.tres"
const LADEIRAS: Array[String] = [
	"rua_de_casa",
	"ladeira_da_escola",
	"montanha_de_neve",
	"olinda",
	"ouro_preto",
	"vulcao",
]
const DIFICULDADES: Array[String] = ["facil", "medio", "dificil"]
## Tempo máximo de simulação antes de considerar o carrinho preso.
const LIMITE_S: float = 600.0
## Parado por mais que isso, fora de tombo e volta, conta como preso.
const PARADO_S: float = 3.0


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


func _carregar(nome: String) -> Ladeira:
	return load("res://data/ladeiras/%s.tres" % nome) as Ladeira


## Desce com o piloto e devolve a descida. Falha se ficar parado tempo demais.
func _descer(ladeira: Ladeira, dificuldade: Dificuldade, rodas: int) -> Descida:
	var balanco: Balanco = load(BALANCO) as Balanco
	var descida: Descida = Descida.new(balanco, ladeira, dificuldade)
	descida.carrinho.pecas.ficar_com_rodas(rodas)
	var limite: int = roundi(LIMITE_S / balanco.passo_s)
	var parado: int = 0
	var pior: int = 0
	while not descida.chegou and descida.passos < limite:
		descida.passo(Piloto.virar(descida.carrinho), false)
		var descendo: bool = descida.estado == Descida.Estado.DESCENDO
		if descendo and descida.passos > 60 and descida.carrinho.velocidade < 1.0:
			parado += 1
			pior = maxi(pior, parado)
		else:
			parado = 0
	(
		assert_float(pior * balanco.passo_s)
		. override_failure_message("%s parou %.1f s" % [ladeira.nome, pior * balanco.passo_s])
		. is_less(PARADO_S)
	)
	return descida


func test_seis_ladeiras_com_os_numeros_do_gdd() -> void:
	var esperado: Dictionary[String, Array] = {
		"rua_de_casa": [1200.0, 6.5],
		"ladeira_da_escola": [1500.0, 7.5],
		"montanha_de_neve": [1700.0, 8.0],
		"olinda": [1700.0, 9.0],
		"ouro_preto": [2000.0, 11.0],
		"vulcao": [2300.0, 12.0],
	}
	for nome: String in LADEIRAS:
		var ladeira: Ladeira = _carregar(nome)
		var queda: float = 0.0
		for trecho: Trecho in ladeira.trechos:
			queda += trecho.comprimento_m * trecho.inclinacao_pct
		assert_float(ladeira.comprimento()).is_equal_approx(esperado[nome][0], 0.5)
		assert_float(queda / ladeira.comprimento()).is_equal_approx(esperado[nome][1], 0.05)
		assert_int(ladeira.pecas_rua.size()).is_greater_equal(8)


func test_nenhum_trecho_sobe() -> void:
	for nome: String in LADEIRAS:
		for trecho: Trecho in _carregar(nome).trechos:
			assert_float(trecho.inclinacao_pct).is_greater_equal(0.0)


func test_com_uma_roda_toda_ladeira_chega_nas_tres_dificuldades() -> void:
	for nome: String in LADEIRAS:
		for dif: String in DIFICULDADES:
			var dificuldade: Dificuldade = load("res://data/dificuldades/%s.tres" % dif)
			var ladeira: Ladeira = _carregar(nome).duplicate() as Ladeira
			# Pior caso do GDD: nenhuma peça achada.
			ladeira.pecas_rua = PackedVector2Array()
			var descida: Descida = _descer(ladeira, dificuldade, 1)
			(
				assert_bool(descida.chegou)
				. override_failure_message("%s no %s não chegou" % [ladeira.nome, dificuldade.nome])
				. is_true()
			)
			print("%s, %s, uma roda: %.0f s" % [ladeira.nome, dificuldade.nome, descida.tempo_s()])


## GDD: cada descida leva de 2 a 3 minutos no médio, com o carrinho pronto.
func test_carrinho_pronto_desce_em_2_a_3_minutos() -> void:
	var medio: Dificuldade = load("res://data/dificuldades/medio.tres")
	for nome: String in LADEIRAS:
		var descida: Descida = _descer(_carregar(nome), medio, 4)
		assert_bool(descida.chegou).is_true()
		(
			assert_float(descida.tempo_s())
			. override_failure_message(
				"%s levou %.0f s" % [descida.ladeira.nome, descida.tempo_s()]
			)
			. is_between(120.0, 180.0)
		)
		print("%s, médio, pronto: %.0f s" % [descida.ladeira.nome, descida.tempo_s()])


func test_parado_em_qualquer_trecho_volta_a_andar() -> void:
	var balanco: Balanco = load(BALANCO) as Balanco
	for nome: String in LADEIRAS:
		var descida: Descida = Descida.new(balanco, _carregar(nome))
		descida.carrinho.pecas.ficar_com_rodas(1)
		for trecho: Trecho in descida.ladeira.trechos:
			descida.carrinho.velocidade = 0.0
			descida.carrinho.passo(0.0, false)
			var aceleracao: float = descida.carrinho.velocidade / balanco.passo_s
			assert_float(aceleracao).is_greater(0.0)
			descida.carrinho.distancia += trecho.comprimento_m
