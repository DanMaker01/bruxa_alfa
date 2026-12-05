# cena_livro.gd
# Cena do livro de receitas: livro aberto, duas páginas (uma receita por página),
# na parte de cima da tela (640x640; embaixo fica o HUD).
#   passar página: setas ‹ › ou arrastar o dedo para o lado
#   página efetiva: Editar, Memorizar, Apagar
#   página de NPC:  Memorizar (não edita)
#   rascunho:       Passar a limpo, Apagar (todo preparo cria um; ficam no fim do
#                   livro, do mais antigo ao mais novo)
#   poção sem nome (feita no preparo): ganha nome ao passar a limpo e editar (o nome da
#                   receita vale para a poção: item no inventário e próximas iguais).
#                   Na página só aparece "poção sem nome". Poção com nome não muda.
#   + Nova receita: só as receitas existentes aparecem; na última folha, a página transparente
#     (nº ímpar) ou o botão "+ Nova" no rodapé da direita (nº par) abrem o editor; confirmou,
#     a página é criada (animação) e a receita é transcrita
# Editar: a própria página vira editável e a página ao lado vira a paleta (EditorReceita,
# arrastar e soltar); Pronto / Cancelar voltam ao normal. Tocar numa página já feita
# abre o DetalheReceita (gráfico do melhor preparo).
# Tipos marcados no papel: ensinada = fitinha dourada; rascunho = papel cinza e carimbo.
# Animações: abrir/fechar o livro, virar folha, ir até uma página (várias folhas),
# página nova aparecendo, página apagada sumindo.
# Livro fechado: arrastar para passar da última folha (ou para voltar antes da primeira)
# fecha o livro, que fica na tela só com a capa. Tocar na capa abre de novo; tocar fora
# do livro ou no ✕ fecha a cena.
# Os dados ficam em GameTemp.livro (LivroReceitas). Aberta sozinha (F6), usa um livro de teste.
class_name CenaLivro
extends Control

signal fechou

const AREA := Vector2(640, 640)
const RECT_LIVRO := Rect2(6, 10, 628, 620)
const RECT_PAG := [Rect2(18, 22, 298, 596), Rect2(324, 22, 298, 596)]
const MARGEM: float = 14.0
const ALT_RODAPE: float = 48.0      # setas e número das páginas
const ALFA_FANTASMA: float = 0.3   # página transparente (criar receita)
const T_CRIAR_PAGINA: float = 0.5
const SWIPE_MIN: float = 70.0

const COR_FUNDO := Color(0, 0, 0, 0.55)
const COR_CAPA := Color(0.3, 0.17, 0.1)
const COR_PAPEL := Color(0.96, 0.91, 0.8)
const COR_PAPEL_RASCUNHO := Color(0.9, 0.89, 0.85)
const COR_TINTA := Color(0.2, 0.14, 0.1)
const COR_SUAVE := Color(0.47, 0.4, 0.32)
const COR_DESTAQUE := Color(0.5, 0.18, 0.45)
const COR_NPC := Color(0.15, 0.3, 0.45)

var livro: Dictionary = {}
var database = null
var _gt = null                      # GameTemp (null com a cena aberta sozinha)
var _nomear: PanelContainer
var _nomear_campo: LineEdit
var _nomeando: Dictionary = {}
var _vistos: Array = []             # ingredientes que dá para escolher no editor

var _folhas: Array = []             # páginas na ordem do livro: rascunhos (mais novo primeiro) e depois as efetivas
var _spread: int = 0                # índice da folha da esquerda (par)
var _caixas: Array = []             # [VBox esquerda, VBox direita]
var _escrita: Array = [[], []]      # por lado: nós que a animação de escrever revela, em ordem
const T_ESCREVER_LINHA: float = 0.35
const T_ABRIR: float = 0.6           # abrir/fechar o livro (s)
const T_FECHAR: float = 0.45
## Sons (audio/se/): abrir e fechar o livro, virar página.
const SOM_ABRIR := "book1"
const SOM_VIRAR := "book2"
var _ultimo_som_virar: int = -1000

func _som(nome: String) -> void:
	var audio = get_node_or_null("/root/Main/GameManager/AudioManager")
	if audio and audio.has_method("play_se"):
		audio.play_se(nome)
var _papeis: Array = []             # [Panel esquerda, Panel direita]
var _seta_esq: Button
var _seta_dir: Button
var _indicador: Label
var _b_nova: Button
var _confirmar_apagar: int = -1     # id que pediu "Apagar" uma vez

var _editor: EditorReceita
var _editando_lado: int = -1        # lado da receita em edição (o outro vira paleta)
var _detalhe: DetalheReceita
var _corpo: Control                 # o livro todo (para abrir/fechar)
var _folhas_no: Array = []          # [Control esquerda, Control direita] (viram)
var _fitas: Array = []              # fitinha das ensinadas, por lado
var _carimbos: Array = []           # carimbo "rascunho", por lado
var _animando: bool = false
const T_FOLHA: float = 0.2          # meia virada (s)
const T_FOLHA_RAPIDA: float = 0.1
const COR_FITA := Color(0.85, 0.65, 0.15)

var _toque_ini := Vector2(-1, -1)
var _fechado: bool = false          # livro fechado na tela (só a capa)
var _capa_fechada: Control         # a capa que está na tela com o livro fechado
var _capa_frente: Control           # frente (título): fechou antes da 1ª folha ou abriu fechado
var _capa_verso: Control            # verso (liso): fechou depois da última folha
## true: a cena abre com o livro fechado (frente); tocar na capa abre. Definir antes de entrar na árvore.
var comecar_fechado: bool = false
var _ja_abriu: bool = false
var _x_aberto: Button
## Tutorial do livro (CmdTutorialLivro) enquanto ele roda: diz o que pode (virar, sair) e é
## avisado ao passar a limpo. null = livro normal.
var tutorial = null         # a 1ª abertura vai até a página nova (escreve as novas)
const RECT_CAPA := Rect2(170, 30, 300, 580)
const COR_OURO := Color(0.85, 0.65, 0.25)
## Imagens do livro (assets/ui/livro/livro_*.png, em 2x). Sem a imagem, desenha como antes.
const DIR_TEX := "res://assets/ui/livro/"

