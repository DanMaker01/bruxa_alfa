# item_data.gd
# Um item do jogo (ingrediente, poção...). Um arquivo .tres por item em res://dados/itens/.
class_name ItemData
extends Resource

## Folga padrão dos limites: a queda do aproveitamento vai de x0 até (1 ± h)·x0.
const H_PADRAO: float = 0.25

## Identificador usado no inventário e nos comandos (ex.: "cogumelo_brilhante").
@export var id: String = ""
## Nome mostrado ao jogador.
@export var nome: String = ""
@export_multiline var descricao: String = ""
@export var icone: Texture2D

@export_group("Poção")
## Matriz 6x6 homogênea que o ingrediente aplica na personalidade p = (O, C, E, A, N, 1):
## p' = A·p. O bloco 5x5 de cima mistura os traços; a 6ª coluna (linhas O..N) é o empurrão b
## (soma fixa em cada traço); a 6ª linha fica (0, 0, 0, 0, 0, 1) (diferente disso = projetiva:
## o resultado é dividido pela 6ª coordenada). Matrizes 5x5 antigas valem como b = 0.
# Passo de 0.00001 (5 casas) no Inspector (o padrão do Godot arredonda para 0.001).
# Hint: "32:3/1:..." = TYPE_PACKED_FLOAT32_ARRAY(32) de TYPE_FLOAT(3) com PROPERTY_HINT_RANGE(1).
# (precisa ser string literal: a anotação não aceita "%" nem concatenação)
# Obs.: float32 guarda ~7 dígitos, então 5 casas valem para |valor| < 10.
@export_custom(PROPERTY_HINT_TYPE_STRING, "32:3/1:-10,10,0.00001,or_less,or_greater")
var A: Array[PackedFloat32Array] = [
	PackedFloat32Array([1, 0, 0, 0, 0, 0]),
	PackedFloat32Array([0, 1, 0, 0, 0, 0]),
	PackedFloat32Array([0, 0, 1, 0, 0, 0]),
	PackedFloat32Array([0, 0, 0, 1, 0, 0]),
	PackedFloat32Array([0, 0, 0, 0, 1, 0]),
	PackedFloat32Array([0, 0, 0, 0, 0, 1]),
]

@export_subgroup("Cozimento (Q = ∫T dt)")
## a_Q = exp(−½·((Q − m)/s)²), com s_menos antes do pico e s_mais depois.
## Q ideal (pico da curva, aproveitamento 1). 0 = sem exigência de cozimento.
@export_range(0, 20000, 10, "or_greater") var m: float = 0.0
## Largura da curva ANTES do pico (cozimento de menos / cru).
@export_range(0, 20000, 10, "or_greater") var s_menos: float = 1000.0
## Largura da curva DEPOIS do pico (cozimento de mais / passou do ponto).
@export_range(0, 20000, 10, "or_greater") var s_mais: float = 1000.0

@export_subgroup("Temperatura (°C)")
## Temperatura mínima. 0 = sem limite.
@export_range(0, 300, 0.5, "or_greater") var T_min: float = 0.0
## kmin: folga da queda abaixo de T_min: 0.99 em T_min, 0.01 em (1−k)·T_min (0 = corte duro).
@export_range(0, 1, 0.01, "or_greater") var k_min: float = H_PADRAO
## Temperatura máxima. 0 = sem limite.
@export_range(0, 300, 0.5, "or_greater") var T_max: float = 0.0
## kmax: folga da queda acima de T_max: 0.99 em T_max, 0.01 em (1+k)·T_max (0 = corte duro).
@export_range(0, 1, 0.01, "or_greater") var k_max: float = H_PADRAO

@export_subgroup("Tempo no caldeirão (s)")
## Tempo mínimo. 0 = sem limite.
@export_range(0, 300, 0.5, "or_greater") var t_min: float = 0.0
## hmin: folga da queda abaixo de t_min: 0.99 em t_min, 0.01 em (1−h)·t_min (0 = corte duro).
@export_range(0, 1, 0.01, "or_greater") var h_min: float = H_PADRAO
## Tempo máximo. 0 = sem limite.
@export_range(0, 300, 0.5, "or_greater") var t_max: float = 0.0
## hmax: folga da queda acima de t_max: 0.99 em t_max, 0.01 em (1+h)·t_max (0 = corte duro).
@export_range(0, 1, 0.01, "or_greater") var h_max: float = H_PADRAO


@export_group("Comércio")
## Valor cheio do item (em ouro) para um mercador que não tem nenhum.
@export_range(0, 1000, 0.5, "or_greater") var valor_base: float = 10.0
## Quanto existe do item "no mundo": raridade = qtd_base / (qtd_base + qtd do mercador).
## Valor para o mercador = valor_base · raridade (quanto mais ele tem, mais barato).
@export_range(0.1, 100, 0.1, "or_greater") var qtd_base: float = 5.0

@export_group("Efeito")
## Todo item pode ser usado na bruxa pelo inventário (aplica A, gasta 1).
## Comandos executados depois disso (vazio = só a matriz). Ex.: teleporte para casa.
## Poções feitas no caldeirão herdam o efeito da poção do catálogo com o mesmo nome.
@export var efeito: Array[Comando] = []


func get_nome() -> String:
	return nome if nome != "" else id
