class_name Partida
extends Node3D
## Descida com amigos (rede local, issue rede-local). Todos os carrinhos ficam num
## nó só, para quem hospeda decidir as batidas dentro do mesmo passo (ADR 0002).
## Cada um no seu: um carrinho por pessoa. Todos no mesmo: um carrinho, e cada
## pessoa manda o comando da própria função.

## Fica no lugar enquanto o relógio da largada não chega.
signal todos_chegaram(ordem: Array[Array])

var balanco: Balanco
var ladeira: Ladeira
var dificuldade: Dificuldade
var jogadores: Array[int] = []
var dividido: bool = false
var largada: int = 0
var descidas: Array[Descida] = []
var comandos: Dictionary[int, Comando] = {}
var funcoes: Dictionary[int, int] = {}
## Para o teste de rede: o primeiro resultado de cada passo (a previsão) e o último
## (depois das correções). Tick -> uma linha por carrinho.
var registrar: bool = false
var primeiro: Dictionary[int, Array] = {}
var ultimo: Dictionary[int, Array] = {}

## Estado de todos os carrinhos, para o netfox guardar e voltar no tempo.
var estado: Array:
	get:
		var tudo: Array = []
		for descida: Descida in descidas:
			tudo.append(descida.salvar())
		return tudo
	set(valor):
		if valor.size() != descidas.size():
			return
		for i: int in descidas.size():
			descidas[i].carregar(valor[i])

var _avisou: bool = false
var _ultimo_tick: int = 0
## Batidas por passo: o host refaz passos quando chega comando atrasado.
var _batidas_por_tick: Dictionary[int, int] = {}


func _init(
	p_balanco: Balanco,
	p_ladeira: Ladeira,
	p_dificuldade: Dificuldade,
	p_jogadores: Array[int],
	p_dividido: bool,
	p_largada: int,
) -> void:
	name = "Partida"
	balanco = p_balanco
	ladeira = p_ladeira
	dificuldade = p_dificuldade
	jogadores = p_jogadores
	dividido = p_dividido
	largada = p_largada
	set_multiplayer_authority(1)
	var carrinhos: int = 1 if dividido else jogadores.size()
	for i: int in carrinhos:
		var descida: Descida = Descida.new(balanco, ladeira, dificuldade)
		descida.carrinho.desvio = 0.0 if dividido else (i - (carrinhos - 1) / 2.0) * 1.5
		descida.carrinho.peso_manual = dividido
		descidas.append(descida)
	if dividido:
		funcoes = Funcoes.dividir(jogadores)
	for id: int in jogadores:
		var comando: Comando = Comando.new()
		comando.name = str(id)
		comando.set_multiplayer_authority(id)
		comando.descida = descidas[descida_de(id)]
		comando.faixa = comando.descida.carrinho.desvio
		comandos[id] = comando
		add_child(comando)
	_ligar_netfox()


func _ligar_netfox() -> void:
	var sync: RollbackSynchronizer = RollbackSynchronizer.new()
	sync.root = self
	sync.state_properties = [":estado"]
	var entradas: Array[String] = []
	for id: int in jogadores:
		for campo: String in ["virar", "frear", "peso", "pegar"]:
			entradas.append("%d:%s" % [id, campo])
	sync.input_properties = entradas
	# Sem isto, ninguém anda enquanto falta o comando de alguém: cada um prevê os
	# carrinhos com o último comando que recebeu (ADR 0002).
	sync.enable_prediction = true
	add_child(sync)


## Índice do carrinho de cada jogador.
func descida_de(id: int) -> int:
	return 0 if dividido else jogadores.find(id)


func _rollback_tick(_delta: float, tick: int, is_fresh: bool) -> void:
	if tick < largada:
		return
	_ultimo_tick = maxi(_ultimo_tick, tick)
	var bateu: int = 0
	if dividido:
		var por_id: Dictionary[int, Array] = {}
		for id: int in comandos:
			por_id[id] = comandos[id].lista()
		var junto: Array = Funcoes.juntar(funcoes, por_id)
		var descida: Descida = descidas[0]
		descida.carrinho.peso = junto[2]
		descida.pegando = junto[3]
		descida.passo(junto[0], junto[1])
	else:
		for id: int in jogadores:
			var comando: Comando = comandos[id]
			descidas[descida_de(id)].passo(comando.virar, comando.frear)
		bateu = Corrida.bater_entre(descidas, balanco)
	_batidas_por_tick[tick] = bateu
	if registrar:
		_anotar(tick, is_fresh, bateu)
	if not _avisou and terminou():
		_avisou = true
		todos_chegaram.emit(ordem())


func _anotar(tick: int, is_fresh: bool, bateu: int) -> void:
	var linhas: Array = []
	for descida: Descida in descidas:
		var c: Carrinho = descida.carrinho
		linhas.append([c.distancia, c.desvio, descida.estado, descida.tombos, bateu])
	if is_fresh and not primeiro.has(tick):
		primeiro[tick] = linhas
	ultimo[tick] = linhas


func total_de_batidas() -> int:
	var total: int = 0
	for tick: int in _batidas_por_tick:
		total += _batidas_por_tick[tick]
	return total


func terminou() -> bool:
	return Corrida.acabou(descidas, _ultimo_tick - largada + 1, balanco)


## Quem caiu da conexão. Todos os lados chamam, ao saber da queda. No carrinho
## dividido, as funções dele passam a outro na hora (US-06).
func saiu(id: int) -> void:
	if not jogadores.has(id) or comandos[id].saiu:
		return
	comandos[id].saiu = true
	if dividido:
		var ficaram: Array[int] = []
		for outro: int in jogadores:
			if not comandos[outro].saiu:
				ficaram.append(outro)
		if not ficaram.is_empty():
			funcoes = Funcoes.dividir(ficaram)
	else:
		descidas[descida_de(id)].abandonou = true


func ordem() -> Array[Array]:
	return Corrida.ordem_de_chegada(descidas, balanco)
