# editor_mapa.py - aba Editor de mapa: ver o mapa com o fundo e mexer nos eventos.
#   - fundo: os Sprite2D do .tscn (a camada que anda junto com a bruxa forte, as outras claras)
#   - eventos: arrastar muda a posição do nó; cores: passagem amarelo, NPC azul, automático roxo,
#     spawn verde, sem evento cinza. Mostra o sprite da página 1 quando acha.
#   - chegadas (losangos laranja): onde a bruxa aparece quando algum teleporte traz para este mapa.
#     Arrastar muda a posicao do CmdTeleportar no evento de origem; a ponta mostra a direção.
#   - Novo evento: cria o .tres (modelo NPC, passagem, automático ou vazio) e o nó no mapa.
#   - Colocar existente: um nó novo apontando para um evento que já existe.
#   - Ligar ao nó: põe o evento escolhido num nó que já existe (ex.: Guarda1 sem evento).
#   - Salvar grava o .tscn (só as linhas que mudaram) e os eventos das chegadas mexidas.
#     Antes confere se o arquivo mudou fora daqui (Godot salvou?) e pergunta.
# Atalhos: roda do mouse = zoom, botão do meio/espaço+arrastar = rolar, setas = mover 1 px
# (Shift = 1 grade), Delete = tirar do mapa, duplo clique = abrir na aba Eventos.
import glob
import os
import re

from PySide6 import QtCore, QtGui, QtWidgets as W

from nucleo import indice as ind
from nucleo import mapa_tscn
from nucleo import modelos_evento as modelos
from nucleo import navegar

TITULO = "Editor de mapa"
CORES = {"passagem": "#f2c14e", "npc": "#5c8dd6", "auto": "#9a5cd6", "spawn": "#3a9d54", "vazio": "#8a8a8a", "chegada": "#ff7a2f"}
DIRECOES = ["centro", "esq", "dir"]
AVISO = ("Se a cena estiver aberta no Godot: salve aqui, depois no Godot escolha recarregar quando ele perguntar. "
         "Não salve no Godot a cena antiga por cima.")


def _res_para_arq(raiz, res):
    return os.path.join(raiz, *str(res)[6:].split("/")) if str(res).startswith("res://") else str(res)


def _arq_para_res(raiz, p):
    return "res://" + os.path.relpath(p, raiz).replace("\\", "/")


# ---------------------------------------------------------------- sprites dos eventos
_cache_pix = {}


def pix_spriteframes(raiz, res, anim=None):
    """Primeiro quadro da animação (ou da primeira) de um SpriteFrames .tres. None se não der."""
    chave = (res, anim)
    if chave in _cache_pix:
        return _cache_pix[chave]
    pm = None
    try:
        txt = ind._ler(_res_para_arq(raiz, res))
        ext = {m.group(2): m.group(1) for m in re.finditer(r'\[ext_resource [^\]]*path="([^"]+)"[^\]]*id="([^"]+)"', txt)}
        subs = {}
        for m in re.finditer(r'\[sub_resource type="AtlasTexture" id="([^"]+)"\]\n((?:[^\[].*\n?)*)', txt):
            a = re.search(r'atlas = ExtResource\("([^"]+)"\)', m.group(2))
            r = re.search(r"region = Rect2\(([-\d.]+), ([-\d.]+), ([-\d.]+), ([-\d.]+)\)", m.group(2))
            if a:
                subs[m.group(1)] = (ext.get(a.group(1)), [float(x) for x in r.groups()] if r else None)
        anims = re.findall(r'"frames": \[(.*?)\],\s*"loop": \w+,\s*"name": &"([^"]*)"', txt, re.S)
        escolhida = next((f for f, n in anims if n == anim), anims[0][0] if anims else "")
        m = re.search(r'"texture": (ExtResource|SubResource)\("([^"]+)"\)', escolhida)
        if m:
            if m.group(1) == "ExtResource":
                img = QtGui.QPixmap(_res_para_arq(raiz, ext.get(m.group(2), "")))
                pm = img if not img.isNull() else None
            else:
                path, reg = subs.get(m.group(2), (None, None))
                img = QtGui.QPixmap(_res_para_arq(raiz, path or ""))
                if not img.isNull():
                    pm = img.copy(*[int(x) for x in reg]) if reg else img
    except Exception:  # noqa: BLE001
        pm = None
    _cache_pix[chave] = pm
    return pm


