extends Node3D
## Protótipo cinza (US-05): uma ladeira abre direto, sem menu, e desce da largada à
## chegada sem internet. Nada de net/ é carregado aqui.
## Linha de comando, depois de `--`: `--ladeira=olinda`, `--dificuldade=facil`, `--piloto`,
## `--captura=arquivo.png` e `--captura-apos=segundos` (salva a tela e fecha).
## Com amigos, sem tela de sala ainda (issue rede-local): `--host --jogadores=2`, ou
## `--entrar=127.0.0.1`; `--porta=N`, `--junto` (todos no mesmo carrinho),
## `--ruido=N` (o piloto freia em pulsos), `--colado` (os pilotos se batem),
## `--registro=arquivo.csv` e `--sair-ao-chegar`.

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
const NOMES_FUNCOES: Dictionary[int, String] = {
	Funcoes.Funcao.VIRAR: "virar (A e D)",
	Funcoes.Funcao.PESO: "jogar o peso (A e D)",
	Funcoes.Funcao.FREAR: "frear (S)",
	Funcoes.Funcao.PEGAR: "segurar e pegar (Espaço)",
}

## O computador pilota: para teste e demonstração.
@export var piloto: bool = false
@export var ladeira_nome: String = LADEIRA_PADRAO
@export var dificuldade_nome: String = DIFICULDADE_PADRAO

var descida: Descida
var pista: Pista
var session: Session
var partida: Partida
## Com amigos, sem menu: o host espera esta quantidade de gente e começa.
var jogadores_esperados: int = 2
var junto: bool = false
var sair_ao_chegar: bool = false
## Os pilotos andam no meio da rua, para os carrinhos se baterem (teste de rede).
var colado: bool = false
var ruido: int = 0
var registro: String = ""
var _rede: String = ""
var _endereco: String = "127.0.0.1"
var _porta: int = Session.PORT
var _outros: Array[Node3D] = []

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
	if _rede != "":
		_abrir_sala()
	else:
		comecar(ladeira_nome, dificuldade_nome)
	if _captura != "":
		_capturar.call_deferred()


func comecar(nome_ladeira: String, nome_dificuldade: String) -> void:
	var balanco: Balanco = load(BALANCO) as Balanco
	var ladeira: Ladeira = carregar_ladeira(nome_ladeira)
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
	if _rede != "" or descida == null or descida.chegou or get_tree().paused:
		return
	if piloto:
		avancar(Piloto.virar(descida.carrinho), false)
	else:
		avancar(Controls.virar(), Controls.frear())


func _process(_delta: float) -> void:
	if descida != null:
		_desenhar()


func _unhandled_input(event: InputEvent) -> void:
	# Online, a pausa não para a descida dos outros (GDD, casos de borda).
	if _rede == "" and event.is_action_pressed(&"pausar"):
		get_tree().paused = not get_tree().paused


## Nome de uma ladeira de data/ladeiras, ou um caminho res:// (os testes usam um curto).
static func carregar_ladeira(nome: String) -> Ladeira:
	if nome.begins_with("res://"):
		return load(nome) as Ladeira
	return load("res://data/ladeiras/%s.tres" % nome) as Ladeira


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
		elif arg == "--host":
			_rede = "host"
		elif arg.begins_with("--entrar="):
			_rede = "entrar"
			_endereco = arg.trim_prefix("--entrar=")
		elif arg.begins_with("--porta="):
			_porta = arg.trim_prefix("--porta=").to_int()
		elif arg.begins_with("--jogadores="):
			jogadores_esperados = clampi(arg.trim_prefix("--jogadores=").to_int(), 2, 4)
		elif arg == "--junto":
			junto = true
		elif arg.begins_with("--ruido="):
			ruido = arg.trim_prefix("--ruido=").to_int()
		elif arg.begins_with("--registro="):
			registro = arg.trim_prefix("--registro=")
		elif arg == "--sair-ao-chegar":
			sair_ao_chegar = true
		elif arg == "--colado":
			colado = true


func _capturar() -> void:
	await get_tree().create_timer(_captura_apos_s).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(_captura)
	get_tree().quit()


func _abrir_sala() -> void:
	session = Session.new()
	add_child(session)
	session.ended.connect(_on_sala_fechou)
	session.peer_left.connect(_on_alguem_saiu)
	var erro: Error
	if _rede == "host":
		session.capacity = jogadores_esperados
		erro = session.host(_porta)
		NetworkTime.after_client_sync.connect(_on_convidado_pronto)
	else:
		erro = session.join(_endereco, _porta)
	print("SALA %s %s porta %d" % [_rede, error_string(erro), _porta])
	if erro != OK:
		get_tree().quit(1)


## Só no host: com todos dentro e de relógio acertado, a descida começa.
func _on_convidado_pronto(_id: int) -> void:
	if partida != null:
		return
	var prontos: Array[int] = [1]
	for id: int in multiplayer.get_peers():
		if NetworkTime.is_client_synced(id):
			prontos.append(id)
	if prontos.size() < jogadores_esperados:
		return
	session.locked = true
	prontos.sort()
	# Dois segundos de folga para o aviso chegar antes da largada.
	var largada: int = NetworkTime.tick + 2 * NetworkTime.tickrate
	_montar.rpc(prontos, junto, ladeira_nome, dificuldade_nome, largada)


