# mapa_tscn.py - lê e grava um mapa (.tscn) mexendo só no texto dos nós que mudaram.
# O resto do arquivo fica byte a byte igual. Usado pela aba Editor de mapa.
#   MapaTscn.load(caminho)       blocos do arquivo, ext_resources, nós
#   .eventos()                   nós filhos de "Eventos" com evento = ExtResource(...)
#   .sprites()                   Sprite2D do fundo (textura, posição, escala, scroll do Parallax2D pai)
#   .mover(nome, x, y)           troca a linha position do nó
#   .add_evento(nome, res, x, y) cria ext_resource (se preciso) e o nó
#   .remover(nome)               tira o nó (o .tres do evento continua existindo)
#   .renomear(nome, novo)
#   .mudou_fora()                True se o arquivo mudou no disco depois do load (Godot salvou?)
#   .save()
import os
import re

SCRIPT_EVENTO = "res://src/cena/evento_base.gd"


def num(v):
    v = float(v)
    return str(int(v)) if v == int(v) else ("%.3f" % v).rstrip("0").rstrip(".")


class Bloco:
    def __init__(self, txt):
        self.txt = txt

    @property
    def cab(self):
        return self.txt.split("\n", 1)[0]

    def attr(self, k):
        m = re.search(r'\b%s="([^"]*)"' % k, self.cab)
        return m.group(1) if m else None

    def props(self):
        return dict(re.findall(r"^(\w[\w/]*) = (.+)$", self.txt, re.M))

    def set_prop(self, k, v, depois=None):
        linhas = self.txt.split("\n")
        for i, l in enumerate(linhas):
            if l.startswith(k + " = "):
                linhas[i] = "%s = %s" % (k, v)
                self.txt = "\n".join(linhas)
                return
        # não tinha: põe depois de `depois` (ou logo após o cabeçalho)
        pos = 1
        if depois:
            for i, l in enumerate(linhas):
                if l.startswith(depois + " = "):
                    pos = i + 1
        linhas.insert(pos, "%s = %s" % (k, v))
        self.txt = "\n".join(linhas)


