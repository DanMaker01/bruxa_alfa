# =============================================================================
# hud.gd - HUD do jogo: duas cartas que viram (ver carta.gd)
#   CartaInventario: Verso / Inventario / Dialogo (DialogBox)
#   CartaStatus:     Verso / Status     / Opcoes  (OptionBox)
# mostrar_hud/sumir_hud só ativam/desativam as cartas: no diálogo elas aparecem mesmo assim.
# =============================================================================
extends Control

# =============================================================================
# CONSTANTES
# =============================================================================
## Fonte das linhas do inventário: a mesma do diálogo (tamanho e cor).
const BUTTON_FONT_SIZE = Estilo.FONTE_TEXTO
const EMPTY_FONT_SIZE = Estilo.FONTE_TEXTO
const COR_TEXTO := Estilo.TEXTO
const POPUP_AREA_BOTTOM = 640.0  # o popup fica acima do HUD (inventário/status começam em y=640)
const POPUP_ANCHOR_Y = 540.0     # altura preferida do centro do popup (sobe se não couber)

# =============================================================================
# REFERÊNCIAS UI
# =============================================================================
@onready var inventory_container = $CartaInventario/Giro/Inventario/MarginContainer/ScrollContainer/VBoxContainer
@onready var status_node = $CartaStatus/Giro/Status/Status
@onready var carta_inventario: Carta = $CartaInventario
@onready var carta_status: Carta = $CartaStatus
@onready var fundo_hud: ColorRect = $FundoHUD

# =============================================================================
# DEPENDÊNCIAS
# =============================================================================
var game_manager = null
var game_temp = null
var database = null

# =============================================================================
# POPUP
# =============================================================================
@export var popup_scene = preload("res://scenes/core/popup_item.tscn")
var popup_instance = null

# =============================================================================
# ESCOLHER ITEM (CmdAplicarPocao): o inventário abre, tocar num item mostra um
# botão de ação no popup; "Desistir" cancela. Resultado no sinal item_escolhido.
# =============================================================================
signal item_escolhido(id: String)   # "" = desistiu
## Escolhendo item: tocou num item (popup aberto) ou fechou o popup (""). Para a prévia.
signal item_em_foco(id: String)
var _escolha_texto: String = ""
var _escolha_ativo_antes: bool = true
var _botao_desistir: Button

# =============================================================================
# CICLO DE VIDA
# =============================================================================

func _ready():
	var lista = get_node_or_null("CartaInventario/Giro/Inventario/MarginContainer/ScrollContainer")
	if lista and lista.has_signal("linha_tocada"):
		lista.linha_tocada.connect(_on_linha_tocada)
	# o nó fica sempre visível; "visible" da cena vira ativo/inativo das cartas
	var comecar_ativo := visible
	visible = true
	set_ativo(comecar_ativo)
	_montar_dialogo()
	# menus que cobrem a tela: enquanto abertos, as cartas não recebem toques
	for nome in ["PauseMenu", "MenuPrincipal"]:
		var m = get_parent().get_node_or_null(nome)
		if m:
			m.add_to_group(UiModal.GRUPO)
	_find_dependencies()
	_connect_signals()
	_create_popup()
	_refresh_inventory()
	_update_status()

# =============================================================================
# CARTAS
# =============================================================================

## Ativo = cartas aparecem (verso/abertas). Inativo = somem, menos para o diálogo.
## Ativando as duas: primeiro o inventário, depois (ATRASO_STATUS s) o status.
const ATRASO_STATUS: float = 0.25
var _ativo_token: int = 0

func set_ativo(v: bool) -> void:
	_ativo_token += 1
	if not v and popup_instance and popup_instance.visible and _escolha_texto == "":
		popup_instance.hide_item()   # HUD sumindo (caldeirão, cena): fecha o popup junto
	fundo_hud.visible = v
	carta_inventario.ativa = v
	if not v or carta_status.ativa:
		carta_status.ativa = v
		return
	var meu := _ativo_token
	await get_tree().create_timer(ATRASO_STATUS, true).timeout
	if meu == _ativo_token:
		carta_status.ativa = true

## Põe a DialogBox e a OptionBox (de main.tscn) dentro das cartas, como faces.
## Espera um frame: a DialogBox cria a tela escura no pai original antes de mudar de lugar.
func _montar_dialogo() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	var canvas := get_parent()
	_colocar_na_carta(canvas.get_node_or_null("DialogBox"), carta_inventario.face("Dialogo"))
	_colocar_na_carta(canvas.get_node_or_null("OptionBox"), carta_status.face("Opcoes"))

## Margem (px) entre a borda da caixa preta (painel do diálogo ou botão) e o texto dela.
const MARGEM_CONTEUDO: float = 20.0
## Margem (px) entre a borda da carta e a caixa preta: diálogo, botões das opções e o
## botão de avançar ficam todos com a mesma (igual a OptionBox.MARGEM_AVANCAR).
const MARGEM_CARTA: float = 14.0

