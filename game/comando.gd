class_name Comando
extends Node
## Comando de um jogador, que pertence a ele; o resto da partida é de quem hospeda.
## O netfox lê estes campos a cada passo (input_properties).

var virar: float = 0.0
var frear: bool = false
## Inclinação, no carrinho dividido. Usa as mesmas teclas de virar (GDD, seção 5).
var peso: float = 0.0
## Segurar e pegar, no carrinho dividido. Usa a mesma tecla de frear.
var pegar: bool = false

## O computador joga por esta pessoa (teste e demonstração).
var piloto: bool = false
## Carrinho que o piloto olha.
var descida: Descida
## Com semente, o piloto freia em pulsos, para a rede ter o que prever.
var semente: int = 0
## Faixa que o piloto segue.
var faixa: float = 0.0
## Caiu da conexão: o comando dele não vale mais.
var saiu: bool = false


func _ready() -> void:
	if is_multiplayer_authority():
		NetworkTime.before_tick_loop.connect(juntar)


func _exit_tree() -> void:
	if NetworkTime.before_tick_loop.is_connected(juntar):
		NetworkTime.before_tick_loop.disconnect(juntar)


func juntar() -> void:
	if piloto and descida != null:
		virar = Piloto.virar(descida.carrinho, faixa)
		peso = signf(virar)
		frear = semente != 0 and (NetworkTime.tick + semente * 37) % 400 < 25
		pegar = true
		return
	virar = Controls.virar()
	frear = Controls.frear()
	peso = virar
	pegar = frear


func lista() -> Array:
	if saiu:
		return [0.0, false, 0.0, false]
	return [virar, frear, peso, pegar]
