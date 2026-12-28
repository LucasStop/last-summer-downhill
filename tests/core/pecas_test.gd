extends GdUnitTestSuite
## US-02: tombar e continuar. No tombo falta a próxima peça da ordem do GDD e o
## controle muda conforme a falta; sem rodas, o carrinho volta ao último risco de giz
## com duas.

const BALANCO: String = "res://data/balanco.tres"
const P := Pecas.Peca

var balanco: Balanco


func before_test() -> void:
	balanco = load(BALANCO) as Balanco


func _segundos(s: float) -> int:
	return roundi(s / balanco.passo_s)


func _ladeira(inclinacao: float = 10.0) -> Ladeira:
	var ladeira: Ladeira = Ladeira.reta(5000.0, inclinacao, 400.0)
	ladeira.riscos_giz = PackedFloat32Array([100.0, 250.0, 600.0])
	return ladeira


## Vira tudo até tombar e devolve quantos passos levou.
func _forcar_tombo(descida: Descida) -> int:
	var inicio: int = descida.passos
	descida.carrinho.velocidade = maxf(descida.carrinho.velocidade, 15.0)
	while descida.tombos == 0 or descida.estado == Descida.Estado.DESCENDO:
		descida.passo(1.0, false)
		if descida.estado != Descida.Estado.DESCENDO:
			break
	return descida.passos - inicio


func _carrinho_sem(pecas: Array[Pecas.Peca], inclinacao: float = 6.0) -> Carrinho:
	var carrinho: Carrinho = Carrinho.new(balanco, Ladeira.reta(5000.0, inclinacao))
	carrinho.pecas.faltando.assign(pecas)
	return carrinho


func test_ordem_de_perda_do_gdd() -> void:
	var pecas: Pecas = Pecas.new()
	var perdidas: Array[int] = []
	for i: int in 8:
		perdidas.append(pecas.perder_proxima())
	(
		assert_array(perdidas)
		. is_equal(
			[
				P.ENFEITE,
				P.ASSENTO,
				P.FREIO,
				P.RODA_1,
				P.RODA_2,
				P.RODA_3,
				P.RODA_4,
				Pecas.NENHUMA,
			]
		)
	)
	assert_bool(pecas.sem_rodas()).is_true()


func test_tombo_tira_a_proxima_peca_e_o_carrinho_levanta() -> void:
	var descida: Descida = Descida.new(balanco, _ladeira())
	_forcar_tombo(descida)
	assert_int(descida.tombos).is_equal(1)
	assert_int(descida.ultima_perdida).is_equal(P.ENFEITE)
	assert_int(descida.estado).is_equal(Descida.Estado.LEVANTANDO)
	assert_float(descida.carrinho.velocidade).is_equal(0.0)
	for i: int in _segundos(balanco.levantar_s) - 1:
		descida.passo(0.0, false)
		assert_float(descida.carrinho.velocidade).is_equal(0.0)
	descida.passo(0.0, false)
	assert_int(descida.estado).is_equal(Descida.Estado.DESCENDO)
	for i: int in _segundos(2.0):
		descida.passo(0.0, false)
	assert_float(descida.carrinho.velocidade).is_greater(0.0)


func test_tombos_seguidos_seguem_a_ordem() -> void:
	var descida: Descida = Descida.new(balanco, _ladeira())
	var perdidas: Array[int] = []
	for i: int in 3:
		_forcar_tombo(descida)
		perdidas.append(descida.ultima_perdida)
		while descida.estado != Descida.Estado.DESCENDO:
			descida.passo(0.0, false)
		descida.tombos = 0
	assert_array(perdidas).is_equal([P.ENFEITE, P.ASSENTO, P.FREIO])


func test_sem_enfeite_nada_muda() -> void:
	var inteiro: Carrinho = _carrinho_sem([])
	var sem_enfeite: Carrinho = _carrinho_sem([P.ENFEITE])
	inteiro.velocidade = 8.0
	sem_enfeite.velocidade = 8.0
	for i: int in _segundos(5.0):
		inteiro.passo(0.5, false)
		sem_enfeite.passo(0.5, false)
	assert_float(sem_enfeite.velocidade).is_equal(inteiro.velocidade)
	assert_float(sem_enfeite.desvio).is_equal(inteiro.desvio)
	assert_float(sem_enfeite.equilibrio).is_equal(inteiro.equilibrio)


func test_sem_assento_desequilibra_mais_cedo() -> void:
	var inteiro: Carrinho = _carrinho_sem([], 10.0)
	var sem_assento: Carrinho = _carrinho_sem([P.ASSENTO], 10.0)
	inteiro.velocidade = 9.0
	sem_assento.velocidade = 9.0
	for i: int in _segundos(1.0):
		inteiro.passo(0.85, false)
		sem_assento.passo(0.85, false)
	assert_bool(inteiro.avisando).is_false()
	assert_bool(sem_assento.avisando).is_true()