# ---------------------------------------------------------------- itens da cena
class Marcador(W.QGraphicsObject):
    """Um evento (nó do mapa) ou uma chegada de teleporte. Arrastável."""
    movido = QtCore.Signal(object)

    def __init__(self, tipo, nome, pix=None, direcao=0):
        super().__init__()
        self.tipo, self.nome, self.pix, self.direcao = tipo, nome, pix, direcao
        self.grade = 0
        self.dados = {}
        self.setFlags(W.QGraphicsItem.ItemIsMovable | W.QGraphicsItem.ItemIsSelectable | W.QGraphicsItem.ItemSendsGeometryChanges
                      | W.QGraphicsItem.ItemIsFocusable)
        self.setZValue(20 if tipo == "chegada" else 10)
        self.setCursor(QtCore.Qt.OpenHandCursor)

    def _ret(self):
        if self.tipo == "chegada":
            return QtCore.QRectF(-12, -12, 24, 24)
        if self.pix:
            w, h = self.pix.width(), self.pix.height()
            return QtCore.QRectF(-w / 2, -h / 2, w, h)
        return QtCore.QRectF(-16, -16, 32, 32)

    def boundingRect(self):
        return self._ret().adjusted(-4, -22, 60, 4)

    def shape(self):
        p = QtGui.QPainterPath()
        p.addRect(self._ret().adjusted(-3, -3, 3, 3))
        return p

    def paint(self, p, _opt, _w=None):
        r = self._ret()
        cor = QtGui.QColor(CORES.get(self.tipo, "#888"))
        sel = self.isSelected()
        if self.tipo == "chegada":
            pol = QtGui.QPolygonF([QtCore.QPointF(0, -12), QtCore.QPointF(12, 0), QtCore.QPointF(0, 12), QtCore.QPointF(-12, 0)])
            p.setBrush(QtGui.QColor(cor.red(), cor.green(), cor.blue(), 170))
            p.setPen(QtGui.QPen(QtGui.QColor("white") if sel else cor.darker(150), 3 if sel else 1.5))
            p.drawPolygon(pol)
            if self.direcao in (1, 2):
                s = -1 if self.direcao == 1 else 1
                p.setPen(QtGui.QPen(cor, 3))
                p.drawLine(QtCore.QPointF(0, 0), QtCore.QPointF(26 * s, 0))
                p.drawLine(QtCore.QPointF(26 * s, 0), QtCore.QPointF(19 * s, -6))
                p.drawLine(QtCore.QPointF(26 * s, 0), QtCore.QPointF(19 * s, 6))
        else:
            if self.pix:
                p.setOpacity(0.9)
                p.drawPixmap(r.topLeft(), self.pix)
                p.setOpacity(1)
                p.setBrush(QtCore.Qt.NoBrush)
            else:
                p.setBrush(QtGui.QColor(cor.red(), cor.green(), cor.blue(), 110))
            p.setPen(QtGui.QPen(QtGui.QColor("white") if sel else cor, 3 if sel else 2, QtCore.Qt.SolidLine if self.tipo != "vazio" else QtCore.Qt.DashLine))
            p.drawRect(r)
            p.setPen(QtGui.QPen(cor, 1))
            p.drawLine(QtCore.QPointF(-5, 0), QtCore.QPointF(5, 0))
            p.drawLine(QtCore.QPointF(0, -5), QtCore.QPointF(0, 5))
        # rótulo
        f = p.font()
        f.setPointSize(9)
        f.setBold(sel)
        p.setFont(f)
        txt = self.nome
        fm = QtGui.QFontMetrics(f)
        tr = QtCore.QRectF(r.left(), r.top() - 18, fm.horizontalAdvance(txt) + 8, 16)
        p.setPen(QtCore.Qt.NoPen)
        p.setBrush(QtGui.QColor(0, 0, 0, 160))
        p.drawRoundedRect(tr, 3, 3)
        p.setPen(QtGui.QColor("white"))
        p.drawText(tr, QtCore.Qt.AlignCenter, txt)

    def itemChange(self, change, value):
        if change == W.QGraphicsItem.ItemPositionChange and self.grade:
            g = self.grade
            return QtCore.QPointF(round(value.x() / g) * g, round(value.y() / g) * g)
        if change == W.QGraphicsItem.ItemPositionHasChanged:
            self.movido.emit(self)
        if change == W.QGraphicsItem.ItemSelectedHasChanged:
            self.update()
        return super().itemChange(change, value)

    def mouseDoubleClickEvent(self, e):
        ev = self.dados.get("evento_id")
        if ev:
            navegar.abrir_evento(ev, self.dados.get("pag"), self.dados.get("cmd"))
        super().mouseDoubleClickEvent(e)


class Vista(W.QGraphicsView):
    teclas = QtCore.Signal(object)

    def __init__(self, cena):
        super().__init__(cena)
        self.setRenderHints(QtGui.QPainter.Antialiasing | QtGui.QPainter.SmoothPixmapTransform)
        self.setDragMode(W.QGraphicsView.RubberBandDrag)
        self.setTransformationAnchor(W.QGraphicsView.AnchorUnderMouse)
        self.setBackgroundBrush(QtGui.QColor("#2a2a2e"))
        self._pan = None

    def wheelEvent(self, e):
        f = 1.15 if e.angleDelta().y() > 0 else 1 / 1.15
        self.scale(f, f)

    def mousePressEvent(self, e):
        if e.button() == QtCore.Qt.MiddleButton:
            self._pan = e.position()
            self.setCursor(QtCore.Qt.ClosedHandCursor)
            return
        super().mousePressEvent(e)

    def mouseMoveEvent(self, e):
        if self._pan is not None:
            d = e.position() - self._pan
            self._pan = e.position()
            self.horizontalScrollBar().setValue(self.horizontalScrollBar().value() - int(d.x()))
            self.verticalScrollBar().setValue(self.verticalScrollBar().value() - int(d.y()))
            return
        super().mouseMoveEvent(e)

    def mouseReleaseEvent(self, e):
        if self._pan is not None and e.button() == QtCore.Qt.MiddleButton:
            self._pan = None
            self.setCursor(QtCore.Qt.ArrowCursor)
            return
        super().mouseReleaseEvent(e)

    def keyPressEvent(self, e):
        self.teclas.emit(e)
        if not e.isAccepted():
            super().keyPressEvent(e)