static func _tex(nome: String) -> Texture2D:
	var p := DIR_TEX + nome + ".png"
	return load(p) if ResourceLoader.exists(p) else null

## StyleBox com a imagem `nome` esticada no painel; sem a imagem, usa `reserva`.
static func _estilo_tex(nome: String, reserva: StyleBox) -> StyleBox:
	var t := _tex(nome)
	if t == null:
		return reserva
	var st := StyleBoxTexture.new()
	st.texture = t
	st.set_content_margin_all(6)
	return st

func _estilo_papel(lado: int, rascunho: bool) -> StyleBox:
	var nome := "livro_pagina_rascunho" if rascunho else "livro_pagina"   # a mesma imagem nos dois lados
	return _estilo_tex(nome, _caixa(COR_PAPEL_RASCUNHO if rascunho else COR_PAPEL, 4, Color(0, 0, 0, 0.15), 1))


func _ready() -> void:
	add_to_group("cena_livro")   # o botão ☰ da pausa some com o livro aberto (cobria o fechar)
	theme = _tema()
	size = AREA
	mouse_filter = Control.MOUSE_FILTER_STOP
	_carregar_dados()
	_montar()
	_atualizar()
	if comecar_fechado:
		_mostrar_fechado(true)
	else:
		_ja_abriu = true
		_animar_abrir()
		_escrever_novas()


## GameTemp do jogo, ou um livro de teste quando a cena roda sozinha.
func _carregar_dados() -> void:
	var gt = get_node_or_null("/root/Main/GameManager/GameTemp")
	if gt and "livro" in gt:
		_gt = gt
		database = gt.database
		if gt.livro.is_empty():
			gt.livro = LivroReceitas.novo(LivroReceitas.receitas_conhecidas())
		livro = gt.livro
		for id in gt.itens_vistos:
			if LivroReceitas.eh_ingrediente(LivroReceitas.item(id, database)):
				_vistos.append(id)
		_vistos.sort()
	else:
		livro = LivroReceitas.novo(LivroReceitas.receitas_conhecidas())
		_vistos = LivroReceitas.todos_ingredientes()
		var r := LivroReceitas.adicionar_rascunho(livro, [
			{"tipo": "chama", "estado": "laranja"},
			{"tipo": "ingrediente", "item": "erva", "qtd": 3, "seg": 25.0}], {"pocao": "Poção de Erva Fraca", "a": 0.62, "vezes": 1})
		r["quando"] = "teste"
	# receita nova que ficou pela metade (livro fechado no editor): não existe
	for pg in livro["paginas"].duplicate():
		if pg.get("pendente", false):
			LivroReceitas.apagar(livro, pg)


# =============================================================================
# MONTAGEM
# =============================================================================
func _montar() -> void:
	var fundo := ColorRect.new()
	fundo.color = COR_FUNDO
	fundo.size = AREA
	fundo.mouse_filter = Control.MOUSE_FILTER_STOP
	fundo.gui_input.connect(_fundo_input)
	add_child(fundo)

	_corpo = Control.new()
	_corpo.size = AREA
	_corpo.pivot_offset = AREA * 0.5
	_corpo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_corpo)
	var capa := Panel.new()
	capa.position = RECT_LIVRO.position
	capa.size = RECT_LIVRO.size
	capa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	capa.add_theme_stylebox_override("panel", _estilo_tex("livro_capa_aberta", _caixa(COR_CAPA, 10, Color(0, 0, 0, 0.4), 2)))
	_corpo.add_child(capa)

	for i in 2:
		var r: Rect2 = RECT_PAG[i]
		var folha := Control.new()
		folha.position = r.position
		folha.size = r.size
		folha.pivot_offset = Vector2(r.size.x if i == 0 else 0.0, r.size.y * 0.5)   # gira na lombada
		folha.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_corpo.add_child(folha)
		_folhas_no.append(folha)
		var papel := Panel.new()
		papel.size = r.size
		papel.mouse_filter = Control.MOUSE_FILTER_STOP
		papel.gui_input.connect(_papel_input.bind(i))
		folha.add_child(papel)
		_papeis.append(papel)
		var carimbo := _rotulo("RASCUNHO", 30, Color(0.65, 0.12, 0.1, 0.22), false)
		carimbo.position = Vector2(40, r.size.y * 0.42)
		carimbo.rotation = deg_to_rad(-14)
		folha.add_child(carimbo)
		_carimbos.append(carimbo)
		var caixa := VBoxContainer.new()
		caixa.position = Vector2(MARGEM, MARGEM)
		caixa.size = Vector2(r.size.x - 2 * MARGEM, r.size.y - 2 * MARGEM - ALT_RODAPE)
		caixa.add_theme_constant_override("separation", 6)
		caixa.mouse_filter = Control.MOUSE_FILTER_IGNORE
		folha.add_child(caixa)
		_caixas.append(caixa)
		# fitinha das ensinadas: pendurada no alto da página
		var fita := Control.new()
		fita.position = Vector2(r.size.x - 42, -8)
		fita.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var tex_fita := _tex("livro_fita")
		if tex_fita:
			var img := TextureRect.new()
			img.texture = tex_fita
			img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			img.stretch_mode = TextureRect.STRETCH_SCALE
			img.size = Vector2(18, 82)
			img.mouse_filter = Control.MOUSE_FILTER_IGNORE
			fita.add_child(img)
		else:
			var faixa := ColorRect.new()
			faixa.color = COR_FITA
			faixa.size = Vector2(18, 70)
			faixa.mouse_filter = Control.MOUSE_FILTER_IGNORE
			fita.add_child(faixa)
			var ponta := Polygon2D.new()
			ponta.polygon = PackedVector2Array([Vector2(0, 70), Vector2(18, 70), Vector2(18, 82), Vector2(9, 74), Vector2(0, 82)])
			ponta.color = COR_FITA
			fita.add_child(ponta)
		var estrela := _rotulo("★", 13, Color(0.45, 0.25, 0.05), false)
		estrela.position = Vector2(2, 44)
		fita.add_child(estrela)
		folha.add_child(fita)
		_fitas.append(fita)

	# lombada
	var lombada := ColorRect.new()
	lombada.color = Color(0, 0, 0, 0.25)
	lombada.position = Vector2(316, 22)
	lombada.size = Vector2(8, 596)
	lombada.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lombada.visible = _tex("livro_capa_aberta") == null   # a imagem da capa já tem a lombada
	_corpo.add_child(lombada)

	# rodapé: setas e número
	var y_rod: float = RECT_PAG[0].end.y - ALT_RODAPE + 4
	_seta_esq = _botao("‹", _passar.bind(-1))
	_seta_esq.position = Vector2(RECT_PAG[0].position.x + 8, y_rod)
	_seta_esq.size = Vector2(56, 40)
	_seta_esq.add_theme_font_size_override("font_size", 24)
	_corpo.add_child(_seta_esq)
	_seta_dir = _botao("›", _seta_direita)
	_seta_dir.position = Vector2(RECT_PAG[1].end.x - 64, y_rod)
	_seta_dir.size = Vector2(56, 40)
	_seta_dir.add_theme_font_size_override("font_size", 24)
	_corpo.add_child(_seta_dir)
	_b_nova = _botao("+ Nova", _nova)   # rodapé da direita, só na última folha com nº par de receitas
	_b_nova.position = Vector2(RECT_PAG[1].end.x - 64 - 8 - 120, y_rod)
	_b_nova.size = Vector2(120, 40)
	_corpo.add_child(_b_nova)
	_indicador = _rotulo("", 12, COR_SUAVE, false)
	_indicador.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_indicador.position = Vector2(RECT_PAG[1].position.x + 10, y_rod + 10)
	_indicador.size = Vector2(200, 24)
	_indicador.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_corpo.add_child(_indicador)

	# ✕ do livro aberto: fecha o livro (fica a capa); o ✕ da capa sai da cena
	var x := _botao("✕", func(): fechar_livro(true))
	_x_aberto = x
	x.position = Vector2(RECT_LIVRO.end.x - 44, RECT_LIVRO.position.y - 6)
	x.size = Vector2(44, 40)
	x.add_theme_stylebox_override("normal", _caixa(COR_CAPA, 8, Color(1, 1, 1, 0.3), 1))
	x.add_theme_color_override("font_color", Color(1, 0.95, 0.85))
	_corpo.add_child(x)

	_montar_capa_fechada()

	_editor = EditorReceita.new()
	add_child(_editor)
	_editor.montar(livro, database, _vistos)
	_editor.game_temp = _gt
	_editor.terminou.connect(_editor_terminou)
	_detalhe = DetalheReceita.new()
	_detalhe.position = RECT_LIVRO.position + Vector2(6, 6)
	_detalhe.size = RECT_LIVRO.size - Vector2(12, 12)
	add_child(_detalhe)
	_detalhe.montar(database)
	_montar_nomear()