func test_sem_freio_freia_com_o_pe_com_metade_da_forca() -> void:
	var inteiro: Carrinho = _carrinho_sem([], 0.0)
	var sem_freio: Carrinho = _carrinho_sem([P.FREIO], 0.0)
	assert_float(sem_freio.forca_freio()).is_equal_approx(inteiro.forca_freio() / 2.0, 0.0001)
	inteiro.velocidade = 10.0
	sem_freio.velocidade = 10.0
	for i: int in _segundos(1.0):
		inteiro.passo(0.0, true)
		sem_freio.passo(0.0, true)
	assert_float(sem_freio.velocidade).is_greater(inteiro.velocidade + 2.0)


func test_roda_que_falta_puxa_e_perde_velocidade() -> void:
	var inteiro: Carrinho = _carrinho_sem([], 8.0)
	var uma_a_menos: Carrinho = _carrinho_sem([P.RODA_1], 8.0)
	for i: int in _segundos(60.0):
		inteiro.passo(0.0, false)
		uma_a_menos.passo(0.0, false)
	assert_float(uma_a_menos.velocidade).is_less(inteiro.velocidade - 0.5)
	assert_float(absf(inteiro.desvio)).is_less(0.001)
	assert_float(uma_a_menos.desvio).is_greater(1.0)


func test_mais_rodas_faltando_puxam_mais_e_fazem_faisca() -> void:
	var uma: Carrinho = _carrinho_sem([P.RODA_1])
	var tres: Carrinho = _carrinho_sem([P.RODA_1, P.RODA_2, P.RODA_3])
	uma.velocidade = 6.0
	tres.velocidade = 6.0
	assert_float(tres.puxao()).is_greater(uma.puxao())
	assert_float(tres.atrito()).is_greater(uma.atrito())
	assert_bool(uma.faiscando()).is_false()
	assert_bool(tres.faiscando()).is_true()


func test_sem_rodas_volta_ao_ultimo_risco_de_giz_com_duas() -> void:
	var descida: Descida = Descida.new(balanco, _ladeira())
	descida.carrinho.pecas.faltando.assign(
		[P.ENFEITE, P.ASSENTO, P.FREIO, P.RODA_1, P.RODA_2, P.RODA_3]
	)
	descida.carrinho.distancia = 300.0
	_forcar_tombo(descida)
	assert_int(descida.ultima_perdida).is_equal(P.RODA_4)
	assert_int(descida.estado).is_equal(Descida.Estado.VOLTANDO)
	var passou: float = descida.carrinho.distancia
	assert_float(passou).is_greater_equal(300.0)
	for i: int in _segundos(balanco.volta_s) - 1:
		descida.passo(0.0, false)
		assert_int(descida.estado).is_equal(Descida.Estado.VOLTANDO)
	descida.passo(0.0, false)
	assert_int(descida.estado).is_equal(Descida.Estado.DESCENDO)
	assert_float(descida.carrinho.distancia).is_equal(descida.ladeira.ultimo_risco(passou))
	assert_float(descida.carrinho.distancia).is_equal(250.0)
	assert_float(descida.carrinho.desvio).is_equal(0.0)
	assert_int(descida.carrinho.pecas.rodas_faltando()).is_equal(2)
	assert_bool(descida.carrinho.pecas.falta(P.FREIO)).is_true()
	assert_int(descida.voltas).is_equal(1)


func test_sem_risco_de_giz_volta_para_a_largada() -> void:
	var ladeira: Ladeira = _ladeira()
	assert_float(ladeira.ultimo_risco(50.0)).is_equal(0.0)
	assert_float(ladeira.ultimo_risco(600.0)).is_equal(600.0)


func test_sair_da_ladeira_volta_sem_perder_peca() -> void:
	var descida: Descida = Descida.new(balanco, Ladeira.reta(5000.0, 8.0, 6.0))
	descida.carrinho.velocidade = 8.0
	while descida.estado == Descida.Estado.DESCENDO:
		descida.passo(0.4, false)
	assert_int(descida.estado).is_equal(Descida.Estado.VOLTANDO)
	assert_int(descida.tombos).is_equal(0)
	assert_array(descida.carrinho.pecas.faltando).is_empty()
	for i: int in _segundos(balanco.volta_s):
		descida.passo(0.0, false)
	assert_int(descida.estado).is_equal(Descida.Estado.DESCENDO)
	assert_float(descida.carrinho.desvio).is_equal(0.0)
	assert_array(descida.carrinho.pecas.faltando).is_empty()


func test_ficar_com_rodas_mantem_as_outras_faltas() -> void:
	var pecas: Pecas = Pecas.new()
	pecas.faltando.assign([P.ENFEITE, P.RODA_1, P.RODA_2, P.RODA_3, P.RODA_4])
	pecas.ficar_com_rodas(2)
	assert_int(pecas.rodas_faltando()).is_equal(2)
	assert_bool(pecas.falta(P.ENFEITE)).is_true()
	assert_int(pecas.perder_proxima()).is_equal(P.ASSENTO)


