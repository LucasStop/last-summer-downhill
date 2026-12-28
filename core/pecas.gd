class_name Pecas
extends RefCounted
## Peças que faltam no carrinho. A ordem de perda vem do GDD (seção 3, Tombo e peças).

enum Peca { ENFEITE, ASSENTO, FREIO, RODA_1, RODA_2, RODA_3, RODA_4 }

const NENHUMA: int = -1
const ORDEM_PERDA: Array[Peca] = [
	Peca.ENFEITE,
	Peca.ASSENTO,
	Peca.FREIO,
	Peca.RODA_1,
	Peca.RODA_2,
	Peca.RODA_3,
	Peca.RODA_4,
]
const RODAS: Array[Peca] = [Peca.RODA_1, Peca.RODA_2, Peca.RODA_3, Peca.RODA_4]

var faltando: Array[Peca] = []


func falta(peca: Peca) -> bool:
	return faltando.has(peca)


func rodas_faltando() -> int:
	var total: int = 0
	for roda: Peca in RODAS:
		if falta(roda):
			total += 1
	return total


func sem_rodas() -> bool:
	return rodas_faltando() == RODAS.size()


## Tira a próxima peça da ordem e devolve qual foi, ou NENHUMA se não sobrou nada.
func perder_proxima() -> int:
	for peca: Peca in ORDEM_PERDA:
		if not falta(peca):
			faltando.append(peca)
			return peca
	return NENHUMA


## Conserta a falta mais grave (a última da ordem de perda) e devolve qual foi,
## ou NENHUMA se não faltava nada.
func consertar_mais_grave() -> int:
	for i: int in range(ORDEM_PERDA.size() - 1, -1, -1):
		var peca: Peca = ORDEM_PERDA[i]
		if falta(peca):
			faltando.erase(peca)
			return peca
	return NENHUMA


## Deixa o carrinho com o número de rodas dado, sem mexer nas outras peças.
func ficar_com_rodas(quantas: int) -> void:
	for roda: Peca in RODAS:
		faltando.erase(roda)
	for i: int in range(quantas, RODAS.size()):
		faltando.append(RODAS[i])
