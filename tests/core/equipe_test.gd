extends GdUnitTestSuite
## US-06: todos no mesmo carrinho. Toda função tem exatamente um responsável; no
## tombo e no risco de giz elas trocam, com aviso; quem cai passa as dele a outro.

const BALANCO: String = "res://data/balanco.tres"
const F := Funcoes.Funcao

var balanco: Balanco


func before_test() -> void:
	balanco = load(BALANCO) as Balanco


func _ladeira() -> Ladeira:
	var ladeira: Ladeira = Ladeira.reta(1000.0, 8.0)
	ladeira.riscos_giz = PackedFloat32Array([200.0, 500.0])
	return ladeira


func _cada_funcao_um_dono(equipe: Equipe) -> void:
	var dono: Dictionary[int, int] = equipe.dono()
	assert_int(dono.size()).is_equal(4)
	for funcao: int in F.values():
		assert_bool(equipe.jogadores.has(dono[funcao])).is_true()


func test_de_2_a_4_toda_funcao_tem_um_dono_em_toda_troca() -> void:
	for quantos: int in range(2, 5):
		var ids: Array[int] = []
		for i: int in quantos:
			ids.append(i + 10)
		var equipe: Equipe = Equipe.new(balanco, ids)
		for troca: int in 6:
			_cada_funcao_um_dono(equipe)
			equipe.trocas += 1


func test_troca_passa_as_funcoes_adiante() -> void:
	var equipe: Equipe = Equipe.new(balanco, [10, 20])
	assert_array(equipe.funcoes_de(10)).is_equal([F.VIRAR, F.PESO])
	equipe.trocas = 1
	assert_array(equipe.funcoes_de(10)).is_equal([F.FREAR, F.PEGAR])
	assert_array(equipe.funcoes_de(20)).is_equal([F.VIRAR, F.PESO])


func test_troca_no_risco_de_giz_com_aviso_antes() -> void:
	var descida: Descida = Descida.new(balanco, _ladeira())
	var equipe: Equipe = Equipe.new(balanco, [10, 20, 30])
	descida.carrinho.velocidade = 10.0
	descida.carrinho.distancia = 150.0
	assert_bool(equipe.avisando(descida)).is_false()
	descida.carrinho.distancia = 175.0
	assert_bool(equipe.avisando(descida)).is_true()
	var trocou_antes_do_risco: bool = false
	while descida.carrinho.distancia < 200.0:
		var antes: float = descida.carrinho.distancia
		descida.passo(0.0, false)
		if descida.carrinho.distancia < 200.0:
			trocou_antes_do_risco = equipe.observar(descida, antes, false) or trocou_antes_do_risco
		else:
			assert_bool(equipe.observar(descida, antes, false)).is_true()
	assert_bool(trocou_antes_do_risco).is_false()
	assert_int(equipe.trocas).is_equal(1)


func test_troca_no_tombo() -> void:
	var descida: Descida = Descida.new(balanco, _ladeira())
	var equipe: Equipe = Equipe.new(balanco, [10, 20])
	assert_bool(equipe.observar(descida, 0.0, true)).is_true()
	assert_int(equipe.trocas).is_equal(1)


func test_quem_cai_passa_as_funcoes_na_hora() -> void:
	var equipe: Equipe = Equipe.new(balanco, [10, 20, 30])
	equipe.sair(20)
	_cada_funcao_um_dono(equipe)
	assert_bool(equipe.dono().values().has(20)).is_false()


func test_salvar_e_carregar() -> void:
	var equipe: Equipe = Equipe.new(balanco, [10, 20, 30])
	equipe.trocas = 4
	var copia: Equipe = Equipe.new(balanco, [1])
	copia.carregar(equipe.salvar())
	assert_dict(copia.dono()).is_equal(equipe.dono())