# US-03: achar peças na rua. A falta mais grave é consertada na hora e a peça fica
# guardada ao chegar; sem falta, ela só é guardada.


func _ladeira_com_pecas() -> Ladeira:
	var ladeira: Ladeira = Ladeira.reta(400.0, 8.0)
	ladeira.pecas_rua = PackedVector2Array(
		[Vector2(50.0, 0.0), Vector2(150.0, 0.0), Vector2(250.0, 3.0)]
	)
	return ladeira


func _ate_passar(descida: Descida, distancia: float) -> void:
	while descida.carrinho.distancia < distancia and not descida.chegou:
		descida.passo(0.0, false)


func test_consertar_a_falta_mais_grave_primeiro() -> void:
	var pecas: Pecas = Pecas.new()
	pecas.faltando.assign([P.ENFEITE, P.ASSENTO, P.FREIO, P.RODA_1, P.RODA_2])
	assert_int(pecas.consertar_mais_grave()).is_equal(P.RODA_2)
	assert_int(pecas.consertar_mais_grave()).is_equal(P.RODA_1)
	assert_int(pecas.consertar_mais_grave()).is_equal(P.FREIO)
	assert_int(pecas.consertar_mais_grave()).is_equal(P.ASSENTO)
	assert_int(pecas.consertar_mais_grave()).is_equal(P.ENFEITE)
	assert_int(pecas.consertar_mais_grave()).is_equal(Pecas.NENHUMA)


func test_peca_na_rua_conserta_na_hora() -> void:
	var descida: Descida = Descida.new(balanco, _ladeira_com_pecas())
	descida.carrinho.pecas.faltando.assign([P.ENFEITE, P.ASSENTO, P.RODA_1])
	_ate_passar(descida, 50.0)
	assert_int(descida.ultima_consertada).is_equal(P.RODA_1)
	assert_int(descida.carrinho.pecas.rodas_faltando()).is_equal(0)
	assert_int(descida.achadas).is_equal(1)
	assert_int(descida.guardadas).is_equal(0)


func test_peca_guardada_so_ao_chegar() -> void:
	var descida: Descida = Descida.new(balanco, _ladeira_com_pecas())
	descida.carrinho.pecas.faltando.assign([P.ENFEITE])
	_ate_passar(descida, 1000.0)
	assert_bool(descida.chegou).is_true()
	assert_int(descida.achadas).is_equal(2)
	assert_int(descida.guardadas).is_equal(2)
	assert_array(descida.carrinho.pecas.faltando).is_empty()


func test_sem_falta_a_peca_so_e_guardada() -> void:
	var descida: Descida = Descida.new(balanco, _ladeira_com_pecas())
	_ate_passar(descida, 60.0)
	assert_int(descida.achadas).is_equal(1)
	assert_int(descida.ultima_consertada).is_equal(Pecas.NENHUMA)
	assert_array(descida.carrinho.pecas.faltando).is_empty()


func test_peca_longe_da_linha_fica_para_tras() -> void:
	var descida: Descida = Descida.new(balanco, _ladeira_com_pecas())
	_ate_passar(descida, 260.0)
	assert_int(descida.achadas).is_equal(2)
	assert_int(descida.pecas_rua.size()).is_equal(0)


func test_dificuldade_decide_quantas_pecas_aparecem() -> void:
	var ladeira: Ladeira = Ladeira.reta(1000.0, 8.0)
	for i: int in 8:
		ladeira.pecas_rua.append(Vector2(100.0 + i * 100.0, 0.0))
	for nome: String in ["facil", "medio", "dificil"]:
		var dificuldade: Dificuldade = load("res://data/dificuldades/%s.tres" % nome)
		var descida: Descida = Descida.new(balanco, ladeira, dificuldade)
		assert_int(descida.pecas_rua.size()).is_equal(dificuldade.pecas_achadas)
	var facil: Dificuldade = load("res://data/dificuldades/facil.tres")
	var dificil: Dificuldade = load("res://data/dificuldades/dificil.tres")
	assert_int(facil.pecas_achadas).is_equal(8)
	assert_int(dificil.pecas_achadas).is_equal(4)


func test_batida_forte_derruba_conforme_a_dificuldade() -> void:
	var medio: Dificuldade = load("res://data/dificuldades/medio.tres")
	var descida: Descida = Descida.new(balanco, Ladeira.reta(1000.0, 8.0), medio)
	assert_bool(descida.bater(medio.batida_derruba_ms - 0.5)).is_false()
	assert_int(descida.tombos).is_equal(0)
	assert_bool(descida.bater(medio.batida_derruba_ms)).is_true()
	assert_int(descida.ultima_perdida).is_equal(P.ENFEITE)
	assert_bool(descida.bater(20.0)).is_false()
