class_name Dificuldade
extends Resource
## O que muda entre fácil, médio e difícil (GDD, seção 3, Dificuldade).
## Obstáculos e rivais entram com as histórias deles.

@export var nome: String = "médio"
## Batida a partir desta velocidade derruba.
@export var batida_derruba_ms: float = 7.0
## Quantas peças aparecem na rua em cada ladeira.
@export var pecas_achadas: int = 6