# =============================================================================
# PÁGINAS
# =============================================================================
func _atualizar() -> void:
	_montar_lista()
	_spread = clampi(_spread, 0, maxi(0, ((_folhas.size() - 1) / 2) * 2))
	if _editando_lado >= 0:
		_montar_edicao()
		return
	for lado in 2:
		var k := _spread + lado
		var folha = _folhas[k] if k < _folhas.size() else null
		_montar_pagina(lado, folha, k + 1)
	_seta_esq.disabled = _spread <= 0
	# na última folha o "›" vira "+ Nova" (cria receita)
	var ultima: bool = _spread >= _ultimo_spread()
	_seta_dir.disabled = false
	_seta_dir.text = "+ Nova" if ultima else "›"
	_seta_dir.add_theme_font_size_override("font_size", 18 if ultima else 24)
	var larg: float = 104.0 if ultima else 56.0
	_seta_dir.size = Vector2(larg, 40)
	_seta_dir.position.x = RECT_PAG[1].end.x - 8 - larg
	_b_nova.visible = false
	var n_real: int = livro["paginas"].size() + livro["rascunhos"].size()
	_indicador.text = "%d-%d de %d" % [mini(_spread + 1, n_real), mini(_spread + 2, n_real), n_real]

## Só as receitas existentes (sem páginas vazias). Com nº ímpar, a última folha mostra à
## direita uma página transparente: tocar nela cria uma receita nova. Com nº par, o
## botão "+ Nova" fica no rodapé da direita.
func _montar_lista() -> void:
	_folhas = livro["paginas"].duplicate()
	_folhas.append_array(livro["rascunhos"])   # rascunhos no fim do livro
	if _folhas.size() % 2 == 1:
		_folhas.append({"slot": "fantasma"})

func _ultimo_spread() -> int:
	return maxi(0, ((_folhas.size() - 1) / 2) * 2)

func _seta_direita() -> void:
	if _spread >= _ultimo_spread():
		_nova()
	else:
		_passar(1)

func _passar(d: int) -> void:
	if _animando:
		return
	_confirmar_apagar = -1
	var alvo := clampi(_spread + 2 * d, 0, _ultimo_spread())
	if alvo == _spread:
		return
	_animando = true
	await _virar(d, T_FOLHA)
	_animando = false

## Vira uma folha: a página do lado que vira fecha na lombada, troca, a outra abre.
func _virar(d: int, t: float) -> void:
	if Time.get_ticks_msec() - _ultimo_som_virar > 90:   # folhas rápidas: não empilha o som
		_ultimo_som_virar = Time.get_ticks_msec()
		_som(SOM_VIRAR)
		Vibrar.leve()
	var sai: Control = _folhas_no[1] if d > 0 else _folhas_no[0]
	var entra: Control = _folhas_no[0] if d > 0 else _folhas_no[1]
	var tw := create_tween()
	tw.tween_property(sai, "scale:x", 0.0, t).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	await tw.finished
	sai.scale.x = 1.0
	_spread = clampi(_spread + 2 * d, 0, _ultimo_spread())
	_atualizar()
	entra.scale.x = 0.0
	tw = create_tween()
	tw.tween_property(entra, "scale:x", 1.0, t).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await tw.finished

## Vai até a página de uma receita (por id), virando as folhas no caminho.
func ir_para(id: int) -> void:
	_montar_lista()
	var alvo := -1
	for k in _folhas.size():
		if int(_folhas[k].get("id", -1)) == id:
			alvo = (k / 2) * 2
	if alvo < 0:
		_atualizar()
		return
	_animando = true
	while _spread != alvo:
		await _virar(1 if alvo > _spread else -1, T_FOLHA_RAPIDA)
	_animando = false
	_atualizar()

