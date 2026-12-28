class_name Ladeira
extends Resource
## Linha central da ladeira: trechos em sequência, da largada à chegada.

@export var nome: String = ""
@export var trechos: Array[Trecho] = []
## Distâncias dos riscos de giz no chão, em metros desde a largada, em ordem.
@export var riscos_giz: PackedFloat32Array = PackedFloat32Array()
## Peças na rua: x é a distância desde a largada, y o desvio da linha central.
## A dificuldade usa as primeiras da lista.
@export var pecas_rua: PackedVector2Array = PackedVector2Array()
## Buracos, por distância. No carrinho dividido, passar num buraco sem ninguém
## segurando solta a peça mais frouxa.
@export var buracos: PackedFloat32Array = PackedFloat32Array()


static func reta(comprimento: float, inclinacao: float, largura: float = 8.0) -> Ladeira:
	var ladeira: Ladeira = Ladeira.new()
	ladeira.trechos = [Trecho.criar(comprimento, inclinacao, 0.0, largura)]
	return ladeira


func comprimento() -> float:
	var total: float = 0.0
	for trecho: Trecho in trechos:
		total += trecho.comprimento_m
	return total


## Trecho em que está a distância dada. Depois da chegada, devolve o último.
func trecho_em(distancia: float) -> Trecho:
	var inicio: float = 0.0
	for trecho: Trecho in trechos:
		inicio += trecho.comprimento_m
		if distancia < inicio:
			return trecho
	return trechos[trechos.size() - 1]


## Último risco de giz até a distância dada. A largada conta como risco.
func ultimo_risco(distancia: float) -> float:
	var ultimo: float = 0.0
	for risco: float in riscos_giz:
		if risco <= distancia:
			ultimo = maxf(ultimo, risco)
	return ultimo
