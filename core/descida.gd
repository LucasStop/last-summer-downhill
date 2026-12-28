class_name Descida
extends RefCounted
## Uma descida de um carrinho numa ladeira: passos, tombo e chegada.

var balanco: Balanco
var ladeira: Ladeira
var carrinho: Carrinho
## Passos da simulação desde a largada. O tempo é contado em passos.
var passos: int = 0
var chegou: bool = false
var tombos: int = 0


func _init(p_balanco: Balanco, p_ladeira: Ladeira) -> void:
	balanco = p_balanco
	ladeira = p_ladeira
	carrinho = Carrinho.new(balanco, ladeira)


func passo(virar: float, frear: bool) -> void:
	if chegou:
		return
	carrinho.passo(virar, frear)
	passos += 1
	if carrinho.tombou:
		_tombar()
	if carrinho.distancia >= ladeira.comprimento():
		chegou = true


func tempo_s() -> float:
	return passos * balanco.passo_s


func _tombar() -> void:
	tombos += 1
	carrinho.equilibrio = 1.0
