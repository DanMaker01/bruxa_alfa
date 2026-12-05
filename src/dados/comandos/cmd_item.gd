# Adiciona ou remove um item do inventário, ou esvazia o inventário (LIMPAR).
class_name CmdItem
extends Comando

enum Acao { ADICIONAR, REMOVER, LIMPAR }

@export var acao: Acao = Acao.ADICIONAR
@export var item: ItemData
@export var quantidade: int = 1
## Sem item: usa o NOME (ex.: "Poção do Retorno*"; * = começa com). Serve para poções feitas,
## que têm id gerado. Remover tira das primeiras que baterem.
@export var nome_item: String = ""

func to_dict() -> Dictionary:
	if acao == Acao.LIMPAR:
		return {"nome": "limpar_inventario", "args": []}
	var nome_cmd = "adicionar_item" if acao == Acao.ADICIONAR else "remover_item"
	return {"nome": nome_cmd, "args": [item.id if item else "", quantidade]}

func executar(interp, ev) -> int:
	var gt = interp.game_temp
	if gt and acao == Acao.LIMPAR:
		gt.clear_inventory()
		return AVANCAR
	if gt and item == null and nome_item != "" and acao == Acao.REMOVER:
		_remover_por_nome(interp, gt)
		return AVANCAR
	if not gt or item == null:
		interp.falhar(ev, self, "sem item")
		return AVANCAR
	if acao == Acao.ADICIONAR:
		gt.add_item(item.id, quantidade)
		Vibrar.leve()   # pegou item
		interp.item_added.emit(item.id, quantidade)
	else:
		gt.remove_item(item.id, quantidade)
		interp.item_removed.emit(item.id, quantidade)
	return AVANCAR

func _remover_por_nome(interp, gt) -> void:
	var prefixo := nome_item.ends_with("*")
	var nome := nome_item.trim_suffix("*")
	var db = interp.database
	var falta := quantidade
	for id in gt.get_inventory().keys():
		if falta <= 0:
			break
		var it: ItemData = db.get_item(id) if db else null
		if it == null or not (it.get_nome().begins_with(nome) if prefixo else it.get_nome() == nome):
			continue
		var tirar: int = mini(falta, int(gt.get_item_quantity(id)))
		gt.remove_item(id, tirar)
		interp.item_removed.emit(id, tirar)
		falta -= tirar
