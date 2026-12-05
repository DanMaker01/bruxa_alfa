# Pega um item de uma área de spawn sem a bruxa encostar nele (ex.: o menino da cela passa
# pela grade). A cópia some e renasce depois do cooldown, como numa coleta normal.
# A variável recebe 1 se havia um no mapa e 0 se não tinha nenhum ainda (use com if).
# Não dá o item: ponha um comando Item logo depois, dentro do if.
class_name CmdColherSpawn
extends Comando

## Nome do nó da área de spawn no mapa (filho de Eventos), ex.: "SpawnPalido".
@export var area: String = ""
## Variável que recebe 1 (pegou) ou 0 (não tinha).
@export var variavel: String = "colheu"

func to_dict() -> Dictionary:
	return {"nome": "colher_spawn", "args": [area, variavel]}

func executar(interp, ev) -> int:
	var gt = interp.game_temp
	var no = _achar(interp.get_node_or_null("/root/Main/Mundo"))
	var pegou := 0.0
	if no == null:
		interp.falhar(ev, self, "área de spawn '%s' não encontrada no mapa" % area)
	elif no.colher():
		pegou = 1.0
	if gt:
		var antigo = gt.get_var(variavel)
		gt.set_var(variavel, pegou)
		interp.variable_changed.emit(variavel, antigo, pegou)
	return AVANCAR

func _achar(n: Node):
	if n == null:
		return null
	if n.name == area and n.has_method("colher"):
		return n
	for c in n.get_children():
		var r = _achar(c)
		if r:
			return r
	return null