func _colocar_na_carta(caixa: Control, face: Control) -> void:
	if caixa == null or face == null:
		push_warning("[HUD] caixa de diálogo/opções não encontrada")
		return
	caixa.reparent(face, false)
	caixa.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	caixa.scale = Vector2.ONE
	var painel = caixa.get("panel")
	if caixa.get("margem_texto") != null:
		# opções: a carta é o fundo, o painel fica transparente (os botões são pretos)
		if painel is CanvasItem:
			painel.self_modulate.a = 0.0
		# opções: botões com a mesma margem da carta que o avançar; texto com MARGEM_CONTEUDO
		caixa.margem = MARGEM_CARTA
		caixa.margem_texto = MARGEM_CONTEUDO
		if caixa.has_method("_setup_ui"):
			caixa._setup_ui()
		var adv = caixa.get("advance_button")
		if adv and caixa.has_method("_estilizar_botao"):
			caixa._estilizar_botao(adv)
	else:
		# diálogo: painel preto com a mesma margem da carta que o avançar, texto com MARGEM_CONTEUDO
		if painel is CanvasItem:
			painel.self_modulate.a = 1.0
		if painel is Control:
			painel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			painel.offset_left = MARGEM_CARTA
			painel.offset_top = MARGEM_CARTA
			painel.offset_right = -MARGEM_CARTA
			painel.offset_bottom = -MARGEM_CARTA
		var m := caixa.get_node_or_null("Panel/MarginContainer") as Control
		if m:
			m.offset_left = MARGEM_CONTEUDO
			m.offset_top = MARGEM_CONTEUDO
			m.offset_right = -MARGEM_CONTEUDO
			m.offset_bottom = -MARGEM_CONTEUDO

# =============================================================================
# INICIALIZAÇÃO
# =============================================================================

func _find_dependencies():
	"""Busca referências ao GameManager, GameTemp e Database"""
	var main = get_tree().current_scene
	if not main:
		return
	
	game_manager = main.get_node_or_null("GameManager")
	if not game_manager:
		return
	
	game_temp = game_manager.get_node_or_null("GameTemp")
	database = game_manager.get_node_or_null("DatabaseManager")

func _connect_signals():
	"""Conecta os sinais do GameTemp"""
	if not game_temp:
		return
	
	if game_temp.has_signal("inventory_changed"):
		game_temp.inventory_changed.connect(_on_inventory_changed)
	
	if game_temp.has_signal("personality_changed"):
		game_temp.personality_changed.connect(_on_personality_changed)
	

func _create_popup():
	"""Cria o popup de itens (invisível inicialmente)"""
	if not popup_scene:
		return
	
	popup_instance = popup_scene.instantiate()
	add_child(popup_instance)
	popup_instance.visible = false
	popup_instance.popup_closed.connect(_on_popup_closed)

# =============================================================================
# INVENTÁRIO
# =============================================================================

func _refresh_inventory():
	"""Atualiza a lista de itens no inventário"""
	if not game_temp:
		return
	
	_clear_inventory()
	
	var inventory = game_temp.get_inventory()
	
	if inventory.is_empty():
		_show_empty_inventory()
		return
	
	_populate_inventory(inventory)

const T_FADE_VAZIO: float = 0.3

func _clear_inventory():
	"""Remove todos os filhos do container de inventário"""
	var tem_itens: bool = game_temp != null and not game_temp.get_inventory().is_empty()
	for child in inventory_container.get_children():
		if child.has_meta("vazio") and tem_itens:
			# chegou o primeiro item: "(Inventário vazio)" some com fade em vez de sumir de vez
			if not child.has_meta("saindo"):
				child.set_meta("saindo", true)
				var tw := child.create_tween()
				tw.tween_property(child, "modulate:a", 0.0, T_FADE_VAZIO)
				tw.tween_callback(child.queue_free)
			continue
		child.queue_free()

func _show_empty_inventory():
	"""Mostra mensagem de inventário vazio"""
	var label = Label.new()
	label.text = "(Inventário vazio)"
	label.set_meta("vazio", true)
	label.add_theme_font_size_override("font_size", EMPTY_FONT_SIZE)
	label.add_theme_color_override("font_color", Color(COR_TEXTO, 0.6))
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	inventory_container.add_child(label)

func _populate_inventory(inventory: Dictionary):
	"""Cria botões para cada item do inventário"""
	for item_name in inventory:
		var quantity = inventory[item_name]
		var item: ItemData = database.get_item(item_name) if database else null
		
		var button = _create_item_button(item.get_nome() if item else item_name, quantity)
		button.set_meta("item", item_name)
		button.mouse_filter = Control.MOUSE_FILTER_IGNORE   # quem decide toque x arraste é a ListaRolavel
		if item_name == _item_chegando:
			_esconder_linha(button)   # poção ainda voando: a linha recriada continua escondida
		inventory_container.add_child(button)

