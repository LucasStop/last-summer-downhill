class_name Trecho
extends Resource
## Um pedaço da linha central da ladeira.

@export var comprimento_m: float = 100.0
## Inclinação para baixo, em porcentagem (6,5 quer dizer 6,5 m de queda a cada 100 m).
@export var inclinacao_pct: float = 6.0
## Quanto a rua vira ao longo do trecho, em graus. Positivo vira para a direita.
@export var curva_graus: float = 0.0
@export var largura_m: float = 8.0


static func criar(
	comprimento: float, inclinacao: float, curva: float = 0.0, largura: float = 8.0
) -> Trecho:
	var trecho: Trecho = Trecho.new()
	trecho.comprimento_m = comprimento
	trecho.inclinacao_pct = inclinacao
	trecho.curva_graus = curva
	trecho.largura_m = largura
	return trecho


## Ângulo da descida, em radianos, só para a conta.
func inclinacao_rad() -> float:
	return atan(inclinacao_pct / 100.0)


## Curvatura em 1/m. Positiva vira para a direita.
func curvatura() -> float:
	if comprimento_m <= 0.0:
		return 0.0
	return deg_to_rad(curva_graus) / comprimento_m
