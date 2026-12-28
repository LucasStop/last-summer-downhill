class_name Descida
extends RefCounted
## Uma descida de um carrinho numa ladeira: passos, tombo, volta à pista e chegada.

enum Estado { DESCENDO, LEVANTANDO, VOLTANDO }

var balanco: Balanco
var ladeira: Ladeira
var carrinho: Carrinho
var estado: Estado = Estado.DESCENDO
## Passos da simulação desde a largada. O tempo é contado em passos.
var passos: int = 0
var chegou: bool = false
var tombos: int = 0
var voltas: int = 0
## Peça perdida no último tombo, ou Pecas.NENHUMA.
var ultima_perdida: int = Pecas.NENHUMA

var _espera: int = 0
var _rodas_na_volta: bool = false


func _init(p_balanco: Balanco, p_ladeira: Ladeira) -> void:
	balanco = p_balanco
	ladeira = p_ladeira
	carrinho = Carrinho.new(balanco, ladeira)


func passo(virar: float, frear: bool) -> void:
	if chegou:
		return
	passos += 1
	if estado != Estado.DESCENDO:
		_esperar()
		return
	carrinho.passo(virar, frear)
	if carrinho.tombou:
		_tombar()
	elif _fora_da_pista():
		_sair_da_pista()
	if carrinho.distancia >= ladeira.comprimento():
		chegou = true


func tempo_s() -> float:
	return passos * balanco.passo_s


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
