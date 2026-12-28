class_name Corrida
extends RefCounted
## Regras entre carrinhos na mesma ladeira: batida e ordem de chegada. Só quem
## hospeda chama `bater_entre`; os outros recebem o resultado (ADR 0002).


## Separa e derruba os carrinhos que se encostaram neste passo. Devolve quantas
## batidas houve.
static func bater_entre(descidas: Array[Descida], balanco: Balanco) -> int:
	var batidas: int = 0
	for i: int in descidas.size():
		for j: int in range(i + 1, descidas.size()):
			if _bater(descidas[i], descidas[j], balanco):
				batidas += 1
	return batidas


static func _bater(a: Descida, b: Descida, balanco: Balanco) -> bool:
	if a.chegou or b.chegou or a.abandonou or b.abandonou:
		return false
	if a.estado != Descida.Estado.DESCENDO or b.estado != Descida.Estado.DESCENDO:
		return false
	var ca: Carrinho = a.carrinho
	var cb: Carrinho = b.carrinho
	if absf(ca.distancia - cb.distancia) >= balanco.comprimento_carrinho_m:
		return false
	if absf(ca.desvio - cb.desvio) >= balanco.largura_carrinho_m:
		return false
	var relativa: float = absf(ca.velocidade - cb.velocidade)
	relativa += absf(ca.velocidade_lateral - cb.velocidade_lateral)
	# Quem vem atrás encosta em quem vai na frente e não passa por dentro dele.
	var de_tras: Carrinho = ca if ca.distancia < cb.distancia else cb
	var da_frente: Carrinho = cb if de_tras == ca else ca
	de_tras.velocidade = minf(de_tras.velocidade, da_frente.velocidade)
	var lado: float = 1.0 if ca.desvio >= cb.desvio else -1.0
	ca.velocidade_lateral = lado * balanco.empurrao_batida_ms
	cb.velocidade_lateral = -lado * balanco.empurrao_batida_ms
	a.bater(relativa)
	b.bater(relativa)
	return true


## Acabou quando todos os que ficaram chegaram, ou quando o primeiro já esperou
## o bastante. `passos` é quanto a corrida já durou.
static func acabou(descidas: Array[Descida], passos: int, balanco: Balanco) -> bool:
	var primeira: int = -1
	var faltam: bool = false
	for descida: Descida in descidas:
		if descida.abandonou:
			continue
		if descida.chegou:
			primeira = descida.passos if primeira < 0 else mini(primeira, descida.passos)
		else:
			faltam = true
	if not faltam:
		return true
	return primeira >= 0 and (passos - primeira) * balanco.passo_s >= balanco.espera_chegada_s


## Índices das descidas na ordem de chegada; quem não chegou fica de fora.
## Diferença menor que o empate vira o mesmo lugar.
static func ordem_de_chegada(descidas: Array[Descida], balanco: Balanco) -> Array[Array]:
	var chegaram: Array[int] = []
	for i: int in descidas.size():
		if descidas[i].chegou:
			chegaram.append(i)
	chegaram.sort_custom(
		func(x: int, y: int) -> bool: return descidas[x].passos < descidas[y].passos
	)
	var lugares: Array[Array] = []
	for i: int in chegaram:
		var tempo: float = descidas[i].tempo_s()
		if not lugares.is_empty():
			var primeiro: int = lugares[lugares.size() - 1][0]
			if tempo - descidas[primeiro].tempo_s() < balanco.empate_s:
				lugares[lugares.size() - 1].append(i)
				continue
		lugares.append([i])
	return lugares