# ---------------------------------------------------------------- diálogo de evento novo
class DialogoNovo(W.QDialog):
    def __init__(self, parent, raiz, I, mapa_res, xy):
        super().__init__(parent)
        self.setWindowTitle("Novo evento")
        self.raiz, self.I = raiz, I
        base = ind.stem(mapa_res).replace("mapa_", "")
        lay = W.QFormLayout(self)
        self.tipo = W.QComboBox()
        self.tipo.addItems(["NPC (fala ao clicar)", "Passagem (porta/teleporte)", "Automático (roda uma vez ao entrar)", "Vazio"])
        lay.addRow("modelo", self.tipo)
        self.id = W.QLineEdit(base + "_")
        lay.addRow("id (nome do .tres)", self.id)
        self.no = W.QLineEdit()
        self.no.setPlaceholderText("igual ao id sem o mapa")
        lay.addRow("nome do nó", self.no)
        animacoes = sorted(_arq_para_res(raiz, p) for p in glob.glob(os.path.join(raiz, "animacoes", "*.tres")))
        falantes = sorted(_arq_para_res(raiz, p) for p in glob.glob(os.path.join(raiz, "dados", "falantes", "*.tres")))
        self.sprite = W.QComboBox()
        self.sprite.addItem("(sem sprite)", "")
        for a in animacoes:
            self.sprite.addItem(ind.stem(a), a)
        lay.addRow("sprite", self.sprite)
        self.falante = W.QComboBox()
        self.falante.addItem("(sem nome)", "")
        for f in falantes:
            self.falante.addItem(ind.stem(f), f)
        lay.addRow("quem fala", self.falante)
        self.falas = W.QPlainTextEdit()
        self.falas.setPlaceholderText("uma fala por linha (sem travessão)")
        self.falas.setFixedHeight(90)
        lay.addRow("falas", self.falas)
        self.passavel = W.QCheckBox("a bruxa atravessa")
        lay.addRow("", self.passavel)
        self.destino = W.QComboBox()
        for m in sorted(I.mapas):
            self.destino.addItem(ind.stem(m).replace("mapa_", ""), m)
        lay.addRow("leva para", self.destino)
        self.w_chega = W.QWidget()
        h = W.QHBoxLayout(self.w_chega)
        h.setContentsMargins(0, 0, 0, 0)
        self.dx, self.dy = W.QSpinBox(), W.QSpinBox()
        for s in (self.dx, self.dy):
            s.setRange(-10000, 100000)
            h.addWidget(s)
        self.dx.setValue(200)
        self.dy.setValue(450)
        lay.addRow("chega em (x, y)", self.w_chega)
        self.dir = W.QComboBox()
        self.dir.addItems(DIRECOES)
        lay.addRow("olhando para", self.dir)
        self.pos = xy
        lay.addRow("posição no mapa", W.QLabel("%d, %d (onde está o centro da vista; arraste depois)" % xy))
        bb = W.QDialogButtonBox(W.QDialogButtonBox.Ok | W.QDialogButtonBox.Cancel)
        bb.accepted.connect(self._ok)
        bb.rejected.connect(self.reject)
        lay.addRow(bb)
        self.lay = lay
        self.tipo.currentIndexChanged.connect(self._tipo)
        self._tipo()
        self.base = base

    def _tipo(self):
        t = self.tipo.currentIndex()
        vis = {0: ["sprite", "falante", "falas", "passavel"], 1: ["sprite", "destino", "dx", "dir"], 2: ["falante", "falas"], 3: []}[t]
        self.lay.setRowVisible(self.sprite, "sprite" in vis)
        self.lay.setRowVisible(self.falante, "falante" in vis)
        self.lay.setRowVisible(self.falas, "falas" in vis)
        self.lay.setRowVisible(self.passavel, "passavel" in vis)
        self.lay.setRowVisible(self.destino, "destino" in vis)
        self.lay.setRowVisible(self.dir, "dir" in vis)
        self.lay.setRowVisible(self.w_chega, "dx" in vis)
        if t == 1:
            k = self.sprite.findText("porta")
            if k >= 0:
                self.sprite.setCurrentIndex(k)
        if t == 2:
            k = self.falante.findText("bruxa")
            if k >= 0 and self.falante.currentIndex() == 0:
                self.falante.setCurrentIndex(k)

    def _ok(self):
        ev = self.id.text().strip()
        if not re.fullmatch(r"\w+", ev) or ev.endswith("_"):
            W.QMessageBox.warning(self, "Novo evento", "id só com letras, números e _ (ex.: castelo_in04_guarda).")
            return
        if os.path.exists(os.path.join(self.raiz, "dados", "eventos", ev + ".tres")):
            W.QMessageBox.warning(self, "Novo evento", "Já existe dados/eventos/%s.tres. Use \"Colocar existente\"." % ev)
            return
        falas = self.falas.toPlainText().split("\n")
        if any("—" in f for f in falas):
            W.QMessageBox.warning(self, "Novo evento", "Tem travessão (—) nas falas.")
            return
        t = self.tipo.currentIndex()
        if t == 0:
            txt = modelos.npc(ev, self.sprite.currentData(), self.falante.currentData(), falas, self.passavel.isChecked())
        elif t == 1:
            txt = modelos.passagem(ev, self.destino.currentData(), self.dx.value(), self.dy.value(), self.dir.currentIndex(),
                                   self.sprite.currentData())
        elif t == 2:
            txt = modelos.auto(ev, self.falante.currentData(), falas)
        else:
            txt = modelos.vazio(ev)
        self.ev, self.txt = ev, txt
        nome = self.no.text().strip()
        if not nome:
            resto = ev[len(self.base) + 1:] if ev.startswith(self.base + "_") else ev
            nome = "".join(x.capitalize() for x in resto.split("_")) or "Evento"
        self.nome = nome
        self.accept()


