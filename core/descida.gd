class_name Descida
extends RefCounted
## Uma descida de um carrinho numa ladeira: passos, tombo, volta à pista, peças na rua
## e chegada.

enum Estado { DESCENDO, LEVANTANDO, VOLTANDO }

var balanco: Balanco
var ladeira: Ladeira
var dificuldade: Dificuldade
var carrinho: Carrinho
var estado: Estado = Estado.DESCENDO
## Passos da simulação desde a largada. O tempo é contado em passos.
var passos: int = 0
var chegou: bool = false
var tombos: int = 0
var voltas: int = 0
## Peça perdida no último tombo, ou Pecas.NENHUMA.
var ultima_perdida: int = Pecas.NENHUMA
## Peça consertada na última peça achada, ou Pecas.NENHUMA.
var ultima_consertada: int = Pecas.NENHUMA
## Peças pegas na rua nesta descida.
var achadas: int = 0
## Peças que vão para a garagem: só contam ao chegar.
var guardadas: int = 0
## Peças ainda na rua, por distância.
var pecas_rua: PackedVector2Array = PackedVector2Array()

var _espera: int = 0
var _rodas_na_volta: bool = false


func _init(p_balanco: Balanco, p_ladeira: Ladeira, p_dificuldade: Dificuldade = null) -> void:
	balanco = p_balanco
	ladeira = p_ladeira
	dificuldade = p_dificuldade if p_dificuldade else Dificuldade.new()
	carrinho = Carrinho.new(balanco, ladeira)
	pecas_rua = ladeira.pecas_rua.slice(0, dificuldade.pecas_achadas)


func passo(virar: float, frear: bool) -> void:
	if chegou:
		return
	passos += 1
	if estado != Estado.DESCENDO:
		_esperar()
		return
	var antes: float = carrinho.distancia
	carrinho.passo(virar, frear)
	_pegar_pecas(antes)
	if carrinho.tombou:
		_tombar()
	elif _fora_da_pista():
		_sair_da_pista()
	if carrinho.distancia >= ladeira.comprimento():
		chegou = true
		guardadas = achadas


func tempo_s() -> float:
	return passos * balanco.passo_s


## Batida contra obstáculo ou outro carrinho. Derruba a partir da velocidade da
## dificuldade; devolve se derrubou.
func bater(velocidade_relativa: float) -> bool:
	if chegou or estado != Estado.DESCENDO:
		return false
	if velocidade_relativa < dificuldade.batida_derruba_ms:
		return false
	_tombar()
	return true


## Pega as peças por onde o carrinho passou neste passo. A que fica para trás some.
func _pegar_pecas(antes: float) -> void:
	var restantes: PackedVector2Array = PackedVector2Array()
	for peca: Vector2 in pecas_rua:
		if peca.x > carrinho.distancia:
			restantes.append(peca)
		elif peca.x > antes and absf(carrinho.desvio - peca.y) <= balanco.raio_pegar_m:
			achadas += 1
			ultima_consertada = carrinho.pecas.consertar_mais_grave()
	pecas_rua = restantes


func _fora_da_pista() -> bool:
	var meia: float = ladeira.trecho_em(carrinho.distancia).largura_m / 2.0
	return absf(carrinho.desvio) > meia


func _tombar() -> void:
	tombos += 1
	ultima_perdida = carrinho.pecas.perder_proxima()
	_parar()
	if carrinho.pecas.sem_rodas():
		_rodas_na_volta = true
		_mudar(Estado.VOLTANDO, balanco.volta_s)
	else:
		_mudar(Estado.LEVANTANDO, balanco.levantar_s)


## Sair da ladeira também conta como volta, sem perder peça (GDD).
func _sair_da_pista() -> void:
	_parar()
	_rodas_na_volta = false
	_mudar(Estado.VOLTANDO, balanco.volta_s)


func _parar() -> void:
	carrinho.velocidade = 0.0
	carrinho.velocidade_lateral = 0.0
	carrinho.equilibrio = 1.0
	carrinho.avisando = false


func _mudar(novo: Estado, segundos: float) -> void:
	estado = novo
	_espera = roundi(segundos / balanco.passo_s)


func _esperar() -> void:
	_espera -= 1
	if _espera > 0:
		return
	if estado == Estado.VOLTANDO:
		voltas += 1
		carrinho.distancia = ladeira.ultimo_risco(carrinho.distancia)
		carrinho.desvio = 0.0
		if _rodas_na_volta:
			carrinho.pecas.ficar_com_rodas(balanco.rodas_na_volta)
	estado = Estado.DESCENDO