# =============================================================================
# ITEM NOVO (poção chegando no inventário)
# =============================================================================
func _linha_do_item(id: String) -> Control:
	for c in inventory_container.get_children():
		if c.has_meta("vazio"):
			continue
		if c.has_meta("item") and c.get_meta("item") == id and not c.is_queued_for_deletion():
			return c
	return null

## Rola a lista até a linha do item e devolve o centro dela na tela (ou da carta, se não achar).
## esconder = true deixa a linha invisível até destacar_item().
## Item que está chegando (escondido até destacar_item): se o inventário for remontado no
## meio do voo (ex.: o livro avisa um nome novo), a linha nova também nasce escondida.
var _item_chegando: String = ""
const ESPERA_MAX_CHEGANDO: float = 6.0

func preparar_item_chegando(id: String, esconder: bool = true) -> Vector2:
	if esconder and _item_chegando != id:
		_item_chegando = id
		# segurança: se ninguém chamar destacar_item (voo interrompido), mostra mesmo assim
		get_tree().create_timer(ESPERA_MAX_CHEGANDO).timeout.connect(func():
			if _item_chegando == id:
				destacar_item(id))
	var linha := _linha_do_item(id)
	if linha == null:
		return carta_inventario.global_position + carta_inventario.size * 0.5
	var lista = inventory_container.get_parent()
	if lista is ScrollContainer:
		lista.ensure_control_visible(linha)
	if esconder:
		_esconder_linha(linha)
	return linha.global_position + linha.size * 0.5

## Linha escondida: transparente E sem texto (o nome só aparece no destaque).
func _esconder_linha(linha: Control) -> void:
	linha.modulate.a = 0.0
	if linha is Button and not linha.has_meta("texto_escondido"):
		linha.set_meta("texto_escondido", linha.text)
		linha.text = ""

func _revelar_texto(linha: Control) -> void:
	if linha is Button and linha.has_meta("texto_escondido"):
		linha.text = str(linha.get_meta("texto_escondido"))
		linha.remove_meta("texto_escondido")

## A linha do item aparece com um brilho dourado.
func destacar_item(id: String) -> void:
	if _item_chegando == id:
		_item_chegando = ""
	var linha := _linha_do_item(id)
	if linha == null:
		return
	_revelar_texto(linha)
	var tw := linha.create_tween()
	if linha.modulate.a < 0.5:   # poção nova (escondida): aparece com o brilho
		linha.modulate = Color(1.6, 1.3, 0.6, 0.0)
		tw.tween_property(linha, "modulate", Color(1.6, 1.3, 0.6, 1.0), 0.2)
	else:                        # já estava na lista: só brilha, sem sumir
		tw.tween_property(linha, "modulate", Color(1.6, 1.3, 0.6, 1.0), 0.2)
	tw.tween_property(linha, "modulate", Color.WHITE, 0.6)

func _create_item_button(item_name: String, quantity: int) -> Button:
	"""Cria um botão para um item do inventário"""
	var button = Button.new()
	button.text = item_name + " (x" + str(quantity) + ")"
	button.add_theme_font_size_override("font_size", BUTTON_FONT_SIZE)
	button.add_theme_color_override("font_color", COR_TEXTO)
	button.add_theme_stylebox_override("normal", _button_style_normal())
	button.add_theme_stylebox_override("hover", _button_style_hover())
	button.add_theme_stylebox_override("pressed", _button_style_pressed())
	button.custom_minimum_size = Vector2(0, 56)   # linhas altas: fácil de tocar e de arrastar
	return button

# =============================================================================
# ESTILOS DOS BOTÕES
# =============================================================================

func _button_style_normal():
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.15, 0.15, 0.25, 0.0)
	style.border_width_bottom = 1
	style.border_color = Color(0.3, 0.3, 0.5, 0.3)
	return style

func _button_style_hover():
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.2, 0.3, 0.5, 0.3)
	style.border_width_bottom = 2
	style.border_color = Color(0.4, 0.6, 0.9, 0.5)
	return style

func _button_style_pressed():
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.3, 0.4, 0.6, 0.4)
	style.border_width_bottom = 1
	style.border_color = Color(0.5, 0.7, 1.0, 0.6)
	return style

# =============================================================================
# INTERAÇÃO COM ITENS
# =============================================================================

