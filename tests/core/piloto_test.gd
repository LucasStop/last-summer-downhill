extends GdUnitTestSuite
## Piloto do computador: segue o meio da rua sem passar do limite de equilíbrio.

const BALANCO: String = "res://data/balanco.tres"


func _carrinho(ladeira: Ladeira) -> Carrinho:
	var carrinho: Carrinho = Carrinho.new(load(BALANCO) as Balanco, ladeira)
	carrinho.velocidade = 10.0
	return carrinho


func test_parado_nao_vira() -> void:
	var carrinho: Carrinho = _carrinho(Ladeira.reta(100.0, 6.0))
	carrinho.velocidade = 0.0
	carrinho.desvio = 2.0
	assert_float(Piloto.virar(carrinho)).is_equal(0.0)


func test_volta_para_o_meio() -> void:
	var carrinho: Carrinho = _carrinho(Ladeira.reta(2000.0, 6.0))
	carrinho.desvio = 2.0
	for i: int in 600:
		carrinho.passo(Piloto.virar(carrinho), false)
	assert_float(absf(carrinho.desvio)).is_less(0.2)


func test_nunca_passa_do_limite_de_equilibrio() -> void:
	var ladeira: Ladeira = Ladeira.new()
	ladeira.trechos = [Trecho.criar(2000.0, 10.0, 90.0)]
	var carrinho: Carrinho = _carrinho(ladeira)
	for i: int in 3000:
		carrinho.passo(Piloto.virar(carrinho), false)
		assert_bool(carrinho.avisando).is_false()


func test_segue_a_faixa_pedida() -> void:
	var carrinho: Carrinho = _carrinho(Ladeira.reta(2000.0, 6.0))
	for i: int in 900:
		carrinho.passo(Piloto.virar(carrinho, 1.5), false)
	assert_float(carrinho.desvio).is_equal_approx(1.5, 0.2)
