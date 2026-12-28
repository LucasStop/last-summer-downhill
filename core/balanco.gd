class_name Balanco
extends Resource
## Números de balanceamento da descida. Os valores ficam em data/balanco.tres;
## o código nunca repete um número daqui. Origem: GDD, seção 4.

## Duração de um passo fixo da simulação.
@export var passo_s: float = 1.0 / 60.0
@export var gravidade: float = 9.81

@export_group("Descida")
## Coeficiente de atrito com as quatro rodas.
@export var atrito_rodas: float = 0.02
## Resistência do ar, por metro: desaceleração = valor × velocidade².
@export var resistencia_ar: float = 0.004
## Abaixo desta velocidade a criança empurra com o pé, sem botão.
@export var empurrao_ate_ms: float = 3.0
## Aceleração do empurrão com o pé.
@export var empurrao_aceleracao: float = 1.0
## Desaceleração do freio.
@export var freio: float = 5.0

@export_group("Peças que faltam")
## Atrito a mais por roda perdida.
@export var atrito_por_roda: float = 0.01
## Sem freio, a criança freia com o pé.
@export var freio_pe: float = 2.5
## Sem assento, o limite de equilíbrio cai para esta fração.
@export var fator_limite_sem_assento: float = 0.7
## Puxão lateral por roda perdida, em 1/s: aceleração = valor × rodas × velocidade.
@export var puxao_por_roda: float = 0.06

## Distância lateral até onde o carrinho pega a peça ao passar por ela.
@export var raio_pegar_m: float = 1.2

@export_group("Tombo e volta")
## Tempo para levantar depois do tombo, parado e sem controle.
@export var levantar_s: float = 1.5
## Tempo até voltar ao último risco de giz.
@export var volta_s: float = 4.0
## Rodas com que o carrinho volta quando perdeu todas.
@export var rodas_na_volta: int = 2

@export_group("Curva e equilíbrio")
## Força de curva pedida por unidade de volante e de velocidade (1/s).
@export var taxa_virar: float = 0.6
## Maior aceleração lateral que as rodas seguram.
@export var aderencia_lateral: float = 8.0
## Quanto a velocidade lateral some a cada segundo.
@export var amortecimento_lateral: float = 3.0
## Força de curva aguentada antes de perder o equilíbrio (m/s²).
@export var limite_equilibrio: float = 5.0
## Folga do peso do corpo indo para a curva sozinho, no carrinho individual.
@export var peso_automatico: float = 1.0
## Equilíbrio perdido por segundo para cada m/s² acima do limite.
@export var perda_equilibrio: float = 0.5
## Equilíbrio recuperado por segundo dentro do limite.
@export var recuperacao_equilibrio: float = 0.8
## Abaixo deste equilíbrio o carrinho treme e chia, mesmo sem perder mais.
@export var aviso_equilibrio: float = 0.6
## No carrinho dividido: folga máxima de quem joga o peso certo, ou perda de quem erra.
@export var peso_manual_max: float = 2.0

@export_group("Com amigos")
## Tamanho do carrinho para a batida entre carrinhos.
@export var comprimento_carrinho_m: float = 1.4
@export var largura_carrinho_m: float = 0.9
## Velocidade lateral com que dois carrinhos se afastam depois de bater.
@export var empurrao_batida_ms: float = 1.5
## Quem chega espera os outros por este tempo, no máximo (GDD, cada um no seu).
@export var espera_chegada_s: float = 60.0
## Chegadas com diferença menor que esta são empate (GDD, casos de borda).
@export var empate_s: float = 0.05
## Aviso antes da troca de funções no risco de giz.
@export var aviso_troca_s: float = 3.0
## No carrinho dividido, quem pega alcança peças até esta distância do carrinho.
@export var raio_pegar_ao_lado_m: float = 3.0