## Botão de uma página que está aberta agora (pelo texto), ou null. Para o tutorial.
func botao_da_pagina(id: int, texto: String) -> Button:
	var lado := _lado_de(id)
	if lado < 0:
		return null
	return _achar_botao(_caixas[lado], texto)

func _achar_botao(no: Node, texto: String) -> Button:
	for c in no.get_children():
		if c is Button and c.text == texto and c.is_visible_in_tree():
			return c
		var b := _achar_botao(c, texto)
		if b:
			return b
	return null

## Lado (0/1) em que a página está agora, ou -1.
func _lado_de(id: int) -> int:
	for lado in 2:
		var k := _spread + lado
		if k < _folhas.size() and int(_folhas[k].get("id", -1)) == id:
			return lado
	return -1

func _montar_pagina(lado: int, folha, numero: int) -> void:
	var caixa: VBoxContainer = _caixas[lado]
	_escrita[lado] = []
	for c in caixa.get_children():
		caixa.remove_child(c)
		c.queue_free()
	var rascunho: bool = folha is Dictionary and folha.get("tipo") == "rascunho"
	_papeis[lado].add_theme_stylebox_override("panel", _estilo_papel(lado, rascunho))
	_carimbos[lado].visible = rascunho
	_fitas[lado].visible = folha is Dictionary and folha.get("tipo") == "npc"
	# sem página: nada (nem papel); transparente: a página para criar receita (ou a que
	# está sendo criada, enquanto o editor não confirma)
	var fantasma: bool = folha is Dictionary and (folha.get("slot") == "fantasma" or folha.get("pendente", false))
	_papeis[lado].modulate.a = 0.0 if folha == null else (ALFA_FANTASMA if fantasma else 1.0)
	_papeis[lado].mouse_filter = Control.MOUSE_FILTER_IGNORE if folha == null else Control.MOUSE_FILTER_STOP
	if folha == null:
		return
	if fantasma:
		caixa.add_child(_espaco())
		var tv := _rotulo("+ Nova receita", 18, COR_SUAVE)
		tv.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		caixa.add_child(tv)
		caixa.add_child(_espaco())
		return
	if folha.get("slot") == "nova":
		caixa.add_child(_espaco())
		var t := _rotulo("Página em branco", 14, COR_SUAVE)
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		caixa.add_child(t)
		var b := _botao("+ Nova receita", _nova)
		caixa.add_child(b)
		caixa.add_child(_espaco())
		return

	var p: Dictionary = folha
	# cabeçalho: tipo e número
	var topo := HBoxContainer.new()
	var tipo := ""
	match p.get("tipo"):
		"rascunho": tipo = "rascunho · " + str(p.get("quando", ""))
		"npc": tipo = ""   # ensinada: só a fitinha dourada
	var lt := _rotulo(tipo, 11, COR_NPC if p.get("tipo") == "npc" else COR_SUAVE, false)
	lt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lt.clip_text = true
	topo.add_child(lt)
	topo.add_child(_rotulo(str(numero), 11, COR_SUAVE, false))
	caixa.add_child(topo)
	# nome
	var nome := _rotulo(str(p["nome"]), 19, COR_NPC if p.get("tipo") == "npc" else COR_TINTA)
	caixa.add_child(nome)
	_escrita[lado].append(nome)
	if LivroReceitas.esta_memorizada(livro, p):
		caixa.add_child(_rotulo("★ memorizada para o próximo preparo", 11, COR_DESTAQUE))
	# ingredientes
	var ings := LivroReceitas.ingredientes(p)
	var partes: Array = []
	for par in ings:
		partes.append("%d %s" % [par[1], LivroReceitas.nome_item(par[0], database)])
	caixa.add_child(_rotulo("Ingredientes", 11, COR_SUAVE))
	caixa.add_child(_rotulo(", ".join(partes) if not partes.is_empty() else "nenhum ainda", 13, COR_DESTAQUE if not partes.is_empty() else COR_SUAVE))
	caixa.add_child(_linha())
	# passos (rolam se forem muitos)
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var lista := VBoxContainer.new()
	lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lista.add_theme_constant_override("separation", 4)
	sc.add_child(lista)
	caixa.add_child(sc)
	var n := 1
	for s in p["passos"]:
		var lp := _linha_passo(n, s)
		lista.add_child(lp)
		_escrita[lado].append(lp)
		n += 1
	var lf := _linha_passo(n, {"tipo": "finalizar"})
	lista.add_child(lf)
	_escrita[lado].append(lf)
	# resultado
	var res: Dictionary = p.get("resultado", {})
	var txt_res := "Nunca feita"
	if not res.is_empty():
		txt_res = "Feita %dx · %s · %d%%" % [int(res.get("vezes", 1)), str(res.get("pocao", "?")), roundi(float(res.get("a", 0.0)) * 100.0)]
	caixa.add_child(_linha())
	var lres := _rotulo(txt_res, 12, COR_TINTA if not res.is_empty() else COR_SUAVE)
	caixa.add_child(lres)
	_escrita[lado].append(lres)
	if res.get("nomeavel", false):
		if p.get("tipo") == "rascunho":
			caixa.add_child(_rotulo("poção sem nome: passe a limpo para dar nome", 11, COR_DESTAQUE))
	# botões
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 6)
	g.add_theme_constant_override("v_separation", 6)
	match p.get("tipo"):
		"efetiva":
			# página pronta não se edita: para mudar, crie uma receita nova
			g.add_child(_botao("Esquecer" if LivroReceitas.esta_memorizada(livro, p) else "Memorizar", _memorizar.bind(p)))
			g.add_child(_botao_apagar(p))
		"npc":
			g.add_child(_botao("Esquecer" if LivroReceitas.esta_memorizada(livro, p) else "Memorizar", _memorizar.bind(p)))
		"rascunho":
			var pl := _botao("Passar a limpo", _passar_a_limpo.bind(p))
			pl.disabled = LivroReceitas.cheio(livro)
			g.add_child(pl)
			g.add_child(_botao_apagar(p))
	for b in g.get_children():
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	caixa.add_child(g)
	if p.get("escrever", false):
		# rascunho ainda não escrito: a página fica em branco até a bruxa escrever
		for c in caixa.get_children():
			c.modulate.a = 0.0

