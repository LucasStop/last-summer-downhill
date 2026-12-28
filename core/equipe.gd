class_name Equipe
extends RefCounted
## Quem cuida de cada função no carrinho dividido, e quando elas trocam (US-06).
## As funções trocam depois de um tombo e em cada risco de giz, com aviso antes
## do risco (GDD, Com amigos, todos no mesmo carrinho).

var balanco: Balanco
## Quem ainda está na descida, na ordem da sala.
var jogadores: Array[int] = []
## Quantas vezes as funções já trocaram: cada troca passa todas para o próximo.
var trocas: int = 0


func _init(p_balanco: Balanco, p_jogadores: Array[int]) -> void:
	balanco = p_balanco
	jogadores = p_jogadores.duplicate()


## Função -> jogador, agora.
func dono() -> Dictionary[int, int]:
	if jogadores.is_empty():
		return {}
	var girados: Array[int] = []
	for i: int in jogadores.size():
		girados.append(jogadores[(i + trocas) % jogadores.size()])
	return Funcoes.dividir(girados)


## Funções de um jogador, agora.
func funcoes_de(id: int) -> Array[int]:
	var minhas: Array[int] = []
	var donos: Dictionary[int, int] = dono()
	for funcao: int in donos:
		if donos[funcao] == id:
			minhas.append(funcao)
	minhas.sort()
	return minhas


## Chamado depois de cada passo. Devolve se as funções trocaram.
func observar(descida: Descida, antes: float, tombou_agora: bool) -> bool:
	if tombou_agora or _passou_risco(descida.ladeira, antes, descida.carrinho.distancia):
		trocas += 1
		return true
	return false


## Faltam até 3 segundos para o próximo risco de giz.
func avisando(descida: Descida) -> bool:
	var c: Carrinho = descida.carrinho
	if descida.estado != Descida.Estado.DESCENDO or c.velocidade <= 0.0:
		return false
	for risco: float in descida.ladeira.riscos_giz:
		if risco > c.distancia:
			return (risco - c.distancia) / c.velocidade <= balanco.aviso_troca_s
	return false


## Quem caiu da conexão: as funções dele passam a outro na hora.
func sair(id: int) -> void:
	jogadores.erase(id)


func salvar() -> Array:
	return [PackedInt32Array(jogadores), trocas]


func carregar(dados: Array) -> void:
	if dados.size() != 2:
		return
	jogadores.clear()
	for id: int in dados[0] as PackedInt32Array:
		jogadores.append(id)
	trocas = dados[1]


func _passou_risco(ladeira: Ladeira, antes: float, agora: float) -> bool:
	for risco: float in ladeira.riscos_giz:
		if risco > antes and risco <= agora:
			return true
	return false
