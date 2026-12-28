class_name Piloto
extends RefCounted
## Piloto do computador: segue o meio da rua sem frear e sem passar do limite de equilíbrio.
## Serve aos testes, que descem ladeiras inteiras sem cena, e ao modo de demonstração.

const GANHO_DESVIO: float = 1.5
const GANHO_LATERAL: float = 2.5
const FOLGA_EQUILIBRIO: float = 0.9


## `faixa` é o desvio que o piloto procura seguir, para dois carrinhos não andarem
## colados no meio da rua.
static func virar(carrinho: Carrinho, faixa: float = 0.0) -> float:
	var velocidade: float = carrinho.velocidade
	if velocidade < 0.5:
		return 0.0
	var curvatura: float = carrinho.ladeira.trecho_em(carrinho.distancia).curvatura()
	var desejada: float = velocidade * velocidade * curvatura - carrinho.puxao()
	var fora: float = carrinho.desvio - faixa
	desejada -= GANHO_DESVIO * fora + GANHO_LATERAL * carrinho.velocidade_lateral
	var por_volante: float = velocidade * carrinho.balanco.taxa_virar
	var maximo: float = minf(1.0, FOLGA_EQUILIBRIO * carrinho.limite_equilibrio() / por_volante)
	return clampf(desejada / por_volante, -maximo, maximo)
