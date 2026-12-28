class_name Ladeira
extends Resource
## Linha central da ladeira: trechos em sequência, da largada à chegada.

@export var nome: String = ""
@export var trechos: Array[Trecho] = []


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