# ---------------------------------------------------------------- a aba
class Aba(W.QWidget):
    def __init__(self, raiz):
        super().__init__()
        self.raiz = raiz
        self.mapa = None          # MapaTscn
        self.mapa_res = ""
        self.sujo = False
        self.chegadas_mexidas = {}   # ev -> mtime quando carregou
        self.marcadores = []
        self._sincronizando = False
        lay = W.QVBoxLayout(self)
        lay.setContentsMargins(6, 6, 6, 6)
        # barra
        h = W.QHBoxLayout()
        self.combo = W.QComboBox()
        self.combo.setMinimumWidth(200)
        self.combo.currentIndexChanged.connect(self._trocar)
        h.addWidget(W.QLabel("mapa"))
        h.addWidget(self.combo)
        self.b_salvar = W.QPushButton("Salvar")
        self.b_salvar.clicked.connect(self.salvar)
        h.addWidget(self.b_salvar)
        b = W.QPushButton("Recarregar")
        b.clicked.connect(lambda: self.recarregar(True))
        h.addWidget(b)
        h.addSpacing(12)
        b = W.QPushButton("Novo evento...")
        b.clicked.connect(self.novo)
        h.addWidget(b)
        b = W.QPushButton("Colocar existente...")
        b.clicked.connect(self.colocar)
        h.addWidget(b)
        h.addSpacing(12)
        h.addWidget(W.QLabel("grade"))
        self.grade = W.QComboBox()
        self.grade.addItems(["0", "4", "8", "16", "32"])
        self.grade.setCurrentText("16")
        self.grade.currentTextChanged.connect(self._grade)
        h.addWidget(self.grade)
        self.cb_camadas = W.QCheckBox("outras camadas")
        self.cb_camadas.setChecked(True)
        self.cb_camadas.toggled.connect(self._camadas)
        h.addWidget(self.cb_camadas)
        self.cb_chegadas = W.QCheckBox("chegadas")
        self.cb_chegadas.setChecked(True)
        self.cb_chegadas.toggled.connect(self._mostrar_chegadas)
        h.addWidget(self.cb_chegadas)
        b = W.QPushButton("Ajustar")
        b.clicked.connect(self.ajustar)
        h.addWidget(b)
        h.addStretch(1)
        lay.addLayout(h)
        aviso = W.QLabel(AVISO, wordWrap=True)
        aviso.setStyleSheet("color:#c9a227")
        lay.addWidget(aviso)
        # vista + painel
        split = W.QSplitter()
        self.cena = W.QGraphicsScene()
        self.cena.selectionChanged.connect(self._selecao)
        self.vista = Vista(self.cena)
        self.vista.teclas.connect(self._tecla)
        split.addWidget(self.vista)
        painel = W.QWidget()
        pv = W.QVBoxLayout(painel)
        pv.setContentsMargins(4, 0, 0, 0)
        self.p_titulo = W.QLabel("(nada selecionado)")
        f = self.p_titulo.font()
        f.setBold(True)
        self.p_titulo.setFont(f)
        self.p_titulo.setWordWrap(True)
        pv.addWidget(self.p_titulo)
        form = W.QFormLayout()
        self.p_nome = W.QLineEdit()
        self.p_nome.editingFinished.connect(self._renomear)
        form.addRow("nó", self.p_nome)
        self.p_x, self.p_y = W.QSpinBox(), W.QSpinBox()
        for s in (self.p_x, self.p_y):
            s.setRange(-10000, 100000)
            s.valueChanged.connect(self._xy_mudou)
        form.addRow("x", self.p_x)
        form.addRow("y", self.p_y)
        self.p_dir = W.QComboBox()
        self.p_dir.addItems(DIRECOES)
        self.p_dir.currentIndexChanged.connect(self._dir_mudou)
        form.addRow("olhando para", self.p_dir)
        pv.addLayout(form)
        hb = W.QHBoxLayout()
        self.b_abrir = W.QPushButton("Abrir na aba Eventos")
        self.b_abrir.clicked.connect(self._abrir)
        hb.addWidget(self.b_abrir)
        self.b_ir = W.QPushButton("Ir ao destino")
        self.b_ir.clicked.connect(self._ir_destino)
        hb.addWidget(self.b_ir)
        pv.addLayout(hb)
        hb = W.QHBoxLayout()
        self.b_ligar = W.QPushButton("Ligar evento ao nó...")
        self.b_ligar.clicked.connect(self._ligar)
        hb.addWidget(self.b_ligar)
        self.b_tirar = W.QPushButton("Tirar do mapa")
        self.b_tirar.clicked.connect(self._tirar)
        hb.addWidget(self.b_tirar)
        pv.addLayout(hb)
        self.p_info = W.QPlainTextEdit(readOnly=True)
        pv.addWidget(self.p_info, 1)
        self.lista = W.QListWidget()
        self.lista.itemClicked.connect(self._lista_clicada)
        pv.addWidget(W.QLabel("no mapa:"))
        pv.addWidget(self.lista, 1)
        split.addWidget(painel)
        split.setSizes([1000, 340])
        lay.addWidget(split, 1)
        self.status = W.QLabel()
        lay.addWidget(self.status)
        self._painel(None)
        self.recarregar(False)

    # ------------------------------------------------------------ carregar
    def recarregar(self, novo=True):
        if novo and not self._pode_descartar():
            return
        self.I = ind.indice(self.raiz, novo=novo)
        atual = self.mapa_res or (self.combo.currentData() if self.combo.count() else None)
        self.combo.blockSignals(True)
        self.combo.clear()
        for m in sorted(self.I.mapas):
            self.combo.addItem(ind.stem(m).replace("mapa_", ""), m)
        self.combo.blockSignals(False)
        k = self.combo.findData(atual) if atual else -1
        self.combo.setCurrentIndex(max(k, 0))
        self._carregar(self.combo.currentData(), force=True)

    def _pode_descartar(self):
        if not self.sujo:
            return True
        r = W.QMessageBox.question(self, TITULO, "Há mudanças não salvas neste mapa. Descartar?",
                                   W.QMessageBox.Discard | W.QMessageBox.Cancel)
        return r == W.QMessageBox.Discard

    def _trocar(self, _k):
        m = self.combo.currentData()
        if m == self.mapa_res:
            return
        if not self._pode_descartar():
            self.combo.blockSignals(True)
            self.combo.setCurrentIndex(self.combo.findData(self.mapa_res))
            self.combo.blockSignals(False)
            return
        self._carregar(m)

    def _carregar(self, m, force=False, selecionar=None):
        if not m:
            return
        self.mapa_res = m
        self.mapa = mapa_tscn.MapaTscn.load(_res_para_arq(self.raiz, m))
        self.sujo = False
        self.chegadas_mexidas = {}
        self.cena.clear()
        self.marcadores = []
        self.camadas = []
        larg = 0
        for s in self.mapa.sprites():
            pm = QtGui.QPixmap(_res_para_arq(self.raiz, s["textura"]))
            if pm.isNull():
                continue
            it = self.cena.addPixmap(pm)
            it.setTransform(QtGui.QTransform.fromScale(*s["escala"]))
            x, y = s["pos"]
            if s["centered"]:
                x -= pm.width() * s["escala"][0] / 2
                y -= pm.height() * s["escala"][1] / 2
            it.setPos(x, y)
            principal = abs(s["scroll"] - 1.0) < 1e-6
            it.setOpacity(1.0 if principal else 0.35)
            it.setZValue(-10 + s["z"] * 0.01 + (0 if principal else 1))
            it.setToolTip("%s (%s, scroll %.2f)" % (ind.stem(s["textura"]), s["camada"], s["scroll"]))
            if not principal:
                self.camadas.append(it)
            larg = max(larg, x + pm.width() * s["escala"][0])
        self._camadas(self.cb_camadas.isChecked())
        # eventos do mapa
        for n in self.mapa.eventos():
            ev = ind.stem(n["evento"]) if n["evento"] else ""
            tipo, pix = self._tipo_evento(ev, n)
            mk = Marcador(tipo, n["nome"], pix)
            mk.dados = {"no": n["nome"], "evento_id": ev, "res": n["evento"]}
            mk.setPos(*n["pos"])
            self._add(mk)
        # chegadas: teleportes de qualquer evento que trazem para cá
        for d in self.I.cmds:
            if d["cl"] != "CmdTeleportar":
                continue
            if self.I.resolver_mapa(str(d["res"].get("mapa", "") or "")) != m:
                continue
            pos = d["res"].get("posicao")
            if not (isinstance(pos, self.I.tres.Call) and len(pos.args) >= 2):
                continue
            dr = d["res"].get("direcao") or 0
            mk = Marcador("chegada", "← " + d["ev"], direcao=int(dr))
            mk.dados = {"evento_id": d["ev"], "pag": d["pag"], "cmd": d["i"], "d": d}
            mk.setPos(float(pos.args[0]), float(pos.args[1]))
            self._add(mk)
        self._mostrar_chegadas(self.cb_chegadas.isChecked())
        self._grade(self.grade.currentText())
        r = self.cena.itemsBoundingRect().adjusted(-200, -200, 200, 200)
        self.cena.setSceneRect(r)
        self._lista()
        self._atualizar_status()
        if force:
            QtCore.QTimer.singleShot(0, self.ajustar)
        if selecionar:
            for mk in self.marcadores:
                if mk.nome == selecionar or mk.dados.get("no") == selecionar:
                    mk.setSelected(True)
                    self.vista.centerOn(mk)

    def _tipo_evento(self, ev, n):
        if "area_spawn" in n["script"]:
            return "spawn", None
        doc = self.I.docs.get(ev)
        if not doc:
            return "vazio", None
        T = self.I.tres
        pags = doc.root.get("paginas")
        pags = [p for p in (pags.itens if isinstance(pags, T.TypedArray) else []) if isinstance(p, T.Res)]
        pix = None
        for pg in pags:
            sf = pg.get("sprite_frames")
            if isinstance(sf, T.ExtRef):
                pix = pix_spriteframes(self.raiz, sf.path, pg.get("animacao") or "default")
                break
        if self.I.teleportes(ev):
            return "passagem", pix
        if any(int(pg.get("gatilho") or 0) == 2 for pg in pags):
            return "auto", pix
        if any(self.I._lista(pg, "comandos") for pg in pags):
            return "npc", pix
        return "vazio", pix

    def _add(self, mk):
        mk.movido.connect(self._movido)
        self.cena.addItem(mk)
        self.marcadores.append(mk)

    def _lista(self):
        self.lista.clear()
        for mk in sorted(self.marcadores, key=lambda m: (m.tipo == "chegada", m.x())):
            it = W.QListWidgetItem("%s   %s   (%d, %d)" % (mk.nome, mk.dados.get("evento_id", "") if mk.tipo != "chegada" else "chegada",
                                                           mk.x(), mk.y()))
            it.setForeground(QtGui.QColor(CORES.get(mk.tipo, "#888")))
            it.setData(QtCore.Qt.UserRole, mk)
            self.lista.addItem(it)

    def _lista_clicada(self, it):
        mk = it.data(QtCore.Qt.UserRole)
        self.cena.clearSelection()
        mk.setSelected(True)
        self.vista.centerOn(mk)

    # ------------------------------------------------------------ vista
    def ajustar(self):
        r = self.cena.itemsBoundingRect()
        if not r.isEmpty():
            self.vista.fitInView(r, QtCore.Qt.KeepAspectRatio)

    def _grade(self, t):
        g = int(t or 0)
        for mk in self.marcadores:
            mk.grade = g

    def _camadas(self, sim):
        for it in getattr(self, "camadas", []):
            it.setVisible(sim)

    def _mostrar_chegadas(self, sim):
        for mk in self.marcadores:
            if mk.tipo == "chegada":
                mk.setVisible(sim)

    def _atualizar_status(self):
        n = sum(1 for m in self.marcadores if m.tipo != "chegada")
        c = sum(1 for m in self.marcadores if m.tipo == "chegada")
        self.status.setText("%s · %d eventos · %d chegadas%s" % (os.path.relpath(self.mapa.caminho, self.raiz).replace("\\", "/"), n, c,
                                                               "   · NÃO SALVO" if self.sujo else ""))
        self.b_salvar.setEnabled(self.sujo)

    def _marcar_sujo(self):
        self.sujo = True
        self._atualizar_status()

    # ------------------------------------------------------------ seleção e painel
    def _sel(self):
        s = [i for i in self.cena.selectedItems() if isinstance(i, Marcador)]
        return s[0] if len(s) == 1 else None

    def _selecao(self):
        try:
            self._painel(self._sel())
        except RuntimeError:  # cena já destruída (fechando a janela)
            pass

    def _painel(self, mk):
        self._sincronizando = True
        tem = mk is not None
        for w in (self.p_x, self.p_y, self.b_abrir):
            w.setEnabled(tem)
        cheg = tem and mk.tipo == "chegada"
        self.p_nome.setEnabled(tem and not cheg)
        self.p_dir.setEnabled(cheg)
        self.b_tirar.setEnabled(tem and not cheg)
        self.b_ligar.setEnabled(tem and not cheg)
        self.b_ir.setEnabled(tem and (cheg or mk.tipo == "passagem"))
        if not tem:
            self.p_titulo.setText("(nada selecionado)  ·  clique num evento ou numa chegada")
            self.p_nome.clear()
            self.p_info.clear()
            self._sincronizando = False
            return
        self.p_x.setValue(round(mk.x()))
        self.p_y.setValue(round(mk.y()))
        ev = mk.dados.get("evento_id", "")
        linhas = []
        if cheg:
            self.p_titulo.setText("Chegada: teleporte do evento %s (pág %d, cmd %d)" % (ev, mk.dados["pag"] + 1, mk.dados["cmd"] + 1))
            self.p_nome.clear()
            self.p_dir.setCurrentIndex(mk.direcao if 0 <= mk.direcao <= 2 else 0)
            mapas = self.I.mapas_do_evento(ev)
            linhas.append("o evento está em: " + (", ".join(ind.stem(x).replace("mapa_", "") for x in mapas) or "(nenhum mapa)"))
        else:
            self.p_titulo.setText("%s  ·  evento %s  ·  %s" % (mk.dados["no"], ev or "(sem evento)", mk.tipo))
            self.p_nome.setText(mk.dados["no"])
            for dest, xy in self.I.teleportes(ev):
                linhas.append("leva para %s em %s" % (ind.stem(dest).replace("mapa_", ""), "%d, %d" % xy if xy else "?"))
        doc = self.I.docs.get(ev)
        if doc and not cheg:
            T = self.I.tres
            pags = doc.root.get("paginas")
            pags = pags.itens if isinstance(pags, T.TypedArray) else []
            for k, pg in enumerate(pags):
                if not isinstance(pg, T.Res):
                    continue
                conds = [self.I.modelo.texto_condicao(self.I.proj, c) for c in self.I._lista(pg, "condicoes")]
                gat = ["clique", "toque", "paralelo"][int(pg.get("gatilho") or 0)] if int(pg.get("gatilho") or 0) < 3 else "?"
                pas = "" if pg.get("passavel") is not False else " · sólido"
                linhas.append("")
                linhas.append("PÁG %d [%s%s] %s" % (k + 1, gat, pas, ("se " + " e ".join(conds)) if conds else "(sempre)"))
                for c in self.I._lista(pg, "comandos"):
                    linhas.append("   " + self.I.resumo(c))
        self.p_info.setPlainText("\n".join(linhas))
        self._sincronizando = False

    def _xy_mudou(self, _v):
        if self._sincronizando:
            return
        mk = self._sel()
        if mk:
            g, mk.grade = mk.grade, 0
            mk.setPos(self.p_x.value(), self.p_y.value())
            mk.grade = g

    def _dir_mudou(self, k):
        if self._sincronizando:
            return
        mk = self._sel()
        if mk and mk.tipo == "chegada":
            mk.direcao = k
            mk.update()
            self._chegada_mudou(mk)

    def _movido(self, mk):
        if mk.tipo == "chegada":
            self._chegada_mudou(mk)
        else:
            self._marcar_sujo()
        if mk is self._sel():
            self._sincronizando = True
            self.p_x.setValue(round(mk.x()))
            self.p_y.setValue(round(mk.y()))
            self._sincronizando = False

    def _chegada_mudou(self, mk):
        ev = mk.dados["evento_id"]
        if ev not in self.chegadas_mexidas:
            self.chegadas_mexidas[ev] = os.path.getmtime(self.I.arq_evento[ev])
        self._marcar_sujo()

    def _tecla(self, e):
        mk = self._sel()
        k = e.key()
        if k == QtCore.Qt.Key_Delete and mk and mk.tipo != "chegada":
            self._tirar()
            e.accept()
            return
        passos = {QtCore.Qt.Key_Left: (-1, 0), QtCore.Qt.Key_Right: (1, 0), QtCore.Qt.Key_Up: (0, -1), QtCore.Qt.Key_Down: (0, 1)}
        if k in passos and mk:
            g = int(self.grade.currentText() or 0) if e.modifiers() & QtCore.Qt.ShiftModifier else 1
            g = g or 1
            dx, dy = passos[k]
            gr, mk.grade = mk.grade, 0
            mk.setPos(mk.x() + dx * g, mk.y() + dy * g)
            mk.grade = gr
            e.accept()
            return
        e.ignore()

    # ------------------------------------------------------------ ações
    def _abrir(self):
        mk = self._sel()
        if mk and mk.dados.get("evento_id"):
            navegar.abrir_evento(mk.dados["evento_id"], mk.dados.get("pag"), mk.dados.get("cmd"))

    def _ir_destino(self):
        mk = self._sel()
        if not mk:
            return
        if mk.tipo == "chegada":
            mapas = self.I.mapas_do_evento(mk.dados["evento_id"])
            if mapas and self._pode_descartar():
                self.combo.blockSignals(True)
                self.combo.setCurrentIndex(self.combo.findData(mapas[0]))
                self.combo.blockSignals(False)
                no = next((n["nome"] for n in self.I.mapas[mapas[0]]["nos"] if n["evento"] == mk.dados["evento_id"]), None)
                self._carregar(mapas[0], selecionar=no)
            return
        tele = self.I.teleportes(mk.dados["evento_id"])
        if tele and tele[0][0] in self.I.mapas and self._pode_descartar():
            self.combo.blockSignals(True)
            self.combo.setCurrentIndex(self.combo.findData(tele[0][0]))
            self.combo.blockSignals(False)
            self._carregar(tele[0][0], selecionar="← " + mk.dados["evento_id"])

    def _renomear(self):
        mk = self._sel()
        if not mk or mk.tipo == "chegada":
            return
        novo = self.p_nome.text().strip()
        if not novo or novo == mk.dados["no"]:
            return
        if not re.fullmatch(r"[\w]+", novo) or self.mapa.no(novo):
            W.QMessageBox.warning(self, TITULO, "Nome inválido ou já usado neste mapa.")
            self.p_nome.setText(mk.dados["no"])
            return
        self.mapa.renomear(mk.dados["no"], novo)
        mk.dados["no"] = mk.nome = novo
        mk.update()
        self._marcar_sujo()
        self._lista()

    def _tirar(self):
        mk = self._sel()
        if not mk or mk.tipo == "chegada":
            return
        r = W.QMessageBox.question(self, TITULO, "Tirar o nó %s do mapa? (o arquivo do evento continua em dados/eventos)" % mk.dados["no"])
        if r != W.QMessageBox.Yes:
            return
        self.mapa.remover(mk.dados["no"])
        self.marcadores.remove(mk)
        self.cena.removeItem(mk)
        self._marcar_sujo()
        self._lista()

    def _centro(self):
        c = self.vista.mapToScene(self.vista.viewport().rect().center())
        return round(c.x()), round(c.y())

    def _escolher_evento(self, titulo):
        evs = sorted(self.I.docs)
        usados = {n["evento"] for d in self.I.mapas.values() for n in d["nos"]}
        itens = ["%s%s" % (e, "" if e in usados else "   (solto)") for e in evs]
        t, ok = W.QInputDialog.getItem(self, titulo, "evento:", itens, 0, True)
        if not ok or not t:
            return None
        e = t.split()[0]
        return e if e in self.I.docs else None

    def colocar(self):
        ev = self._escolher_evento("Colocar evento existente")
        if not ev:
            return
        nome = self.mapa.add_evento(self._nome_no(ev), _arq_para_res(self.raiz, self.I.arq_evento[ev]), *self._centro())
        self._novo_marcador(nome, ev, _arq_para_res(self.raiz, self.I.arq_evento[ev]))

    def _nome_no(self, ev):
        base = ind.stem(self.mapa_res).replace("mapa_", "")
        resto = ev[len(base) + 1:] if ev.startswith(base + "_") else ev
        return "".join(x.capitalize() for x in resto.split("_")) or "Evento"

    def _ligar(self):
        mk = self._sel()
        if not mk or mk.tipo == "chegada":
            return
        ev = self._escolher_evento("Ligar evento ao nó %s" % mk.dados["no"])
        if not ev:
            return
        res = _arq_para_res(self.raiz, self.I.arq_evento[ev])
        self.mapa.ligar_evento(mk.dados["no"], res)
        mk.dados.update({"evento_id": ev, "res": res})
        mk.tipo, mk.pix = self._tipo_evento(ev, {"script": mapa_tscn.SCRIPT_EVENTO})
        mk.prepareGeometryChange()
        mk.update()
        self._marcar_sujo()
        self._lista()
        self._painel(mk)

    def _novo_marcador(self, nome, ev, res):
        tipo, pix = self._tipo_evento(ev, {"script": mapa_tscn.SCRIPT_EVENTO})
        mk = Marcador(tipo, nome, pix)
        mk.dados = {"no": nome, "evento_id": ev, "res": res}
        mk.grade = int(self.grade.currentText() or 0)
        mk.setPos(*self._centro())
        self._add(mk)
        self.cena.clearSelection()
        mk.setSelected(True)
        self._marcar_sujo()
        self._lista()

    def novo(self):
        dlg = DialogoNovo(self, self.raiz, self.I, self.mapa_res, self._centro())
        if dlg.exec() != W.QDialog.Accepted:
            return
        p = os.path.join(self.raiz, "dados", "eventos", dlg.ev + ".tres")
        with open(p, "w", encoding="utf-8", newline="\n") as f:
            f.write(dlg.txt)
        # põe o evento novo no índice sem reler tudo
        try:
            T = self.I.tres
            doc = T.TresDoc.load(p)
            self.I.docs[dlg.ev], self.I.arq_evento[dlg.ev] = doc, p
            self.I.ids[dlg.ev] = dlg.ev
            pags = doc.root.get("paginas")
            for k, pg in enumerate(pags.itens if isinstance(pags, T.TypedArray) else []):
                for i, c in enumerate(self.I._lista(pg, "comandos")):
                    cl = self.I.proj.classe_de(c)
                    self.I.cmds.append({"ev": dlg.ev, "pag": k, "i": i, "cl": cl.nome if cl else "?", "res": c, "arq": p})
        except Exception as e:  # noqa: BLE001
            W.QMessageBox.warning(self, TITULO, "O evento foi criado, mas não deu para ler de volta: %s" % e)
        res = _arq_para_res(self.raiz, p)
        nome = self.mapa.add_evento(dlg.nome, res, *self._centro())
        self._novo_marcador(nome, dlg.ev, res)
        self.status.setText(self.status.text() + "   · criado dados/eventos/%s.tres (o mapa só muda ao Salvar)" % dlg.ev)

    # ------------------------------------------------------------ salvar
    def salvar(self):
        if not self.mapa:
            return
        conflitos = []
        if self.mapa.mudou_fora():
            conflitos.append(os.path.relpath(self.mapa.caminho, self.raiz))
        for ev, mt in self.chegadas_mexidas.items():
            if abs(os.path.getmtime(self.I.arq_evento[ev]) - mt) > 1e-3:
                conflitos.append(os.path.relpath(self.I.arq_evento[ev], self.raiz))
        if conflitos:
            r = W.QMessageBox.warning(self, TITULO, "Mudou fora daqui (o Godot salvou?):\n  " + "\n  ".join(conflitos)
                                      + "\n\nSobrescrever com o que está aqui?\n(Não = recarregar e perder as mudanças daqui)",
                                      W.QMessageBox.Yes | W.QMessageBox.No | W.QMessageBox.Cancel)
            if r == W.QMessageBox.Cancel:
                return
            if r == W.QMessageBox.No:
                self.sujo = False
                self.recarregar(True)
                return
        # posições dos nós
        for mk in self.marcadores:
            if mk.tipo != "chegada":
                b = self.mapa.no(mk.dados["no"])
                if b:
                    x0, y0 = self.mapa._vec(b.props().get("position"))
                    if abs(x0 - mk.x()) > 1e-3 or abs(y0 - mk.y()) > 1e-3:
                        self.mapa.mover(mk.dados["no"], mk.x(), mk.y())
        self.mapa.save()
        # chegadas
        T = self.I.tres
        salvos = set()
        for mk in self.marcadores:
            if mk.tipo == "chegada" and mk.dados["evento_id"] in self.chegadas_mexidas:
                c = mk.dados["d"]["res"]
                c.props["posicao"] = T.Call("Vector2", [T.GInt(round(mk.x())), T.GInt(round(mk.y()))])
                if mk.direcao:
                    c.props["direcao"] = T.GInt(mk.direcao)
                else:
                    c.props.pop("direcao", None)
                salvos.add(mk.dados["evento_id"])
        for ev in salvos:
            self.I.docs[ev].save(self.I.arq_evento[ev])
        self.sujo = False
        self.chegadas_mexidas = {}
        self._atualizar_status()
        self.status.setText(self.status.text() + "   · salvo" + (" (+ %s)" % ", ".join(sorted(salvos)) if salvos else ""))
        # o índice das outras abas fica velho: relê na próxima vez que pedirem
        ind._cache.pop(self.raiz, None)
        self.I = ind.indice(self.raiz, novo=True)


def criar(raiz):
    return Aba(raiz)