func _linha_passo(n: int, s: Dictionary) -> Control:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	h.add_child(_rotulo("%d." % n, 13, COR_SUAVE, false))
	if s.get("tipo") == "chama":
		var bola := ColorRect.new()
		bola.color = EstadosChama.cor(s["estado"])
		bola.custom_minimum_size = Vector2(12, 12)
		bola.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(bola)
	var txt := "Finalizar" if s.get("tipo") == "finalizar" else LivroReceitas.texto_passo(s, database)
	var l := _rotulo(txt, 14, COR_TINTA)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(l)
	return h

func _botao_apagar(p: Dictionary) -> Button:
	var confirmar: bool = _confirmar_apagar == int(p["id"])
	var b := _botao("Confirmar?" if confirmar else "Apagar", _apagar.bind(p))
	if confirmar:
		b.add_theme_color_override("font_color", Color(0.7, 0.1, 0.1))
	return b


# ---- ações ----
## Nova receita: abre o editor numa página ainda transparente ("pendente"). Confirmou:
## a página é criada (animação) e a receita é transcrita. Cancelou: a página some.
func _nova() -> void:
	if _animando or _editor.ativo:
		return
	var p := LivroReceitas.nova_pagina(livro)
	if p.is_empty():
		return
	p["pendente"] = true
	await ir_para(int(p["id"]))
	_editar(p)

## Página nova: o papel surge (de transparente a inteiro), ainda sem texto.
func _criar_pagina(id: int) -> void:
	var lado := _lado_de(id)
	if lado < 0:
		return
	_animando = true
	_som(SOM_VIRAR)
	for c in _caixas[lado].get_children():
		c.modulate.a = 0.0
	var papel: Control = _papeis[lado]
	papel.pivot_offset = papel.size * 0.5
	papel.modulate.a = ALFA_FANTASMA
	papel.scale = Vector2(0.92, 0.92)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(papel, "modulate:a", 1.0, T_CRIAR_PAGINA)
	tw.tween_property(papel, "scale", Vector2.ONE, T_CRIAR_PAGINA).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await tw.finished
	_animando = false

## Ao abrir: o livro começa na 1ª página e corre até a página mais atual (a última
## criada); se há preparos novos, vai até cada um e escreve (abaixo).
## Preparos novos (rascunhos marcados "escrever"): ao abrir o livro, vai até cada página
## (todas, da mais antiga para a mais nova): a página está em branco e a bruxa escreve o
## nome, os passos e o resultado, linha por linha; o resto (cabeçalho, botões) aparece no fim.
func _escrever_novas() -> void:
	var novas: Array = []
	for p in livro["paginas"] + livro["rascunhos"]:
		if p.get("escrever", false):
			novas.append(p)   # a marca só sai depois de escrita (até lá a página fica em branco)
	await get_tree().create_timer(T_ABRIR).timeout   # o livro termina de abrir
	if novas.is_empty():
		var mais_nova := -1
		for p in livro["paginas"] + livro["rascunhos"]:
			mais_nova = maxi(mais_nova, int(p["id"]))
		if mais_nova >= 0 and is_inside_tree():
			await ir_para(mais_nova)
		return
	for p in novas:
		if not is_inside_tree():
			return
		await ir_para(int(p["id"]))
		await _escrever_pagina(int(p["id"]))

func _escrever_pagina(id: int) -> void:
	var lado := _lado_de(id)
	if lado < 0:
		return
	_animando = true
	var nos: Array = _escrita[lado].duplicate()
	# o que não é escrito linha a linha (cabeçalho, ingredientes, botões) aparece no fim
	var resto: Array = []
	for c in _caixas[lado].get_children():
		var tem_escrita := false
		for no in nos:
			if is_instance_valid(no) and (no == c or c.is_ancestor_of(no)):
				tem_escrita = true
		c.modulate.a = 1.0 if tem_escrita else 0.0
		if not tem_escrita:
			resto.append(c)
	for no in nos:
		if is_instance_valid(no):
			no.modulate.a = 0.0
	for no in nos:
		if not is_instance_valid(no):
			continue
		var tw := create_tween().set_parallel(true)
		tw.tween_property(no, "modulate:a", 1.0, 0.12)
		var rotulo: Label = no if no is Label else _rotulo_da_linha(no)
		if rotulo:
			rotulo.visible_ratio = 0.0
			tw.tween_property(rotulo, "visible_ratio", 1.0, T_ESCREVER_LINHA)
		await tw.finished
	if not resto.is_empty():
		var tw2 := create_tween().set_parallel(true)
		for c in resto:
			if is_instance_valid(c):
				tw2.tween_property(c, "modulate:a", 1.0, 0.3)
		await tw2.finished
	for p in livro["paginas"] + livro["rascunhos"]:
		if int(p["id"]) == id:
			p.erase("escrever")
	_animando = false

## O texto (último Label) de uma linha de passo.
func _rotulo_da_linha(linha: Node) -> Label:
	var r: Label = null
	for c in linha.get_children():
		if c is Label:
			r = c
	return r