func _on_item_button_pressed(item_name: String):
	"""Abre o popup com informações do item"""
	
	if not game_temp or not popup_instance:
		return
	
	var quantity = game_temp.get_item_quantity(item_name)
	var item: ItemData = database.get_item(item_name) if database else null
	var titulo = item.get_nome() if item else item_name
	var item_data = {"descricao": item.descricao} if item and item.descricao != "" else {}
	if item:
		item_data["A"] = CalculadoraPocao.matriz_do_item(item)
	
	# 🔥 O POPUP SE POSICIONA SOZINHO depois de saber o próprio tamanho:
	# centralizado no clique (x) e sempre inteiro dentro da área acima do HUD.
	var screen_size = get_viewport().get_visible_rect().size
	var anchor = Vector2(get_global_mouse_position().x, POPUP_ANCHOR_Y)
	var area = Rect2(0, 0, screen_size.x, POPUP_AREA_BOTTOM)
	carta_inventario.segurar = true   # não desvira com o popup aberto
	popup_instance.show_item(titulo, item_data, quantity, anchor, area)
	if _escolha_texto != "":
		popup_instance.mostrar_acao(_escolha_texto, _terminar_escolha.bind(item_name))
		item_em_foco.emit(item_name)
	elif item and _pode_usar():
		popup_instance.mostrar_acao("Usar", _usar_item.bind(item_name))   # no meio de cena: só olhar

## Abre o inventário para escolher um item. texto_botao: ação no popup (ex.: "Aplicar poção").
func escolher_item(texto_botao: String) -> void:
	_escolha_texto = texto_botao
	_escolha_ativo_antes = carta_inventario.ativa
	set_ativo(true)
	carta_inventario.abrir()
	carta_inventario.segurar = true
	if _botao_desistir == null:
		_botao_desistir = Button.new()
		_botao_desistir.text = "Desistir"
		_botao_desistir.add_theme_font_size_override("font_size", BUTTON_FONT_SIZE)
		Estilo.botao_preto(_botao_desistir)
		_botao_desistir.custom_minimum_size = Vector2(LARG_DESISTIR, 56)
		_botao_desistir.size = _botao_desistir.custom_minimum_size
		_botao_desistir.pressed.connect(func():
			Vibrar.leve()
			_terminar_escolha(""))
		add_child(_botao_desistir)
	_botao_desistir.position = Vector2((get_viewport().get_visible_rect().size.x - LARG_DESISTIR) * 0.5, POPUP_AREA_BOTTOM - 70.0)
	_botao_desistir.visible = true

const LARG_DESISTIR: float = 200.0

## Popup x diálogo x Desistir:
##  - chegou diálogo (a carta vira para ele): fecha o popup do item;
##  - com o popup aberto o Desistir some (o popup cobriria ele); fechou, ele volta.
func _process(_delta: float) -> void:
	if popup_instance == null:
		return
	if popup_instance.visible and carta_inventario._quer_prioridade():
		popup_instance.hide_item()
	if _botao_desistir:
		_botao_desistir.visible = _escolha_texto != "" and not popup_instance.visible

func _terminar_escolha(id: String) -> void:
	if _escolha_texto == "":
		return
	_escolha_texto = ""
	if _botao_desistir:
		_botao_desistir.visible = false
	if popup_instance and popup_instance.visible:
		popup_instance.hide_item()
	carta_inventario.segurar = false
	carta_inventario.fechar()
	set_ativo(_escolha_ativo_antes)
	item_escolhido.emit(id)

func _pode_usar() -> bool:
	var interp = game_manager.get_node_or_null("Interpeter") if game_manager else null
	return interp != null and (not interp.has_method("pode_usar_item") or interp.pode_usar_item())

## Botão "Usar" do popup: aplica o item na bruxa e roda o efeito dele (se tiver).
func _usar_item(id: String) -> void:
	var interp = game_manager.get_node_or_null("Interpeter") if game_manager else null
	if interp == null or not interp.has_method("usar_item"):
		return
	carta_inventario.segurar = false
	carta_inventario.fechar()
	interp.usar_item(id)

func _on_linha_tocada(linha: Control) -> void:
	if linha.has_meta("item"):
		Vibrar.leve()
		_on_item_button_pressed(linha.get_meta("item"))

func _on_popup_closed():
	"""Fecha o popup"""
	if popup_instance:
		popup_instance.visible = false
	carta_inventario.segurar = _escolha_texto != ""   # escolhendo item: o inventário fica aberto
	if _escolha_texto != "":
		item_em_foco.emit("")

# =============================================================================
# STATUS
# =============================================================================

func _update_status():
	"""Atualiza o status da bruxa chamando a cena Status"""
	if status_node and status_node.has_method("atualizar"):
		status_node.atualizar()
	else:
		push_warning("[HUD] Status node não encontrado ou sem método atualizar")

# =============================================================================
# SINAIS
# =============================================================================

func _on_inventory_changed():
	"""Atualiza o inventário quando ele muda"""
	_refresh_inventory()

func _on_personality_changed(_name: String):
	"""Atualiza o status quando uma personalidade muda"""
	_update_status()
