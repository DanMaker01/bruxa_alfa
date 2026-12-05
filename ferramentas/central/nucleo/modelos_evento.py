# modelos_evento.py - texto de .tres de eventos novos a partir de modelos (aba Editor de mapa).
#   npc(id, sprite, falante, falas, passavel)  uma página: clique mostra as falas
#   passagem(id, mapa, x, y, direcao, sprite)  porta: anima, som, fade, teleporta, fade in
#   auto(id, falante, falas)                   paralelo, roda uma vez ao entrar (variável self A)
#   vazio(id)                                  uma página sem nada (para preencher na aba Eventos)
# Os ext_resource vão só com path (o Godot põe o uid quando salvar).
S = "res://src/dados/"


def _q(s):
    return '"%s"' % str(s).replace("\\", "\\\\").replace('"', '\\"')


class _Doc:
    def __init__(self):
        self.ext, self.subs = [], []

    def e(self, tipo, path):
        for i, (t, p) in enumerate(self.ext):
            if p == path:
                return "E%d" % i
        self.ext.append((tipo, path))
        return "E%d" % (len(self.ext) - 1)

    def s(self, script, **props):
        sid = "N_%d" % (len(self.subs) + 1)
        self.subs.append((sid, self.e("Script", script), props))
        return sid

    def texto(self, ev_id, paginas):
        out = ['[gd_resource type="Resource" script_class="EventoData" format=3]', ""]
        evd = self.e("Script", S + "evento_data.gd")
        pag = self.e("Script", S + "pagina_data.gd")
        out += ['[ext_resource type="%s" path="%s" id="%s"]' % (t, p, "E%d" % i) for i, (t, p) in enumerate(self.ext)]
        out.append("")
        for sid, scr, props in self.subs:
            out.append('[sub_resource type="Resource" id="%s"]' % sid)
            out.append('script = ExtResource("%s")' % scr)
            out += ["%s = %s" % (k, v) for k, v in props.items()]
            out.append("")
        out += ["[resource]", 'script = ExtResource("%s")' % evd, "id = %s" % _q(ev_id),
                'paginas = Array[ExtResource("%s")]([%s])' % (pag, ", ".join('SubResource("%s")' % p for p in paginas)), ""]
        return "\n".join(out)

    def lista(self, base, sids):
        return 'Array[ExtResource("%s")]([%s])' % (self.e("Script", S + base), ", ".join('SubResource("%s")' % x for x in sids))

    def pagina(self, cmds=(), conds=(), **props):
        d = {}
        if conds:
            d["condicoes"] = self.lista("condicao.gd", conds)
        d.update(props)
        if cmds:
            d["comandos"] = self.lista("comandos/comando.gd", cmds)
        return self.s(S + "pagina_data.gd", **d)

    def msgs(self, falante, falas, face=""):
        out = []
        for t in [f for f in falas if f.strip()]:
            p = {}
            if falante:
                p["personagem"] = 'ExtResource("%s")' % self.e("Resource", falante)
            if face:
                p["face"] = _q(face)
            p["texto"] = _q(t.strip())
            out.append(self.s(S + "comandos/cmd_mostrar_msg.gd", **p))
        return out


def npc(ev_id, sprite, falante, falas, passavel=False):
    d = _Doc()
    cmds = d.msgs(falante, falas)
    p = {}
    if not passavel:
        p["passavel"] = "false"
    if sprite:
        p["sprite_frames"] = 'ExtResource("%s")' % d.e("SpriteFrames", sprite)
    pg = d.pagina(cmds, **p)
    return d.texto(ev_id, [pg])


def passagem(ev_id, mapa, x, y, direcao=0, sprite="res://animacoes/porta.tres", som=True):
    d = _Doc()
    c = S + "comandos/"
    cmds = []
    if sprite:
        cmds.append(d.s(c + "cmd_evento_animacao.gd", evento=_q(ev_id), animacao='"aberta"'))
    if som:
        cmds.append(d.s(c + "cmd_som.gd", arquivo='"res://audio/se/porta_abre.mp3"'))
    if sprite or som:
        cmds.append(d.s(c + "cmd_esperar.gd", segundos="0.25"))
    cmds.append(d.s(c + "cmd_fade.gd", tempo="0.2"))
    tp = {"mapa": _q(mapa), "posicao": "Vector2(%d, %d)" % (round(x), round(y))}
    if direcao:
        tp["direcao"] = str(int(direcao))
    cmds.append(d.s(c + "cmd_teleportar.gd", **tp))
    cmds.append(d.s(c + "cmd_esperar.gd", segundos="0.2"))
    cmds.append(d.s(c + "cmd_fade.gd", tipo="1", tempo="0.5"))
    p = {}
    if sprite:
        p["sprite_frames"] = 'ExtResource("%s")' % d.e("SpriteFrames", sprite)
        p["animacao"] = '"parado"'
    pg = d.pagina(cmds, **p)
    return d.texto(ev_id, [pg])


def auto(ev_id, falante, falas, face="pensando"):
    """Ao entrar no mapa: trava a bruxa, espera, falas, marca self A = 1, destrava. Só uma vez."""
    d = _Doc()
    c = S + "comandos/"
    vazio = d.pagina()
    cmds = [d.s(c + "cmd_player.gd"), d.s(c + "cmd_esperar.gd", segundos="0.6")]
    cmds += d.msgs(falante, falas, face)
    cmds += [d.s(c + "cmd_variavel.gd", escopo="1", valor="1.0"), d.s(c + "cmd_player.gd", acao="1")]
    roda = d.pagina(cmds, gatilho="2")
    feito_c = d.s(S + "condicao.gd", tipo="6", valor="1.0")
    feito = d.pagina(conds=[feito_c])
    return d.texto(ev_id, [vazio, roda, feito])


def vazio(ev_id):
    d = _Doc()
    return d.texto(ev_id, [d.pagina()])
