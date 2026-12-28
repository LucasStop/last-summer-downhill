class_name Carrinho
extends RefCounted
## Conta do carrinho sobre a linha da ladeira, em passo fixo (ADR 0002).
## Não conhece cena nem rede: recebe o comando e devolve o estado.

var balanco: Balanco
var ladeira: Ladeira
var pecas: Pecas = Pecas.new()
## Lado para onde a roda que falta puxa: 1 direita, -1 esquerda.
var lado_puxao: float = 1.0
## No carrinho dividido, alguém cuida do peso: sem a folga automática, conta a
## inclinação que essa pessoa pede.
var peso_manual: bool = false
## Inclinação pedida, de -1 (esquerda) a 1 (direita).
var peso: float = 0.0

## Metros percorridos desde a largada.
var distancia: float = 0.0
## Metros para a direita da linha central.
var desvio: float = 0.0
var velocidade: float = 0.0
var velocidade_lateral: float = 0.0
## De 1 (firme) a 0 (tomba).
var equilibrio: float = 1.0
## Força de curva pedida no último passo, em m/s².
var carga_lateral: float = 0.0
## O carrinho treme e chia: o tombo está perto.
var avisando: bool = false
## Verdadeiro só no passo em que o equilíbrio acabou.
var tombou: bool = false
var empurrando: bool = false

## Lado da curva pedida no último passo, para saber se o peso foi para o lado certo.
var _lado_curva: float = 0.0


func _init(p_balanco: Balanco, p_ladeira: Ladeira) -> void:
	balanco = p_balanco
	ladeira = p_ladeira


## Avança um passo fixo. `virar` vai de -1 (esquerda) a 1 (direita).
func passo(virar: float, frear: bool) -> void:
	var dt: float = balanco.passo_s
	var trecho: Trecho = ladeira.trecho_em(distancia)
	_avancar(trecho.inclinacao_rad(), frear, dt)
	_virar(clampf(virar, -1.0, 1.0), trecho.curvatura(), dt)


func atrito() -> float:
	return balanco.atrito_rodas + balanco.atrito_por_roda * pecas.rodas_faltando()


func forca_freio() -> float:
	if pecas.falta(Pecas.Peca.FREIO):
		return balanco.freio_pe
	return balanco.freio


func limite_equilibrio() -> float:
	var limite: float = balanco.limite_equilibrio
	if pecas.falta(Pecas.Peca.ASSENTO):
		limite *= balanco.fator_limite_sem_assento
	if not peso_manual:
		return limite + balanco.peso_automatico
	# Inclinar para o lado da curva dá folga; para o outro, tira.
	return maxf(0.0, limite + clampf(peso, -1.0, 1.0) * _lado_curva * balanco.peso_manual_max)


## Aceleração lateral da roda que falta, que puxa o carrinho para um lado.
func puxao() -> float:
	return lado_puxao * balanco.puxao_por_roda * pecas.rodas_faltando() * velocidade


## Só efeito: com duas rodas ou menos, o eixo arrasta no chão.
func faiscando() -> bool:
	return pecas.rodas_faltando() >= 2 and velocidade > 0.0


func _avancar(inclinacao: float, frear: bool, dt: float) -> void:
	var g: float = balanco.gravidade
	var aceleracao: float = g * sin(inclinacao) - atrito() * g * cos(inclinacao)
	aceleracao -= balanco.resistencia_ar * velocidade * velocidade
	empurrando = not frear and velocidade < balanco.empurrao_ate_ms
	if frear:
		aceleracao -= forca_freio()
	elif empurrando:
		aceleracao += balanco.empurrao_aceleracao
	velocidade = maxf(0.0, velocidade + aceleracao * dt)
	distancia += velocidade * dt


func _virar(virar: float, curvatura: float, dt: float) -> void:
	_lado_curva = signf(virar)
	carga_lateral = absf(virar) * velocidade * balanco.taxa_virar
	var comando: float = signf(virar) * minf(carga_lateral, balanco.aderencia_lateral)
	var lateral: float = comando - velocidade * velocidade * curvatura + puxao()
	velocidade_lateral += (lateral - balanco.amortecimento_lateral * velocidade_lateral) * dt
	desvio += velocidade_lateral * dt
	var excesso: float = carga_lateral - limite_equilibrio()
	if excesso > 0.0:
		equilibrio -= excesso * balanco.perda_equilibrio * dt
	else:
		equilibrio = minf(1.0, equilibrio + balanco.recuperacao_equilibrio * dt)
	tombou = equilibrio <= 0.0
	equilibrio = maxf(0.0, equilibrio)
	avisando = excesso > 0.0 or equilibrio < balanco.aviso_equilibrio
