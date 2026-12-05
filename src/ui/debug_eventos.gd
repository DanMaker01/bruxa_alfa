# debug_eventos.gd
# Debug: em cima de cada evento do mapa, o id e o estado (ligado pelo menu de debug, aba "Mapa"):
#   linha 1  id do evento                       (▶ = rodando agora)
#   linha 2  pág ativa / total · gatilho · sólido/passável · nº de condições da página
#   linha 3  self-variables diferentes de 0 (A=1 ...), se houver
# Cinza = nenhuma página vale (o evento está "desligado").
# Como o DebugAreas: fica fora do Mundo e desenha em coordenadas do mundo.
class_name DebugEventos
extends Node2D

const TAM := 12
const COR := Color(1.0, 0.95, 0.6)
const COR_RODANDO := Color(0.45, 1.0, 0.5)
const COR_SEM_PAGINA := Color(0.65, 0.65, 0.65)

var mundo: Node = null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	z_as_relative = false
	z_index = 4001
	visible = false

func _process(_delta: float) -> void:
	if visible:
		queue_redraw()

func _draw() -> void:
	if not is_instance_valid(mundo):
		return
	var fonte := ThemeDB.fallback_font
	var gt = get_node_or_null("/root/Main/GameManager/GameTemp")
	var interp = get_node_or_null("/root/Main/GameManager/Interpeter")
	for ev in DebugAreas._eventos(mundo):
		var id: String = ev.evento.id if ev.get("evento") else str(ev.name)
		var idx: int = ev.get_active_page_index() if ev.has_method("get_active_page_index") else -1
		var total: int = ev.get_pages_count() if ev.has_method("get_pages_count") else 0
		var chave: String = ev.chave_self() if ev.has_method("chave_self") else ""
		var rodando: bool = bool(ev.get("is_event_running"))
		if not rodando and interp and interp.has_method("is_page_running") and idx >= 0:
			rodando = interp.is_page_running(id, idx, chave)
		var linhas: Array = [("▶ " if rodando else "") + id]
		var pd = ev._get_active_page_data() if idx >= 0 else null
		if pd:
			var conds: int = pd.condicoes.size() if "condicoes" in pd else 0
			linhas.append("pág %d/%d · %s · %s%s" % [idx + 1, total, pd.get_trigger(),
				"passável" if pd.passavel else "sólido", (" · %d cond" % conds) if conds > 0 else ""])
		else:
			linhas.append("sem página ativa (%d)" % total)
		if gt and chave != "" and "self_vars" in gt:
			var sv: Dictionary = gt.self_vars.get(chave, {})
			var partes: Array = []
			for k in sv:
				if not is_zero_approx(float(sv[k])):
					partes.append("%s=%s" % [k, str(sv[k])])
			if not partes.is_empty():
				linhas.append("self " + " ".join(partes))
		# acima do desenho da página (ou um pouco acima do nó)
		var topo := 40.0
		var pag = ev._get_active_page_node() if idx >= 0 else null
		if pag and pag.has_method("tamanho_base"):
			topo = maxf(pag.tamanho_base().y * absf(pag.global_scale.y) * 0.5, 20.0)
		var base: Vector2 = to_local(ev.global_position) + Vector2(0, -topo - 6 - (linhas.size() - 1) * (TAM + 2))
		var cor: Color = COR_RODANDO if rodando else (COR if pd else COR_SEM_PAGINA)
		for k in linhas.size():
			var txt: String = linhas[k]
			var w: float = fonte.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, TAM).x
			var p := base + Vector2(-w * 0.5, k * (TAM + 2))
			draw_string_outline(fonte, p, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, TAM, 4, Color.BLACK)
			draw_string(fonte, p, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, TAM, cor if k == 0 else Color.WHITE)
