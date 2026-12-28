class_name Funcoes
extends RefCounted
## Funções no carrinho dividido (GDD, Com amigos, todos no mesmo carrinho).
## Cada pessoa manda só o comando da própria função; aqui eles viram um comando só.

enum Funcao { VIRAR, PESO, FREAR, PEGAR }

## Com menos gente, alguém acumula (proposta do GDD).
const DIVISAO: Dictionary[int, Array] = {
	1: [[Funcao.VIRAR, Funcao.PESO, Funcao.FREAR, Funcao.PEGAR]],
	2: [[Funcao.VIRAR, Funcao.PESO], [Funcao.FREAR, Funcao.PEGAR]],
	3: [[Funcao.VIRAR], [Funcao.PESO], [Funcao.FREAR, Funcao.PEGAR]],
	4: [[Funcao.VIRAR], [Funcao.PESO], [Funcao.FREAR], [Funcao.PEGAR]],
}


## Quem cuida de cada função, na ordem dos jogadores.
static func dividir(jogadores: Array[int]) -> Dictionary[int, int]:
	var dono: Dictionary[int, int] = {}
	var grupos: Array = DIVISAO[clampi(jogadores.size(), 1, 4)]
	for i: int in grupos.size():
		for funcao: int in grupos[i]:
			dono[funcao] = jogadores[i]
	return dono


## Junta os comandos: cada valor vem só de quem cuida dele.
## `comandos` leva o id de cada jogador ao comando dele: [virar, frear, peso, pegar].
static func juntar(dono: Dictionary[int, int], comandos: Dictionary[int, Array]) -> Array:
	return [
		_valor(dono, comandos, Funcao.VIRAR, 0, 0.0),
		_valor(dono, comandos, Funcao.FREAR, 1, false),
		_valor(dono, comandos, Funcao.PESO, 2, 0.0),
		_valor(dono, comandos, Funcao.PEGAR, 3, false),
	]


static func _valor(
	dono: Dictionary[int, int],
	comandos: Dictionary[int, Array],
	funcao: Funcao,
	campo: int,
	padrao: Variant,
) -> Variant:
	var comando: Array = comandos.get(dono.get(funcao, -1), [])
	return comando[campo] if comando.size() > campo else padrao