## Página nova: a tinta aparece de cima para baixo.
func _aparecer_pagina(id: int) -> void:
	var lado := _lado_de(id)
	if lado < 0:
		return
	var caixa: Control = _caixas[lado]
	caixa.modulate.a = 0.0
	caixa.scale = Vector2(1.0, 0.85)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(caixa, "modulate:a", 1.0, 0.35)
	tw.tween_property(caixa, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await tw.finished

func _memorizar(p: Dictionary) -> void:
	LivroReceitas.memorizar(livro, p)
	Vibrar.media()
	_atualizar()

func _apagar(p: Dictionary) -> void:
	if _animando:
		return
	if _confirmar_apagar != int(p["id"]):
		_confirmar_apagar = int(p["id"])   # 1º toque pede confirmação
		_atualizar()
		return
	_confirmar_apagar = -1
	# a página some e as outras se ajeitam
	var lado := _lado_de(int(p["id"]))
	if lado >= 0:
		_animando = true
		var folha: Control = _folhas_no[lado]
		var tw := create_tween().set_parallel(true)
		tw.tween_property(folha, "modulate:a", 0.0, 0.3)
		tw.tween_property(folha, "position:y", folha.position.y + 24, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		await tw.finished
		folha.modulate.a = 1.0
		folha.position = RECT_PAG[lado].position
		_animando = false
	LivroReceitas.apagar(livro, p)
	_atualizar()

func _passar_a_limpo(p: Dictionary) -> void:
	if _animando:
		return
	if LivroReceitas.passar_a_limpo(livro, p):
		if tutorial:
			tutorial.ao_passar_a_limpo(p)   # a receita do tutorial vira "ensinada"
		await ir_para(int(p["id"]))
		await _aparecer_pagina(int(p["id"]))   # passar a limpo não abre o editor

## Tocar no papel (fora dos botões) de uma página já feita abre o detalhe.
func _papel_input(ev: InputEvent, lado: int) -> void:
	if _editor.ativo or not (ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT and not ev.pressed):
		return
	if _toque_ini.x >= 0.0 and ev.global_position.distance_to(_toque_ini) > 12.0:
		return   # foi um arrasto (virar página)
	# página em branco (ou a do "+ Nova receita"): cria uma receita. As outras não fazem nada.
	var k := _spread + lado
	if k < _folhas.size() and _folhas[k] is Dictionary and _folhas[k].has("slot"):
		_nova()


# =============================================================================
# EDITOR
# =============================================================================
func _editar(p: Dictionary) -> void:
	if p.get("tipo") == "npc":
		return
	var lado := _lado_de(int(p["id"]))
	if lado < 0:
		return
	_confirmar_apagar = -1
	_editor.abrir(p)
	_editando_lado = lado
	_atualizar()

## As duas páginas durante a edição: a receita (editável) e a paleta ao lado.
func _montar_edicao() -> void:
	var outro := 1 - _editando_lado
	for lado in 2:
		var caixa: VBoxContainer = _caixas[lado]
		for c in caixa.get_children():
			caixa.remove_child(c)
			c.queue_free()
		_papeis[lado].add_theme_stylebox_override("panel", _estilo_papel(lado, false))
		_papeis[lado].modulate.a = 1.0
		_papeis[lado].mouse_filter = Control.MOUSE_FILTER_STOP
		_carimbos[lado].visible = false
		_fitas[lado].visible = false
	_editor.montar_pagina(_caixas[_editando_lado])
	_editor.montar_paleta(_caixas[outro])
	_seta_esq.disabled = true
	_seta_dir.disabled = true
	_b_nova.disabled = true
	_indicador.text = "editando receita"

func _editor_terminou(salvou: bool) -> void:
	_editando_lado = -1
	var p: Dictionary = _editor.pagina
	if p.get("pendente", false):
		p.erase("pendente")
		if not salvou:
			LivroReceitas.apagar(livro, p)   # cancelou: a página nem chega a existir
			_atualizar()
			return
		_atualizar()
		await _criar_pagina(int(p["id"]))
		await _escrever_pagina(int(p["id"]))
		return
	_atualizar()


# =============================================================================
# NOMEAR A POÇÃO
# =============================================================================
func _montar_nomear() -> void:
	_nomear = PanelContainer.new()
	_nomear.position = Vector2(60, 220)
	_nomear.size = Vector2(520, 200)
	var st := _caixa(COR_PAPEL, 6, COR_DESTAQUE, 2)
	st.set_content_margin_all(16)
	_nomear.add_theme_stylebox_override("panel", st)
	add_child(_nomear)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	_nomear.add_child(col)
	col.add_child(_rotulo("Que nome essa poção vai ter?", 16, COR_TINTA))
	_nomear_campo = LineEdit.new()
	_nomear_campo.max_length = 32
	_nomear_campo.placeholder_text = "nome da poção"
	_nomear_campo.custom_minimum_size.y = 48
	_nomear_campo.text_submitted.connect(_salvar_nome)
	col.add_child(_nomear_campo)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	var c := _botao("Cancelar", _fechar_nomear)
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var ok := _botao("Dar nome", _salvar_nome_botao)
	ok.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(c)
	h.add_child(ok)
	col.add_child(h)
	_nomear.hide()

func _abrir_nomear(p: Dictionary) -> void:
	_nomeando = p
	_nomear_campo.text = ""
	_nomear.show()
	_nomear_campo.grab_focus()

func _salvar_nome_botao() -> void:
	_salvar_nome(_nomear_campo.text)

func _salvar_nome(nome: String) -> void:
	if _nomeando.is_empty():
		return
	if LivroReceitas.nomear_pocao(livro, _nomeando, nome, database, _gt):
		_fechar_nomear()

func _fechar_nomear() -> void:
	_nomeando = {}
	_nomear.hide()
	_atualizar()


# =============================================================================
# ABRIR / FECHAR / ARRASTAR
# =============================================================================
func _animar_abrir() -> void:
	_som(SOM_ABRIR)
	_corpo.scale = Vector2(0.15, 0.9)
	_corpo.modulate.a = 0.0
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_corpo, "scale", Vector2.ONE, T_ABRIR).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(_corpo, "modulate:a", 1.0, T_ABRIR * 0.6)

## Fecha o livro sem sair da cena: as páginas fecham na lombada e fica só a capa.
## frente: fechou voltando antes da 1ª folha (mostra a frente); senão, o verso.
func fechar_livro(frente: bool = false) -> void:
	if _animando or _fechado:
		return
	_animando = true
	_som(SOM_ABRIR)
	_confirmar_apagar = -1
	var tp := create_tween().set_parallel(true)
	for f in _folhas_no:
		tp.tween_property(f, "scale:x", 0.0, T_FOLHA).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	await tp.finished
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_corpo, "scale", Vector2(0.5, 1.0), T_FECHAR * 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(_corpo, "modulate:a", 0.0, T_FECHAR * 0.6)
	await tw.finished
	await _mostrar_fechado(frente)
	_animando = false

## Mostra o livro fechado (frente ou verso), com um pulinho.
func _mostrar_fechado(frente: bool) -> void:
	_corpo.visible = false
	_capa_frente.visible = false
	_capa_verso.visible = false
	_capa_fechada = _capa_frente if frente else _capa_verso
	_capa_fechada.visible = true
	_capa_fechada.scale = Vector2(0.85, 1.0)
	_capa_fechada.modulate.a = 0.0
	_fechado = true
	var tc := create_tween().set_parallel(true)
	tc.tween_property(_capa_fechada, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tc.tween_property(_capa_fechada, "modulate:a", 1.0, 0.15)
	await tc.finished

## Livro fechado: tocar na capa abre de novo (pela frente: 1ª folha; pelo verso: a última).
func abrir_livro() -> void:
	if _animando or not _fechado:
		return
	var pela_frente: bool = _capa_fechada == _capa_frente
	_fechado = false
	_capa_frente.visible = false
	_capa_verso.visible = false
	for f in _folhas_no:
		f.scale.x = 1.0
	_montar_lista()
	_spread = 0 if pela_frente else _ultimo_spread()
	_corpo.visible = true
	_atualizar()
	_animar_abrir()
	if not _ja_abriu:   # 1ª vez aberto (veio fechado): escreve as páginas novas
		_ja_abriu = true
		_escrever_novas()

func _montar_capa_fechada() -> void:
	_capa_frente = _montar_capa(true)
	_capa_verso = _montar_capa(false)
	_capa_fechada = _capa_frente

## Capa do livro fechado. A frente tem título, moldura dourada e estrela; o verso é liso,
## mais escuro, com a lombada do outro lado.
func _montar_capa(frente: bool) -> Control:
	var raiz := Control.new()
	raiz.position = RECT_CAPA.position
	raiz.size = RECT_CAPA.size
	raiz.pivot_offset = RECT_CAPA.size * 0.5
	raiz.visible = false
	add_child(raiz)
	var capa := Panel.new()
	capa.size = RECT_CAPA.size
	capa.mouse_filter = Control.MOUSE_FILTER_STOP
	var tem_tex := _tex("livro_capa_frente" if frente else "livro_capa_verso") != null
	capa.add_theme_stylebox_override("panel", _estilo_tex("livro_capa_frente" if frente else "livro_capa_verso",
			_caixa(COR_CAPA if frente else COR_CAPA.darkened(0.25), 10, Color(0, 0, 0, 0.5), 3)))
	capa.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton or ev is InputEventScreenTouch:
			accept_event())   # tocar ou arrastar na capa: _livro_fechado_input
	raiz.add_child(capa)
	var lombada := ColorRect.new()
	lombada.color = Color(0, 0, 0, 0.3)
	lombada.size = Vector2(12, RECT_CAPA.size.y)
	lombada.position = Vector2(0 if frente else RECT_CAPA.size.x - 12, 0)
	lombada.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lombada.visible = not tem_tex   # a imagem já tem lombada e moldura
	raiz.add_child(lombada)
	if frente:
		var moldura := Panel.new()
		moldura.position = Vector2(18, 18)
		moldura.size = RECT_CAPA.size - Vector2(36, 36)
		moldura.mouse_filter = Control.MOUSE_FILTER_IGNORE
		moldura.add_theme_stylebox_override("panel", _caixa(Color(0, 0, 0, 0), 6, Color(COR_OURO, 0.8), 2))
		moldura.visible = not tem_tex
		raiz.add_child(moldura)
		var titulo := _rotulo("Receitas", 34, COR_OURO, false)
		titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		titulo.size = Vector2(RECT_CAPA.size.x, 50)
		titulo.position = Vector2(0, RECT_CAPA.size.y * 0.32)
		raiz.add_child(titulo)
		var estrela := _rotulo("★", 40, COR_OURO, false)
		estrela.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		estrela.size = Vector2(RECT_CAPA.size.x, 50)
		estrela.position = Vector2(0, RECT_CAPA.size.y * 0.32 + 64)
		raiz.add_child(estrela)
	else:
		var selo := _rotulo("✦", 30, Color(COR_OURO, 0.45), false)
		selo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		selo.size = Vector2(RECT_CAPA.size.x, 40)
		selo.position = Vector2(0, RECT_CAPA.size.y - 80)
		raiz.add_child(selo)
	var x := _botao("✕", fechar)
	x.name = "X"
	x.position = Vector2(RECT_CAPA.size.x - 40, -6)
	x.size = Vector2(44, 40)
	x.add_theme_stylebox_override("normal", _caixa(COR_CAPA, 8, Color(1, 1, 1, 0.3), 1))
	x.add_theme_color_override("font_color", Color(1, 0.95, 0.85))
	raiz.add_child(x)
	return raiz

## Toque fora do livro (no fundo escuro) fecha a cena.
func _fundo_input(ev: InputEvent) -> void:
	if not ((ev is InputEventMouseButton or ev is InputEventScreenTouch) and ev.pressed):
		return
	if _editor.ativo or _nomear.visible or _detalhe.visible:
		return
	if _fechado:
		return   # livro fechado: _livro_fechado_input (toque ou arrasto)
	if RECT_LIVRO.has_point(ev.position):
		return
	fechar()

func fechar() -> void:
	if _animando:
		return
	if tutorial and not tutorial.pode_sair():
		return
	_animando = true
	_som(SOM_ABRIR)
	if _fechado:   # já fechado: só a capa some
		var tf := create_tween().set_parallel(true)
		tf.tween_property(_capa_fechada, "scale", Vector2(0.15, 0.9), T_FECHAR).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tf.tween_property(self, "modulate:a", 0.0, T_FECHAR + 0.05)
		await tf.finished
		fechou.emit()
		queue_free()
		return
	# primeiro as páginas fecham na lombada, depois o livro some
	var tp := create_tween().set_parallel(true)
	for f in _folhas_no:
		tp.tween_property(f, "scale:x", 0.0, T_FOLHA).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	if is_instance_valid(_b_nova):
		tp.tween_property(_b_nova, "modulate:a", 0.0, T_FOLHA)
	await tp.finished
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_corpo, "scale", Vector2(0.15, 0.9), T_FECHAR).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(_corpo, "modulate:a", 0.0, T_FECHAR)
	tw.tween_property(self, "modulate:a", 0.0, T_FECHAR + 0.05)
	await tw.finished
	fechou.emit()
	queue_free()