@rpc("authority", "call_local", "reliable")
func _montar(
	lista: Array, p_junto: bool, nome: String, nome_dificuldade: String, largada: int
) -> void:
	var ids: Array[int] = []
	for id: Variant in lista:
		ids.append(int(id))
	var balanco: Balanco = load(BALANCO) as Balanco
	var ladeira: Ladeira = carregar_ladeira(nome)
	var dificuldade: Dificuldade = load("res://data/dificuldades/%s.tres" % nome_dificuldade)
	partida = Partida.new(balanco, ladeira, dificuldade, ids, p_junto, largada)
	add_child(partida)
	var eu: int = multiplayer.get_unique_id()
	var meu: Comando = partida.comandos[eu]
	meu.piloto = piloto
	meu.semente = ruido * eu
	if colado:
		meu.faixa = 0.0
	descida = partida.descidas[partida.descida_de(eu)]
	pista = Pista.new(ladeira)
	_rua.mesh = pista.malha()
	_montar_rua()
	for i: int in partida.descidas.size():
		if partida.descidas[i] != descida:
			var outro: Node3D = _carrinho.duplicate()
			add_child(outro)
			_outros.append(outro)
	partida.registrar = registro != ""
	partida.todos_chegaram.connect(_on_todos_chegaram)
	print("LARGADA tick %d jogadores %s %s" % [largada, ids, "junto" if p_junto else "cada um"])


## Uma linha por passo e carrinho: a previsão e o resultado final.
func _gravar_registro() -> void:
	var arquivo: FileAccess = FileAccess.open(registro, FileAccess.WRITE)
	if arquivo == null:
		return
	arquivo.store_line(
		(
			"tick,carrinho,previsto_distancia,previsto_desvio,final_distancia,final_desvio,"
			+ "estado,tombos,batidas"
		)
	)
	var ticks: Array = partida.ultimo.keys()
	ticks.sort()
	for tick: int in ticks:
		var final: Array = partida.ultimo[tick]
		var previsto: Array = partida.primeiro.get(tick, final)
		for i: int in final.size():
			(
				arquivo
				. store_line(
					(
						"%d,%d,%.4f,%.4f,%.4f,%.4f,%d,%d,%d"
						% [
							tick,
							i,
							previsto[i][0],
							previsto[i][1],
							final[i][0],
							final[i][1],
							final[i][2],
							final[i][3],
							final[i][4],
						]
					)
				)
			)
	arquivo.close()


func _on_todos_chegaram(_ordem: Array[Array]) -> void:
	# Espera a última correção de quem hospeda antes de dar a ordem final.
	await get_tree().create_timer(1.5).timeout
	var ordem: Array[Array] = partida.ordem()
	var nomes: Array = []
	for lugar: Array in ordem:
		var ids: Array = []
		for i: int in lugar:
			ids.append(partida.jogadores[i] if not partida.dividido else "junto")
		nomes.append(ids)
	print("CHEGADA ordem %s tempos %s batidas %d" % [nomes, _tempos(), partida.total_de_batidas()])
	if registro != "":
		_gravar_registro()
	if sair_ao_chegar:
		await get_tree().create_timer(1.0).timeout
		get_tree().quit()


func _tempos() -> Array:
	var tempos: Array = []
	for d: Descida in partida.descidas:
		tempos.append(snappedf(d.tempo_s(), 0.01))
	return tempos


func _on_alguem_saiu(id: int) -> void:
	print("SAIU %d" % id)
	if partida != null:
		partida.saiu(id)


func _on_sala_fechou(motivo: Session.Reason) -> void:
	print("SALA FECHOU %s" % Session.Reason.find_key(motivo))
	if sair_ao_chegar or partida == null:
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
	if partida != null:
		var k: int = 0
		for outra: Descida in partida.descidas:
			if outra != descida:
				_outros[k].transform = pista.transformar(
					outra.carrinho.distancia, outra.carrinho.desvio
				)
				k += 1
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
	if partida != null and partida.equipe != null:
		linhas.append_array(_linhas_da_equipe())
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


## No protótipo, a função de cada um aparece em texto simples (US-06).
func _linhas_da_equipe() -> PackedStringArray:
	var equipe: Equipe = partida.equipe
	var minhas: PackedStringArray = []
	for funcao: int in equipe.funcoes_de(multiplayer.get_unique_id()):
		minhas.append(NOMES_FUNCOES[funcao])
	var linhas: PackedStringArray = [
		"sua função: %s" % (" e ".join(minhas) if minhas else "assistir")
	]
	if equipe.avisando(descida):
		linhas.append("Troca de função no risco de giz!")
	if descida.estado == Descida.Estado.LEVANTANDO:
		linhas.append("Funções trocadas no tombo.")
	return linhas


func _tempo(segundos: float) -> String:
	return "%d:%04.1f" % [int(segundos) / 60, fmod(segundos, 60.0)]
