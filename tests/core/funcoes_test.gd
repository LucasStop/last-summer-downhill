extends GdUnitTestSuite
## Funções no carrinho dividido: toda função tem exatamente um responsável.

const F := Funcoes.Funcao


func test_divisao_do_gdd() -> void:
	assert_dict(Funcoes.dividir([10, 20])).is_equal(
		{F.VIRAR: 10, F.PESO: 10, F.FREAR: 20, F.PEGAR: 20}
	)
	assert_dict(Funcoes.dividir([10, 20, 30])).is_equal(
		{F.VIRAR: 10, F.PESO: 20, F.FREAR: 30, F.PEGAR: 30}
	)
	assert_dict(Funcoes.dividir([10, 20, 30, 40])).is_equal(
		{F.VIRAR: 10, F.PESO: 20, F.FREAR: 30, F.PEGAR: 40}
	)


func test_toda_funcao_tem_um_responsavel() -> void:
	for quantos: int in range(1, 5):
		var jogadores: Array[int] = []
		for i: int in quantos:
			jogadores.append(i + 1)
		var dono: Dictionary[int, int] = Funcoes.dividir(jogadores)
		assert_int(dono.size()).is_equal(4)
		for funcao: int in F.values():
			assert_bool(jogadores.has(dono[funcao])).is_true()


func test_cada_um_manda_so_a_propria_funcao() -> void:
	var dono: Dictionary[int, int] = Funcoes.dividir([10, 20])
	var comandos: Dictionary[int, Array] = {
		10: [0.7, true, 0.4, true],
		20: [-0.9, false, -1.0, true],
	}
	assert_array(Funcoes.juntar(dono, comandos)).is_equal([0.7, false, 0.4, true])


func test_comando_que_nao_chegou_vale_parado() -> void:
	var dono: Dictionary[int, int] = Funcoes.dividir([10, 20])
	assert_array(Funcoes.juntar(dono, {10: [0.5, false, 0.0, false]})).is_equal(
		[0.5, false, 0.0, false]
	)
