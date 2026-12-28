class_name Pista
extends RefCounted
## Desenho da ladeira: transforma distância e desvio da conta em lugar no mundo.
## Só imagem; a regra continua em core/ (ADR 0002).

## A cada quantos metros a linha central é amostrada.
const PASSO_M: float = 2.0

var ladeira: Ladeira
var _pontos: PackedVector3Array = PackedVector3Array()
var _direcoes: PackedVector3Array = PackedVector3Array()


func _init(p_ladeira: Ladeira) -> void:
	ladeira = p_ladeira
	var posicao: Vector3 = Vector3.ZERO
	var rumo: float = 0.0
	var distancia: float = 0.0
	var total: float = ladeira.comprimento()
	while distancia <= total + PASSO_M:
		var trecho: Trecho = ladeira.trecho_em(distancia)
		var queda: float = trecho.inclinacao_rad()
		var direcao: Vector3 = Vector3(sin(rumo), 0.0, -cos(rumo)) * cos(queda)
		direcao.y = -sin(queda)
		_pontos.append(posicao)
		_direcoes.append(direcao)
		posicao += direcao * PASSO_M
		rumo += trecho.curvatura() * PASSO_M
		distancia += PASSO_M


## Lugar e rumo no mundo para a distância e o desvio dados.
func transformar(distancia: float, desvio: float) -> Transform3D:
	var t: float = clampf(distancia / PASSO_M, 0.0, _pontos.size() - 1.001)
	var i: int = int(t)
	var origem: Vector3 = _pontos[i].lerp(_pontos[i + 1], t - i)
	var frente: Vector3 = _direcoes[i].lerp(_direcoes[i + 1], t - i).normalized()
	var lado: Vector3 = frente.cross(Vector3.UP).normalized()
	var cima: Vector3 = lado.cross(frente).normalized()
	return Transform3D(Basis(lado, cima, -frente), origem + lado * desvio)


## Malha cinza da rua, com a largura de cada trecho.
func malha() -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i: int in _pontos.size() - 1:
		var d0: float = i * PASSO_M
		var d1: float = d0 + PASSO_M
		var m0: float = ladeira.trecho_em(d0).largura_m / 2.0
		var m1: float = ladeira.trecho_em(d1).largura_m / 2.0
		var a: Vector3 = transformar(d0, -m0).origin
		var b: Vector3 = transformar(d0, m0).origin
		var c: Vector3 = transformar(d1, -m1).origin
		var d: Vector3 = transformar(d1, m1).origin
		for v: Vector3 in [a, c, b, b, c, d]:
			st.set_normal(Vector3.UP)
			st.add_vertex(v)
	st.generate_normals()
	return st.commit()