class MapaTscn:
    def __init__(self):
        self.caminho, self.blocos, self.mtime = "", [], 0

    @classmethod
    def load(cls, caminho):
        m = cls()
        m.caminho = caminho
        with open(caminho, encoding="utf-8") as f:
            txt = f.read()
        m.crlf = "\r\n" in txt
        txt = txt.replace("\r\n", "\n")
        m.blocos = [Bloco(t) for t in re.split(r"\n(?=\[)", txt)]
        m.mtime = os.path.getmtime(caminho)
        return m

    def texto(self):
        t = "\n".join(b.txt for b in self.blocos)
        return t.replace("\n", "\r\n") if self.crlf else t

    def mudou_fora(self):
        try:
            return abs(os.path.getmtime(self.caminho) - self.mtime) > 1e-3
        except OSError:
            return True

    def save(self):
        tmp = self.caminho + ".tmp_editor"
        with open(tmp, "w", encoding="utf-8", newline="") as f:
            f.write(self.texto())
        os.replace(tmp, self.caminho)
        self.mtime = os.path.getmtime(self.caminho)

    # ------------------------------------------------------------ leitura
    def ext(self):
        """id -> (tipo, path)"""
        out = {}
        for b in self.blocos:
            if b.cab.startswith("[ext_resource"):
                out[b.attr("id")] = (b.attr("type"), b.attr("path"))
        return out

    def nos(self):
        return [b for b in self.blocos if b.cab.startswith("[node ")]

    def no(self, nome, parent="Eventos"):
        for b in self.nos():
            if b.attr("name") == nome and b.attr("parent") == parent:
                return b
        return None

    @staticmethod
    def _id_ext(v):
        m = re.match(r'ExtResource\("([^"]+)"\)', v or "")
        return m.group(1) if m else None

    @staticmethod
    def _vec(v, padrao=(0.0, 0.0)):
        m = re.match(r"Vector2\(([-\d.e]+), ([-\d.e]+)\)", v or "")
        return (float(m.group(1)), float(m.group(2))) if m else padrao

    def eventos(self):
        """[{nome, evento (res://), pos, script}] dos nós em Eventos (com ou sem evento)."""
        ext = self.ext()
        out = []
        for b in self.nos():
            if b.attr("parent") != "Eventos":
                continue
            p = b.props()
            ev = ext.get(self._id_ext(p.get("evento")), (None, ""))[1]
            scr = ext.get(self._id_ext(p.get("script")), (None, ""))[1]
            out.append({"nome": b.attr("name"), "evento": ev, "pos": self._vec(p.get("position")), "script": scr,
                        "props": p})
        return out

    def sprites(self):
        """[{textura, pos, escala, centered, scroll, z}] dos Sprite2D (camadas de fundo/frente)."""
        ext = self.ext()
        scroll = {}
        for b in self.nos():
            if b.attr("type") == "Parallax2D":
                scroll[b.attr("name")] = self._vec(b.props().get("scroll_scale"), (1.0, 1.0))[0]
        out = []
        for b in self.nos():
            if b.attr("type") != "Sprite2D":
                continue
            p = b.props()
            tex = ext.get(self._id_ext(p.get("texture")), (None, ""))[1]
            if not tex:
                continue
            pai = (b.attr("parent") or ".").split("/")[0]
            out.append({"textura": tex, "pos": self._vec(p.get("position")), "escala": self._vec(p.get("scale"), (1.0, 1.0)),
                        "centered": p.get("centered", "true") != "false", "scroll": scroll.get(pai, 1.0),
                        "z": int(p.get("z_index", "0")), "camada": pai})
        return out

    # ------------------------------------------------------------ escrita
    def mover(self, nome, x, y):
        b = self.no(nome)
        if b:
            b.set_prop("position", "Vector2(%s, %s)" % (num(x), num(y)), depois="z_index")

    def renomear(self, nome, novo):
        b = self.no(nome)
        if b:
            b.txt = b.txt.replace('name="%s"' % nome, 'name="%s"' % novo, 1)

    def remover(self, nome):
        b = self.no(nome)
        if b:
            self.blocos.remove(b)
            # tira linha em branco dupla que sobrar no fim
            if self.blocos and not self.blocos[-1].txt.endswith("\n"):
                self.blocos[-1].txt += "\n"

    def nome_livre(self, base):
        nomes = {b.attr("name") for b in self.nos() if b.attr("parent") == "Eventos"}
        if base not in nomes:
            return base
        k = 2
        while "%s%d" % (base, k) in nomes:
            k += 1
        return "%s%d" % (base, k)

    def garantir_ext(self, tipo, path):
        for i, (t, p) in self.ext().items():
            if p == path:
                return i
        usados = set(self.ext())
        base = "ev_" + os.path.splitext(os.path.basename(path))[0] if tipo == "Resource" else "x_" + os.path.splitext(os.path.basename(path))[0]
        i, k = base, 2
        while i in usados:
            i, k = "%s_%d" % (base, k), k + 1
        novo = Bloco('[ext_resource type="%s" path="%s" id="%s"]' % (tipo, path, i))
        # depois do último ext_resource
        ult = max((k for k, b in enumerate(self.blocos) if b.cab.startswith("[ext_resource")), default=0)
        b = self.blocos[ult]
        # cada linha [ext_resource] é um bloco; a última carrega o "\n" da linha em branco
        if b.txt.endswith("\n"):
            b.txt = b.txt[:-1]
            novo.txt += "\n"
        self.blocos.insert(ult + 1, novo)
        self._load_steps()
        return i

    def _load_steps(self):
        b = self.blocos[0]
        m = re.search(r"load_steps=(\d+)", b.cab)
        if m:
            n = len(self.ext()) + sum(1 for x in self.blocos if x.cab.startswith("[sub_resource")) + 1
            b.txt = b.txt.replace(m.group(0), "load_steps=%d" % n, 1)

    def add_evento(self, nome, res_evento, x, y):
        scr = self.garantir_ext("Script", SCRIPT_EVENTO)
        ev = self.garantir_ext("Resource", res_evento)
        nome = self.nome_livre(nome)
        if not self.blocos[-1].txt.endswith("\n"):
            self.blocos[-1].txt += "\n"
        self.blocos.append(Bloco('[node name="%s" type="CharacterBody2D" parent="Eventos"]\nz_index = 3\nposition = Vector2(%s, %s)\n'
                                 'script = ExtResource("%s")\nevento = ExtResource("%s")\n' % (nome, num(x), num(y), scr, ev)))
        return nome

    def ligar_evento(self, nome, res_evento):
        """Põe/troca o evento de um nó que já existe (ex.: Guarda1 sem evento)."""
        b = self.no(nome)
        if not b:
            return
        scr = self.garantir_ext("Script", SCRIPT_EVENTO)
        ev = self.garantir_ext("Resource", res_evento)
        b = self.no(nome)
        if "script" not in b.props():
            b.set_prop("script", 'ExtResource("%s")' % scr, depois="position")
        b.set_prop("evento", 'ExtResource("%s")' % ev, depois="script")