func _input(event: InputEvent) -> void:
	if not is_visible_in_tree() or UiModal.bloqueia(self):
		return   # pausa (ou outra janela) por cima: o toque é dela
	if event is InputEventMouseButton and UiModal.em_botao_prioritario(self, event.position):
		return   # toque no ☰ da pausa
	if event.is_action_pressed("ui_cancel"):
		if _nomear.visible:
			_fechar_nomear()
		elif _detalhe.visible:
			_detalhe.fechar()
		elif _editor.ativo:
			_editor._fim(false)
		else:
			fechar()
		get_viewport().set_input_as_handled()
		return
	if _fechado:
		_livro_fechado_input(event)
		return
	if _editor.ativo or _nomear.visible or _detalhe.visible:
		return
	if tutorial and not tutorial.pode_virar():
		return
	# arrastar para o lado passa a página
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed and RECT_LIVRO.has_point(event.position):
			_toque_ini = event.position
		elif not event.pressed and _toque_ini.x >= 0.0:
			var d: Vector2 = event.position - _toque_ini
			if absf(d.x) > SWIPE_MIN and absf(d.y) < absf(d.x):
				if d.x < 0 and _spread >= _ultimo_spread() and not _animando:
					fechar_livro()   # passou da última folha: o livro fecha (fica a capa)
				elif d.x > 0 and _spread <= 0 and not _animando:
					fechar_livro(true)   # voltou antes da primeira folha: fecha pela frente
				else:
					_passar(-1 if d.x > 0 else 1)
			_limpar_toque.call_deferred()   # o papel ainda lê _toque_ini neste mesmo toque


