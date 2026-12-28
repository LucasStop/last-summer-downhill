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
## No carrinho dividido, alguém está segurando as peças e pegando as que aparecem
## ao lado.
var pegando: bool = false
## No carrinho dividido, buraco sem ninguém segurando solta uma peça.
var buracos_soltam: bool = false
## Peça que soltou no último buraco, ou Pecas.NENHUMA.
var ultima_solta: int = Pecas.NENHUMA
## Quem caiu da conexão: o carrinho encosta e some (GDD, casos de borda).
var abandonou: bool = false

var _espera: int = 0
var _rodas_na_volta: bool = false


func _init(p_balanco: Balanco, p_ladeira: Ladeira, p_dificuldade: Dificuldade = null) -> void:
	balanco = p_balanco
	ladeira = p_ladeira
	dificuldade = p_dificuldade if p_dificuldade else Dificuldade.new()
	carrinho = Carrinho.new(balanco, ladeira)
	pecas_rua = ladeira.pecas_rua.slice(0, dificuldade.pecas_achadas)


func passo(virar: float, frear: bool) -> void:
	if chegou or abandonou:
		return
	passos += 1
	if estado != Estado.DESCENDO:
		_esperar()
		return
	var antes: float = carrinho.distancia
	carrinho.passo(virar, frear)
	_pegar_pecas(antes)
	if _buraco_solta(antes):
		_soltar_peca()
	elif carrinho.tombou:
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
		elif peca.x > antes and absf(carrinho.desvio - peca.y) <= _raio_pegar():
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


func _buraco_solta(antes: float) -> bool:
	if not buracos_soltam or pegando:
		return false
	for buraco: float in ladeira.buracos:
		if buraco > antes and buraco <= carrinho.distancia:
			return true
	return false


## Sem ninguém segurando, o buraco solta a peça mais frouxa: a próxima da ordem.
## Sem rodas, o carrinho volta como no tombo.
func _soltar_peca() -> void:
	ultima_solta = carrinho.pecas.perder_proxima()
	if carrinho.pecas.sem_rodas():
		_parar()
		_rodas_na_volta = true
		_mudar(Estado.VOLTANDO, balanco.volta_s)


func _raio_pegar() -> float:
	return balanco.raio_pegar_ao_lado_m if pegando else balanco.raio_pegar_m


## Tudo o que muda durante a descida, para a rede guardar e voltar no tempo.
func salvar() -> Array:
	var c: Carrinho = carrinho
	return [
		c.distancia,
		c.desvio,
		c.velocidade,
		c.velocidade_lateral,
		c.equilibrio,
		PackedInt32Array(c.pecas.faltando),
		estado,
		passos,
		chegou,
		tombos,
		voltas,
		ultima_perdida,
		ultima_consertada,
		achadas,
		guardadas,
		pecas_rua,
		_espera,
		_rodas_na_volta,
		abandonou,
		ultima_solta,
	]


func carregar(dados: Array) -> void:
	if dados.size() != 20:
		return
	var c: Carrinho = carrinho
	c.distancia = dados[0]
	c.desvio = dados[1]
	c.velocidade = dados[2]
	c.velocidade_lateral = dados[3]
	c.equilibrio = dados[4]
	c.pecas.faltando.clear()
	for peca: int in dados[5] as PackedInt32Array:
		c.pecas.faltando.append(peca as Pecas.Peca)
	estado = dados[6] as Estado
	passos = dados[7]
	chegou = dados[8]
	tombos = dados[9]
	voltas = dados[10]
	ultima_perdida = dados[11]
	ultima_consertada = dados[12]
	achadas = dados[13]
	guardadas = dados[14]
	pecas_rua = dados[15]
	_espera = dados[16]
	_rodas_na_volta = dados[17]
	abandonou = dados[18]
	ultima_solta = dados[19]
