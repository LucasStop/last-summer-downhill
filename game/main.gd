extends Node3D
## Protótipo cinza (US-05): uma ladeira abre direto, sem menu, e desce da largada à
## chegada sem internet. Nada de net/ é carregado aqui.
## Linha de comando, depois de `--`: `--ladeira=olinda`, `--dificuldade=facil`, `--piloto`,
## `--captura=arquivo.png` e `--captura-apos=segundos` (salva a tela e fecha).

const TITULO: String = "Últimas Férias"
const BALANCO: String = "res://data/balanco.tres"
const LADEIRA_PADRAO: String = "rua_de_casa"
const DIFICULDADE_PADRAO: String = "medio"
const CAMERA_ATRAS_M: float = 6.0
const CAMERA_ALTURA_M: float = 2.5
const NOMES_PECAS: Dictionary[int, String] = {
	Pecas.Peca.ENFEITE: "enfeite",
	Pecas.Peca.ASSENTO: "assento",
	Pecas.Peca.FREIO: "freio",
	Pecas.Peca.RODA_1: "roda",
	Pecas.Peca.RODA_2: "roda",
	Pecas.Peca.RODA_3: "roda",
	Pecas.Peca.RODA_4: "roda",
}

## O computador pilota: para teste e demonstração.
@export var piloto: bool = false
@export var ladeira_nome: String = LADEIRA_PADRAO
@export var dificuldade_nome: String = DIFICULDADE_PADRAO

var descida: Descida
var pista: Pista

var _pecas_rua: Dictionary[float, Node3D] = {}
var _captura: String = ""
var _captura_apos_s: float = 3.0

@onready var _carrinho: Node3D = $Carrinho
@onready var _camera: Camera3D = $Camera3D
@onready var _texto: Label = $Texto/Painel
@onready var _rua: MeshInstance3D = $Rua
@onready var _giz: MeshInstance3D = $Marcas/Giz
@onready var _peca: MeshInstance3D = $Marcas/Peca


func _ready() -> void:
	# Continua recebendo Esc durante a pausa, para sair dela.
	process_mode = Node.PROCESS_MODE_ALWAYS
	Controls.register()
	_ler_argumentos(OS.get_cmdline_user_args())
	print("%s %s" % [TITULO, ProjectSettings.get_setting("application/config/version")])
	comecar(ladeira_nome, dificuldade_nome)
	if _captura != "":
		_capturar.call_deferred()


func comecar(nome_ladeira: String, nome_dificuldade: String) -> void:
	var balanco: Balanco = load(BALANCO) as Balanco
	var ladeira: Ladeira = load("res://data/ladeiras/%s.tres" % nome_ladeira) as Ladeira
	var dificuldade: Dificuldade = load("res://data/dificuldades/%s.tres" % nome_dificuldade)
	descida = Descida.new(balanco, ladeira, dificuldade)
	pista = Pista.new(ladeira)
	_rua.mesh = pista.malha()
	_montar_rua()
	_desenhar()


## Um passo fixo da descida. Chamado pela física, e direto pelos testes.
func avancar(virar: float, frear: bool) -> void:
	descida.passo(virar, frear)


func _physics_process(_delta: float) -> void:
	if descida.chegou or get_tree().paused:
		return
	if piloto:
		avancar(Piloto.virar(descida.carrinho), false)
	else:
		avancar(Controls.virar(), Controls.frear())


func _process(_delta: float) -> void:
	_desenhar()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pausar"):
		get_tree().paused = not get_tree().paused


func _ler_argumentos(args: PackedStringArray) -> void:
	for arg: String in args:
		if arg == "--piloto":
			piloto = true
		elif arg.begins_with("--ladeira="):
			ladeira_nome = arg.trim_prefix("--ladeira=")
		elif arg.begins_with("--dificuldade="):
			dificuldade_nome = arg.trim_prefix("--dificuldade=")
		elif arg.begins_with("--captura="):
			_captura = arg.trim_prefix("--captura=")
		elif arg.begins_with("--captura-apos="):
			_captura_apos_s = arg.trim_prefix("--captura-apos=").to_float()


func _capturar() -> void:
	await get_tree().create_timer(_captura_apos_s).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(_captura)
	get_tree().quit()


func _montar_rua() -> void:
	for filho: Node in $Marcas.get_children():
		if filho != _giz and filho != _peca:
			filho.queue_free()
	_pecas_rua.clear()
	for risco: float in descida.ladeira.riscos_giz:
		var giz: MeshInstance3D = _giz.duplicate()
		giz.visible = true
		var faixa: BoxMesh = BoxMesh.new()
		faixa.size = Vector3(descida.ladeira.trecho_em(risco).largura_m, 0.05, 0.4)
		giz.mesh = faixa
		giz.transform = pista.transformar(risco, 0.0)
		$Marcas.add_child(giz)
	for peca: Vector2 in descida.pecas_rua:
		var caixa: MeshInstance3D = _peca.duplicate()
		caixa.visible = true
		var cubo: BoxMesh = BoxMesh.new()
		cubo.size = Vector3(0.5, 0.5, 0.5)
		caixa.mesh = cubo
		caixa.transform = pista.transformar(peca.x, peca.y).translated_local(Vector3.UP * 0.3)
		$Marcas.add_child(caixa)
		_pecas_rua[peca.x] = caixa


func _desenhar() -> void:
	var carrinho: Carrinho = descida.carrinho
	_carrinho.transform = pista.transformar(carrinho.distancia, carrinho.desvio)
	var atras: Transform3D = pista.transformar(carrinho.distancia, 0.0)
	var recuo: Vector3 = atras.basis.z * CAMERA_ATRAS_M + Vector3.UP * CAMERA_ALTURA_M
	_camera.global_position = atras.origin + recuo
	_camera.look_at(_carrinho.global_position + Vector3.UP * 0.5)
	for x: float in _pecas_rua:
		_pecas_rua[x].visible = _peca_na_rua(x)
	_texto.text = texto_painel()


func _peca_na_rua(x: float) -> bool:
	for peca: Vector2 in descida.pecas_rua:
		if is_equal_approx(peca.x, x):
			return true
	return false


## Texto simples do protótipo: o HUD de verdade vem na issue de interface.
func texto_painel() -> String:
	var carrinho: Carrinho = descida.carrinho
	var linhas: PackedStringArray = [
		"%s · %s" % [descida.ladeira.nome, descida.dificuldade.nome],
		(
			"%.0f km/h · %.0f / %.0f m"
			% [carrinho.velocidade * 3.6, carrinho.distancia, descida.ladeira.comprimento()]
		),
		"tempo %s" % _tempo(descida.tempo_s()),
	]
	var faltando: PackedStringArray = []
	for peca: Pecas.Peca in carrinho.pecas.faltando:
		faltando.append(NOMES_PECAS[peca])
	linhas.append("falta: %s" % (", ".join(faltando) if faltando else "nada"))
	linhas.append("peças achadas: %d" % descida.achadas)
	if carrinho.avisando:
		linhas.append("CUIDADO: vai tombar!")
	match descida.estado:
		Descida.Estado.LEVANTANDO:
			linhas.append("Tombou! Levantando...")
		Descida.Estado.VOLTANDO:
			linhas.append("Voltando ao risco de giz...")
	if descida.chegou:
		linhas.append(
			(
				"CHEGOU em %s! %d peças para a garagem."
				% [_tempo(descida.tempo_s()), descida.guardadas]
			)
		)
	return "\n".join(linhas)


func _tempo(segundos: float) -> String:
	return "%d:%04.1f" % [int(segundos) / 60, fmod(segundos, 60.0)]