## Livro fechado: tocar na capa abre; tocar fora sai. Arrastar para qualquer lado sai
## (na capa ou no verso).
var _toque_fechado := Vector2(-1, -1)
func _livro_fechado_input(event: InputEvent) -> void:
	if _animando or not (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT):
		return
	if event.pressed:
		_toque_fechado = event.position
		return
	if _toque_fechado.x < 0.0:
		return
	var d: Vector2 = event.position - _toque_fechado
	var ini := _toque_fechado
	_toque_fechado = Vector2(-1, -1)
	var x = _capa_fechada.get_node_or_null("X")
	if x and x.get_global_rect().has_point(ini):
		return   # o ✕ da capa cuida
	if d.length() > SWIPE_MIN:
		# puxar a capa como quem abre um livro: frente da direita para a esquerda,
		# verso da esquerda para a direita (abre na última página). Outros arrastos: sai.
		var horizontal: bool = absf(d.x) > absf(d.y)
		var pela_frente: bool = _capa_fechada == _capa_frente
		if horizontal and ((pela_frente and d.x < 0.0) or (not pela_frente and d.x > 0.0)):
			abrir_livro()
		else:
			fechar()
	elif _capa_fechada.get_global_rect().has_point(event.position):
		abrir_livro()
	else:
		fechar()

func _limpar_toque() -> void:
	_toque_ini = Vector2(-1, -1)


# =============================================================================
# PEÇAS
# =============================================================================
func _rotulo(t: String, tam: int, cor: Color, quebra: bool = true) -> Label:
	var l := Label.new()
	l.text = t
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if quebra else TextServer.AUTOWRAP_OFF
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", cor)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func _botao(t: String, acao: Callable) -> Button:
	var b := Button.new()
	b.text = t
	b.button_down.connect(func(): Vibrar.leve())
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size.y = 40
	b.pressed.connect(acao)
	return b

func _spin(mn: float, mx: float, passo: float, v: float, prefixo: String, sufixo: String) -> SpinBox:
	var s := SpinBox.new()
	s.min_value = mn
	s.max_value = mx
	s.step = passo
	s.value = v
	s.prefix = prefixo
	s.suffix = sufixo
	s.custom_minimum_size = Vector2(96, 44)
	return s

func _linha() -> HSeparator:
	var s := HSeparator.new()
	s.modulate = Color(COR_SUAVE, 0.6)
	return s

func _espaco() -> Control:
	var c := Control.new()
	c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c

static func _caixa(fundo: Color, raio: int, borda: Color, largura: int) -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = fundo
	st.border_color = borda
	st.set_border_width_all(largura)
	st.set_corner_radius_all(raio)
	st.set_content_margin_all(6)
	return st

## Tema de papel: tinta escura, botões finos (o tema do jogo tem fonte 24).
func _tema() -> Theme:
	var t := Theme.new()
	t.default_font_size = 14
	for tipo in ["Label", "Button", "LineEdit", "OptionButton", "SpinBox", "PopupMenu"]:
		t.set_font_size("font_size", tipo, 14)
		t.set_color("font_color", tipo, COR_TINTA)
	for tipo in ["Button", "OptionButton"]:
		t.set_color("font_hover_color", tipo, COR_TINTA)
		t.set_color("font_pressed_color", tipo, COR_DESTAQUE)
		t.set_color("font_focus_color", tipo, COR_TINTA)
		t.set_color("font_disabled_color", tipo, Color(COR_SUAVE, 0.5))
		t.set_stylebox("normal", tipo, _caixa(Color(0, 0, 0, 0.04), 4, Color(COR_TINTA, 0.45), 1))
		t.set_stylebox("hover", tipo, _caixa(Color(0, 0, 0, 0.09), 4, Color(COR_TINTA, 0.6), 1))
		t.set_stylebox("pressed", tipo, _caixa(Color(COR_DESTAQUE, 0.18), 4, COR_DESTAQUE, 1))
		t.set_stylebox("disabled", tipo, _caixa(Color(0, 0, 0, 0.02), 4, Color(COR_TINTA, 0.15), 1))
		t.set_stylebox("focus", tipo, StyleBoxEmpty.new())
	t.set_stylebox("normal", "LineEdit", _caixa(Color(1, 1, 1, 0.55), 4, Color(COR_TINTA, 0.45), 1))
	t.set_stylebox("focus", "LineEdit", _caixa(Color(1, 1, 1, 0.7), 4, COR_DESTAQUE, 1))
	t.set_color("caret_color", "LineEdit", COR_TINTA)
	t.set_color("font_placeholder_color", "LineEdit", Color(COR_SUAVE, 0.7))
	t.set_stylebox("panel", "PopupMenu", _caixa(COR_PAPEL, 4, Color(COR_TINTA, 0.5), 1))
	t.set_color("font_hover_color", "PopupMenu", COR_DESTAQUE)
	t.set_stylebox("hover", "PopupMenu", _caixa(Color(COR_DESTAQUE, 0.15), 2, Color(0, 0, 0, 0), 0))
	return t
