# Jogo da Bruxa

![1793375384971](image/readme/1793375384971.png)

![1793377160839](image/readme/1793377160839.png)

![1793375398241](image/readme/1793375398241.png)

MAPA: https://miro.com/app/board/uXjVHHRQsyM=/

# Coisas a fazer

```
  ==============================
||		LEGENDA:	||
||	[ ] A fazer		||
||	[.] Em progresso	||
||	[?] Testar		||
||	[x] Finalizado		||
  ==============================

Terminar até o Cap. 1 (1)

[ ] Arte Visual 100% 	(arquivos .png estão na pasta /assets/)

	[ ] Faces	(422x908 hoje, porém a parte de baixo fica escondida atrás da caixa de diálogo. pode mudar para 420x740 ou outro tamanho)
		[ ] Bruxa
			[ ] neutro
			[ ] pensando
		[ ] Rei
			[ ] neutro
			[ ] furioso
		[ ] Princesa
			[ ] neutro
		[ ] Guarda1
		[ ] Guarda2
		[ ] NPC1 - Criança1
		[ ] NPC2 - Criança2
		[ ] NPC3 - Adulto
		[ ] Camponês
			[ ] neutro
		[ ] Mercador Pai
		[ ] Mercador Filho
			[ ] introvertido
			[ ] extrovertido
		[ ] Velha
		[ ] Ladrão
		[ ] Guarda Masmorra
		[ ] Goblin
		[ ] Padre

	[ ] Sprites (tamanhos variados) (a âncora do sprite é o CENTRO-INFERIOR) (pode mudar as larg/alt se quiser)
		[ ] Bruxa
			[ ] parada		(80x252)
			[ ] andando		(126x252)
			[ ] correndo	(126x252)
		[ ] Rei				(105x200)
		[ ] Princesa		(105x200)
		[ ] Guarda1			(105x200)
			[ ] parado
			[ ] andando
		[ ] Guarda2			(105x200)
			[ ] parado
			[ ] andando
		[ ] NPC1 - Criança	(105x145)
			[ ] parado
			[ ] andando
		[ ] NPC2 - Criança	(105x145)
			[ ] parado
			[ ] andando
		[ ] NPC3 - Adulto	(105x200)
			[ ] parado
		[ ] Mercador pai	(105x200)
			[ ] parado
		[ ] Mercador filho	(105x200)
			[ ] parado
		[ ] Padre			(105x200)
			[ ] parado
		[ ] Convidado1		(105x200)	(assets/eventos/convidado1/)
		[ ] Convidado2		(105x200)	(assets/eventos/convidado2/)
		[ ] Convidado3		(105x200)	(assets/eventos/convidado3/)
		[ ] Velha			(105x200)	(assets/eventos/velha/velha.png)
		[ ] Menino preso	(105x145)	(assets/eventos/menino_preso/menino_preso.png)
		[ ] Guarda masmorra	(105x200)	(assets/eventos/guarda_masmorra/guarda_masmorra.png)
		[ ] Sapo	(assets/eventos/sapo/)		
			[ ] parado1
			[ ] parado2
			[ ] pulo
		[ ] Borboleta		(2 quadros)	(assets/eventos/borboleta/)
		[ ] Coletáveis
			[ ] cogumelo			(assets/eventos/cogumelo/)
			[ ] erva				(assets/eventos/erva/)
			[ ] flor-de-farra		(assets/eventos/e_flor/)
			[ ] musgo-do-recato		(assets/eventos/e_musgo/)
			[ ] raiz-de-devaneio	(falta; hoje usa a erva)
			[ ] cogumelo-pálido		(falta; hoje usa o cogumelo)
		[ ] Portas
			[ ] porta padrão (90x180)
			[ ] porta bruxa
			[ ] portão castelo (maior)
		[ ] Objetos
			[ ] Livro de Receitas (69x69)
			[x] Caldeirão da casa
			[x] Casa da cidade
			[x] Casa da bruxa
			[ ] ...
			
	[ ] Menus
		[ ] Livro (páginas, capa e verso)
		[ ] Estilo dos menus em geral
		[ ] Carta
		[ ] ...

	[ ] Cenários (largura variada, altura: 640px)
		(bruxa_in, cidade_in01, in02, in03, castelo_in01 e in02: o fundo fica na camada de parallax "Frente+", que anda mais devagar; para não abrir buraco na ponta direita ele está esticado 1,18x na largura. Para usar em 1,0x, desenhe o fundo com a largura já esticada: 1100 -> 1296, 1600 -> 1885, 2500 -> 2945.)
		[ ] floresta		(6000x640)
		[ ] bruxa_in		(1280x640)
		[ ] bruxa_out1		(1280x640)
		[ ] bruxa_out2		(1280x640)
		[ ] bruxa_out3		(1280x640)
		[ ] bosque			(2000x640)
		[ ] cidade			(4000x640)
		[ ] cidade_in01		(1280x640)
		[ ] cidade_in02		(1280x640)
		[ ] cidade_in03		(1600x640)
		[ ] estrada_a		(2000x640)
		[ ] ponte			(2000x640)
		[ ] castelo			(3000x640)
		[ ] castelo_in01	(2500x640)
		[ ] castelo_in02	(1280x640)
		[ ] castelo_in03	(1280x640)
		[ ] castelo_in04	(3500x640)	(masmorra)
		[ ] estrada_b		(2000x640)
		[ ] Fundo menu inicial (640x960) (ou uma img em loop)


[ ]	Audio 100%
	[ ] BGM:
		[ ] intro 			(xxxHolic opening)
		[ ] floresta		(remix da que já tem)
		[ ] bruxa_out
			[ ] bruxa_out1	(só BGS de natureza)
			[ ] bruxa_out2	(só BGS de natureza) (variação)
			[ ] bruxa_out3	(só BGS de natureza) (variação2)
		[ ] bruxa_in 		(sem bgm, talvez bgs)
		[ ] bosque			(mágico, bem curto)
		[ ] cidade, _in01, _in02 (+ harpa, - volume, +palmas)
		[ ] cidade_in03
		[ ] estrada_a
		[ ] ponte
		[ ] castelo
		[ ] castelo_in01, castelo_in02
		[ ] castelo_in03
		[ ] estrada_b
		[ ] menu inicial
		[ ] ???
	[ ] BGS:
		[ ] sapos (bruxa_out1)
		[ ] tremor
		[ ] passaros
		[ ] som floresta
		[ ] vento
		[ ] água correndo
		[ ] (metal?)
	[ ] SE:
		[ ] magia01
		[ ] magia02 
		[ ] magia03
		[ ] pancada01
		[ ] pancada02
		[ ] corte
		[ ] vidro01
		[ ] vidro02

[ ] Caldeirão 100%
	[.] Catálogo e poções
		[?] Catálogo de poções (dados/pocoes): (Nomeação de poções)
			qualquer poção com a matriz perto de alguma do catálogo recebe o nome dela e,
			pra ativar seu EFEITO (caso o tenha) é necessário fazer uma poção com qualidade >= 95% 
			QUESTÃO: 4 mal cozidos = 3 bem cozidos?
			RESPOSTA: não é problema 4 mal cozidos equivaler a uma poção com 3 bem cozidos as vezes.
						o problema é isso escalar para 8 muito mal cozidos equivaler a 3 bem cozidos. Esse caso deve ser testado. 
			[?] Testado (multiplicando as quantidades e achando o aproveitamento que mais aproxima): 
				Desenvoltura e Retorno escalam sem limite (×2,67 a 0,36-0,38 e ×4 a 0,24-0,25 ainda ganham o nome; 8 pós a 0,38 ≈ 3 pós bons). 
				Retorno não ganha o efeito (exige 0,95). 
				Calma passa no ×2 (a 0,52), nos outros só não passa por arredondamento. Calma e Desenvoltura não têm mínimo: o efeito é a própria matriz. Opções pensadas: corte por ingrediente (abaixo de ~0,4 não conta), dose quadrática (a²), impureza (1 − a vira ruído), mínimo só no nome. A decidir.
			[?] PROBLEMA a tratar: quantidades diferentes podem chegar na mesma matriz (ex.: 4 mal cozidos ≈ 3 bem cozidos). 
				Hoje só o aproveitamento mínimo segura. Já é o suficiente, mas tem algo mais geral?
				[?] Decidido: aceito como dose (cada ingrediente vale ~k·a; mal cozido = dose menor). O aproveitamento mínimo do efeito continua segurando.
					QUESTÃO: para matrizes não comutativas isso de ~k*a cai por terra.
					preciso testar com matrizes com pequenos números fora das diagonais também, para ver o cenário amplo.
			
[ ] Livro de Receitas:
	[x] Ao criar uma poção desconhecida ele pede para dar o nome. O nome vai para a receita e para a poção criada, e fica armazenada. se o jogador criar outra semelhante o nome já virá automaticamente.
		[?] Já funciona: sai como "Poção desconhecida" e o nome é dado no livro (ao passar o rascunho a limpo); 
		vai para a receita, o item e o catálogo do jogador (salvo), e as próximas parecidas já vêm com o nome.
		TESTAR: fazer uma poção desconhecida e:
			[ ] dar nome
			[ ] não dar nome
			[ ] dar nome só depois
			[ ] tentar editar poção depois
	[ ] Receitas:
		[?] Nome: poção de um item só agora usa "Poção de [item] [qualidade]" antes de procurar no catálogo (senão um pó mal cozido virava "Concentrada").
			[?] Fazer poção só de erva
				Teste: 8 ervas, chama normal, 32 s → 56% (Poção de Erva Rala); precisa de ~45 s sozinha → 91% (Refinada), calibrada 95%.
				(Na Calma a erva chega a 100% porque continua cozinhando durante o passo do cogumelo.)
			[?] Fazer poção só de erva (mal aproveitada)
				Teste: 8 ervas, chama normal, 12 s → 0% (Água de Caldeirão); 20 s → 6% (Poção de Erva Estragada).
			[?] Fazer poção só de cogumelo
				Teste: 4 cogumelos, chama branca, 8 s → 99% (Poção de Cogumelo brilhante Concentrada), calibrada 99%.
		[ ] Balanceamento de Receitas:
			[.] Criar mais receitas:
				Receita que é muito rápida , (que fique cozida rápido e já vá passando do ponto)
					Teste: cogumelo no violeta: 6 s → 93% (Refinada, calibrada 96%); 15 s → 69% (passou do ponto, calibrada 61%).
				receita que é muito demorada. 
				Receita muito quente, com fogo negro. 
				Receita muito fria, quase desligando. 
				Receita com fogo alto, depois baixo, depois alto
					Teste (branco: 2 cogumelos 8 s / normal: 8 ervas 32 s / branco: 2 cogumelos 8 s) → 82%, Poção desconhecida.
					O 1º cogumelo fica 0%: continua no caldo a receita toda e passa muito do ponto. Ingrediente do começo cozinha até o fim.
					As receitas novas pedem ITENS NOVOS: o alto-baixo-alto precisa de um item de janela larga no começo.
					Teste com um item de janela larga (Q ideal 4000, s− 2500, s+ 12000, sem limite de T e de tempo) no lugar do 1º cogumelo: 98% (ele 95%, ervas 98%, cogumelo 100%).
			[ ] Perguntas: 
				[?] Dois pontos de cozimento diferentes para o mesmo item podem gerar poções diferentes? 
					RESPOSTA (simulador): não muda o tipo, só a força. Mal cozido = mesma matriz mais perto da identidade
					(erva 32 s: C e E × 0,72; 20 s: × 0,96; 12 s: nada). O nome muda só pelo quanto (Rala, Estragada, Água).
					Para dois pontos darem poções diferentes, o item teria que ter duas matrizes (ex.: uma cru, outra cozida). A pensar.
					IDEIA (só ideia): item com 2 matrizes, ex.: A_cru e A_cozido; o aproveitamento escolhe/mistura entre elas
					(cru = efeito diferente, não só mais fraco). Abre receitas em que o mesmo item faz coisas diferentes conforme o cozimento.
				[?] Faz sentido uma receita que leva o mesmo ingrediente 2x em tempos diferentes? I_tempo, I_Temper, Q, como conseguir aprovetar duas vezes um mesmo tipo de item numa mesma receita?
					RESPOSTA: os dois grupos cozinham até o fim, então o 1º sempre cozinha mais. 4 ervas (20 s) + 4 ervas:
					2º grupo 8 s → 51% e 0%; 16 s → 75% e 0%; 32 s → 100% e 57%. Só funciona se o item tiver janela larga ou se o 1º grupo for pensado para passar do ponto.
				[?] E se eu dobrar a poção? Testar com as não comutativas: Fazer receita dobrada tem efeito de potencializar (escalar) a matriz resultante. por exemplo se fizer uma poção da calma profunda dobrada, 
					RESPOSTA: tudo em dobro = A² (aproveitamento igual). Calma: N × 0,57 → 0,33 (e C, E × 0,97 aparecem), Desenvoltura: E × 1,40 → 1,96;
					nenhuma é reconhecida (desconhecida), a do Retorno vira "Poção de Pó de Retorno Concentrada". Dobrar = poção mais forte, mas com outro nome.
					[ ] Nome para múltiplos (ideia): reconhecer A ≈ ref^k (k = 2, 3) e chamar "Calma Profunda Dupla/Tripla" (ou "Forte").
						Cuidado nas quests: a reação à mudança de personalidade (CmdClassificarPersonalidade: neutro / muito / extremo) tem que prever a dose dupla
						(ex.: Calma dupla leva o N para 0,33×: cai em "muito" ou "extremo"; Desenvoltura dupla E × 1,96 no filho do mercador = "BOM DIA! EU VENDO TUDO!").
				[?] dificuldade, medir peso de cada erro: tempo, temp, cozimento, 
					RESPOSTA (jogadora perfeita, queda média do aproveitamento):
					Calma: tempo ±5 s −10%, ±10 s −17%, chama vizinha −9%. Retorno: ±5 s −5%, ±10 s −19%, chama vizinha −8%. Desenvoltura: quase nada (±10 s −3%, chama vizinha −2%).
					Deixar passar 10 °C ou ler mal a chama (15%) quase não pesa. O que mais pesa é o TEMPO, depois a COR da chama.
				[ ] explorar os TIPOS de matrizes. explorar o que é posível nesse sistema térmico
					[?] Diagonalizáveis com autovalores positivos: multiplicar sucessivamente só escala, cada uma no seu eixo (autovetores).
						M^t = P·D^t·P⁻¹ existe para qualquer t ≥ 0, então dá para "dobrar" (M²), meia dose (M^0,5) etc.
						Diagonal é o caso em que os eixos são os próprios traços; duas diagonais comutam (a ordem não importa).
					[?] Não diagonais (exemplo com 2 traços):
						Permutação (troca E↔N): M² = I, dobrar anula.
						Rotação de θ: M² gira 2θ, dobrar gira mais (não fortalece).
						Cisalhamento (um traço soma no outro, [[1,0],[c,1]]): M^n soma n·c, cresce em linha reta.
						Projeção (zera um traço): M² = M, dobrar não muda nada.
						Mistura de poções: A·B ≠ B·A, a ordem muda o resultado.
						Cada família de poção tem a sua "lei da dose" (pode virar mecânica).
					[ ] Problema do zero: traço zerado não muda com diagonal (0·λ = 0). Ideias:
						Cisalhamento pequeno nos ingredientes: ~1% fora da diagonal, talvez aleatório (normal em [−0,01; 0,01]).
							EDIT: desse jeito após algumas poções esses 1% se acumulam e chegam a X%
						Matriz 6×6 homogênea [A b; 0 1]: p' = A·p + b (empurrão fixo), sem sair do sistema de matrizes.
							EDIT: modificar todas as matrizes; isso cria uma categoria de poções que é a de "empurrão". 
								e também poções que levam para uma personalidade (ponto fixo)
					    Evitar o zero: garantir um |valor| mínimo (os personagens já usam ±0,5 a ±1,5 no lugar de 0).
					    A pensar: qual é o mais geral e o mais legal de jogar. parece que é 6x6, pq abre possibilidades.
					[?] Teste no balanceamento.py (botão "Cisalhamento ±1%"; o jogo não muda): ruído fixo por item, normal σ 0,005 cortado em ±0,01.
					    Com o catálogo puro as 3 receitas deixam de ganhar o nome (o ruído soma: Calma chega a 10% fora da diagonal).
					    Com o catálogo seguindo o ruído (poção ideal = receita perfeita com ruído) tudo passa de novo, e as poções continuam distintas.
					    Zero: personalidade (5,5,5,5,0) depois de uma receita: N vira −0,05 (Calma), −0,07 (Desenvoltura), +0,18 (Retorno). Funciona, mas fraco.
					    A compensação (muitos mal cozidos = poucos bons) continua igual com o ruído.
					    Níveis testados (N de 0 depois de uma poção, outros traços 5): ±1% −0,05 a +0,18; ±2% −0,14 a +0,35; ±4% −0,34 a +0,68 (Calma com 39% fora da diagonal). Padrão no balanceamento: ±1%.
					[?] 6×6 homogênea (APLICADA: matriz 6×6 de verdade no jogo, nos .tres e nas ferramentas; na tela do jogo só o bloco 5×5):
						p = (O, C, E, A, N, 1), M = [A b; 0 1], p' = A·p + b (b = empurrão fixo).
						Ganha: resolve o zero (b soma sempre), poções de "puxar para um alvo", continua tudo matriz (composição, ordem, potência).
						Muda: dose dobrada vira "escala e desloca" (M² soma b + A·b); diagonais com b deixam de comutar; cada poção tem ponto fixo p* = (I − A)⁻¹·b.
						Ingredientes: I + a·(M − I) vale igual, mal cozido também encolhe o empurrão.
						Código: 5×5 → 6×6 em ItemData.A, .tres, calculadora, catálogo, balanceamento, pentagrama (compatível: b vazio = 0).
						Puxar para o alvo: p' = p + t·(alvo − p) = (1 − t)·p + t·alvo → M = [(1 − t)·I  t·alvo; 0 1]. t
						 = intensidade (0 a 100%), pode ser um t por traço (t = 0 não puxa).
					        n doses: p_n = alvo + (1 − t)ⁿ·(p − alvo): chega perto, nunca passa. Ponto fixo = o alvo. Resolve o zero. Mal cozido = t·a.
						Transformação projetiva (última linha da 6×6 diferente de (0 … 0 1)): p' = (A·p + b) / (cᵀ·p + d).
							A divisão cria saturação: o traço sobe e "freia" perto de um limite. Jeito de modelar a borda sem o corte em ±10
							(a borda também é parte do problema a modelar).
							RESPONDER: como modelo matematicamente a borda? quando acontece de ser projetivo tenho que ficar ajustando o vetor para sempre a ultima coordnada ser 1?
							[?] Botão para testar (debug, aba Poções, "Borda da personalidade"): corte / projetiva / tanh (CmdAplicarPocao.calcular).
								Projetiva e tanh fazem a conta num valor interno u e voltam para −10..10 (projetiva: p = u/(1+|u|/10); tanh: p = 10·tanh(u/10)).
								Ex.: E = 5 com ×1,4 três vezes: corte 7 → 9,8 → 10; projetiva 5,8 → 6,6 → 7,3; tanh 6,5 → 7,9 → 9,1. A identidade não muda nada nos três.
							[?] Teste: poção que troca O e C (permutação) com 2 ingredientes: 1 "espelho" (C → −C) e depois 6 "giros" de 15° no plano O-C.
								Precisa de um ingrediente drástico (o espelho): ingredientes perto da identidade nunca invertem (o determinante não troca de sinal).
								Ordem importa: giros antes do espelho dão outra matriz (troca com sinal: O → −C, C → −O).
								Compensação quebra em parte: 8 giros a 0,75 acertam o ângulo, mas encolhem (0,95); 24 a 0,25 encolhem para 0,86. Espelho mal cozido (a 0,5) zera o C.
								Dobrar a poção (P²) volta ao original.
								Outros jeitos (3 ingredientes, testados, os dois dão a troca exata):
									Espelho girado: 3 giros de −15°, 1 espelho, 3 giros de +15° (espelhar na diagonal O = C).
										Ordem trocada (começar pelo +15°) dá a troca com sinal. Mal cozido: os giros encolhem (4 a 0,75: dist. 0,07).
									Três cisalhamentos: "soma C em O" (O + C), "C vira O − C" (o drástico, inverte), "tira C de O" (O − C).
										O 1º e o 3º podem vir em pedaços (ex.: 4 de 25%); entre si só somam, então a compensação é exata (6 a 0,67 ou 8 a 0,5: dist. 0,000).
										O do meio é o ponto sensível (a 0,9 já erra 0,2).
									Sempre precisa de um ingrediente drástico (que inverte). O jeito escolhido muda a dificuldade da receita, mesmo com o mesmo resultado.
						[?] Feito (6×6):
							ItemData.A e PocaoReferencia.A são Array de 6 PackedFloat32Array(6). Todos os .tres de itens e poções (inclusive proibidas) convertidos (b = 0, nada muda no jogo de hoje).
							CalculadoraPocao: N = 6, homogenea() (5×5 antiga vira 6×6 com b = 0: saves e poções nomeadas antigas continuam valendo), empurrao(), tem_empurrao().
							CmdAplicarPocao.calcular: p' = A·(p, 1), dividido pela 6ª coordenada se a última linha não for (0 … 0 1); a borda (corte/projetiva/tanh) continua igual.
							Catálogo: distância de Frobenius 6×6 (o empurrão conta em unidades de traço: b de 0,05 já é a tolerância padrão).
							Pentagrama (popup/resultado): o "depois" já inclui o empurrão. GradeMatriz e debug: só o bloco 5×5.
							Ferramentas: simulador, balanceamento e central em 6×6 (a central mostra a 6×6 inteira para editar, coluna/linha "1" em azul); Verificação avisa matriz que não é 6×6.
							Teste (Godot sem tela): erva igual a antes; N + 2 empurra; meio cozido empurra metade; ordem importa; projetiva divide. Simulador: as 3 receitas dão o mesmo aproveitamento e nome de antes.
						[ ] Categorias com empurrão (b ≠ 0 ou última linha ≠ (0 … 0 1)) ficam à parte das lineares. Tipos possíveis (testados no simulador):
							Empurrão puro (A = I, b): soma fixa no traço. Resolve o zero. Compensação exata (6 a 1 = 8 a 0,75 = +3). Dose dobrada = 2b.
							Puxar para um alvo (A = (1 − t)·I, b = t·alvo): aproxima de uma personalidade (ex.: "ficar como o padre"), nunca passa. 1, 2, 4, 8 doses de t = 0,25: 25%, 44%, 68%, 90% do caminho.
								Compensação aproximada (8 a 0,5 ≈ 4 a 1, mas não igual: 66% contra 68%).
							Afim geral (A qualquer, b): cada poção tem um ponto fixo p* = (I − A)⁻¹·b. Escala < 1 puxa para p*, escala > 1 afasta de p*:
								"Exagerar em torno de um centro" (afasta O de 2: 5 → 5,9 e 1 → 0,7), em vez de em torno de 0.
							Espelho em torno de um ponto (−1 no traço, b = 2c): inverte em torno de c, não de 0 (C em torno de 3: −1 → 7; 3 fica 3).
							Rotação/troca em torno de um centro (bloco de rotação + b): gira os traços ao redor de uma personalidade escolhida.
							Projetiva (última linha ≠ (0 … 0 1)): o efeito depende de outro traço, ex.: E × 1,4 freado por N (divide por 1 + 0,1·N): N = 0 → 7, N = 5 → 4,7.
								Modela "quanto mais nervoso, menos a poção pega", saturação e a própria borda.
							Ordem com empurrão: escala depois do empurrão encolhe o empurrão (N × 0,5 depois de N + 2: +1; antes: +2).
							A PENSAR: quais destas viram poções do catálogo, quais ingredientes têm b (ingrediente perto da identidade com b pequeno, como os outros), e como mostrar o empurrão: DECIDIDO, sem seta nem marca; o pentagrama mostra direto o resultado (que já inclui o empurrão e a projetiva). Testadas e descartadas: setas, alvo tracejado, rastro de doses.
							[.] Propostas de primeiras poções com empurrão (contas no simulador, a 100% / 75%; nada gravado). ESCOLHIDAS: empurrão puro, ponto fixo (alvo/meio-termo), espelho em torno de um ponto):
								ANTES DE CRIAR: os itens novos dependem das quests. Provável quest de C (não a do padre). Nomes provisórios: Pena de Coruja (C +), Raiz-do-Meio (ponto fixo), Água de Espelho (espelho).
								1. Empurrão puro, C +0,25 por unidade: 8 = C +2 (75%: +1,5). Camponês C −3 → −1. Resolve o zero. Dobrada = +4.
								2. Meio-termo, N puxa para 2 em 10% por unidade: 8 = N 5 → 3,3 (75%: 3,6). Bruxa N 3 → 2,4. Nunca passa de 2.
								3. "Jeito do padre", 6% por unidade para (−4, 7, 0, 4, 0): 8 = camponês (2, −3, 3, 6, 5) → (−0,3; 0,9; 1,8; 5,2; 3,0). Dobrada chega mais perto.
								4. Espelho de E em torno de 3 (1 unidade, drástico): bruxa E −1 → 7; quem tem E = 3 não muda; dobrada volta ao original.
								5. Projetiva (freio por N): ATENÇÃO, a divisão freia TODOS os traços juntos (camponês: O 2 → 1,1, A 6 → 3,3), não só um.
								   Para frear um traço só, não dá com matriz (precisaria de conta não linear). Projetiva = "a poção encolhe a personalidade inteira conforme N".
								   Freio em que sentido: o resultado (A·p + b) é dividido por w = 1 + c·(traço). Com c·N: quanto mais N, mais a personalidade inteira encolhe para 0
								   (E × 1,4 em (4,4,5,4,N): N 0 → E 7; N 3 → todos ÷ 1,3 (E 5,4); N 9 → ÷ 1,9 (E 3,7, O 4 → 2,1)).
								   Com c·E (o próprio traço): E sobe cada vez menos (E 1 → 1,3; 5 → 5,8; 8 → 8,5): saturação, mas os outros traços também caem um pouco.
								   Ou seja: freio = "quanto maior tal traço, menos a poção age e mais a pessoa fica neutra". c negativo = acelerador.
					[ ] Mostrar o efeito da poção no pentagrama e nos traços (a parte 5×5 e o empurrão como seta/alvo): a pensar.
		[.] Ver tipos de poções e dar nomes: 
			Database (nomes das proibidas ficam para o Cap. 2): 
				Nomear as poções de referência no catálogo (PocaoReferencia: nome, descrição, A). 
				Poção da Calma Profunda. Poção #2. Poções proíbidas. 
				Poção #2 = Poção da Desenvoltura (definir bem antes do Cap. 1; só usada no Cap. X).
				Poções proibidas: as que têm algum autovalor 0 (2^5 − 1 = 31 combinações de traços zerados). Ainda sem nome. (feito: 31 no catálogo como "Poção Proibida (sem O, C...)", nomes provisórios)


[x] Diálogos 100%


[ ] História/Roteiro
	[ ] Revisar diálogos dos eventos/cenas:
		[.] Cap. 1 (-N)
			[?] intro-Campones
			[?] Guardas
			[ ] Bosque NPC
			[?] Cidade
				[ ] Casa 1, não tem nada. 
			[?] Castelo
				[ ] Casamento
				[ ] Fuga
					[?] Com Retorno: se tiver Poção do Retorno, pergunta se usa; usando, o item sai (castelo_in03_auto).
					[.] Sem Retorno (ou não quis usar): os guardas pegam e levam para a masmorra (teleporte para res://mapas/mapa_castelo_in04.tscn, 1700, 450; AJUSTAR a posição de chegada).
						Masmorra = mapa castelo_in04 (corredor com celas). Porta esquerda ↔ igreja (cidadeA_in03, PortaMasmorra à direita do padre; padre sólido). Porta direita → castelo_in01 (trancada; FALTA a porta no corredor maior do castelo_in01).
						Igreja na fuga (resultado ≥3): vazia, o padre está no castelo resolvendo o casamento. Porta de fora abre; evento cidadeA_in03_vazia ("O padre deve estar no castelo..."); porta de dentro: "Com cuidado... os guardas ainda devem estar procurando."; porta para a masmorra só abre com ≥3.
						Quest dos prisioneiros: a bruxa fica na cela da velha (só faz chás; empresta a chaleira = tela de preparo, sprite do caldeirão diferente a fazer). O menino (roubou pão para a irmã) fica na outra cela e passa pela grade: cogumelo brilhante (1, a cada 120 s), Cogumelo-pálido (4, 15 s; EMPURRÃO O +1,4 por dose; C ×0,95, E ×0,95, N ×1,05: 3 pálidos desfazem exatamente 1 brilhante em C, E e N, em qualquer ordem e para qualquer personagem; O sobe em linha reta, funciona com O 0) e 3 pós de retorno. Se não nasceu, ele olha para os lados: "Não tem nenhum ainda."
						Guarda da masmorra (personalidade guarda_masmorra: O2 C5 E2 A1 N6). Bruxa oferece poção: Retorno → ele volta ao castelo (fora do jogo na fuga), chaves caem, ela abre a cela; N≥9 pânico; C≤2 e O≥5 abre tudo e vai cantar; só C≤2 dorme; só O≥5 "quem prende quem?"; nenhum "Bebi. E daí?". Libertos: velha e menino fogem pela igreja. Igual pelo caminho Com Retorno (entra pela igreja com a poção de casa).
						Receita certa da cela: 3 pálidos + 1 brilhante (com 70% de aproveitamento, 4 pálidos + 1 ou 2 brilhantes). Regras do guarda (tolerância 4%), em ordem: Retorno; N > 6,24 nervoso; O ≥ 7,5 exagerou; N < 5,76, E fora de 1,92..2,08 ou C > 5,2 = errou a mistura; C ≤ 2 e/ou O ≥ 5 solta; senão nada. 3p+1b deixa só O (6,2 a 100%; só ela funciona até 80% de aproveitamento; com 70% vira 4p+1b). Toda falha: o efeito passa e ele volta ao normal (O2 C5 E2 A1 N6). Raiz: a partir de 3 (100% e 90%) ou 4 (80%); mais raiz não estraga (C baixo = larga o trabalho e vai descansar; o O da raiz não passa de 7). C ≤ 2 só com ingrediente de fora: Raiz-de-devaneio (nasce no bosque, AreaRaiz; O += 0,3·C, C ×0,7). 3 raízes ≈ O 5,3 C 1,7 = os dois (com 80% de aproveitamento precisa de 4). Não resolve outras quests (atrapalha princesa e filho do mercador). Ideias guardadas: padre (não por enquanto), rei, guardas da ponte/estrada B.
						FALTA: sprites (velha, menino, grades, chaleira, ícones do pálido e da raiz), ajustar posições no Editor de mapa, testar quantidades no Balanceamento, o que o guarda faz depois no castelo, destino da velha e do menino, Cap. 2.
				[ ] Esperar
					[ ] Abriu porta -> Fuga
					>>> Enrolar -> dia nunca passa
				 
		[ ] Cap. 2
			>>> Usar traços na história: 
				O,(conservador com pouca abertura)
				C (consequencialidade, prudencia, preguiçoso),
				A (amabilidade, aumentar ou diminuir?)
			[ ] Qual traço? 
			[ ] Qual quest?
	[ ] Usar permutação de traços em alguma quest, receita, mas que seja visto esse efeito.
	[ ] Poções proibidas numa quest


[ ] Quests (tirar?)
	[ ] Quest Zigmund
		[ ] personalidade
		[ ] situação
			[ ] problema
			[ ] objetivo
			[ ] plano
			[x] sumiu na floresta, enganou o rei? combinou com princesa?
			[x] pediu para a bruxa ajudar a princesa
			[x] casamento
	[ ] Quest Bosque Goblin
		[ ] (ainda não tem nada fixo, mas pode ser um ser mágico que vive no bosque)

	[.] Mercador
		[ ] Inventário de cada, personalidade de cada?
		[ ] Comprar e Vender? 
			[?] 2 inventários e você pode trocar/negociar?
				[x] Feito (1ª versão, para testar): MenuLoja (src/ui/menu_loja.gd) + comando CmdLoja. 
				Dois inventários e uma mesa: tocar no item leva 1 para a mesa, tocar na mesa devolve. 
				Ouro é campo separado (−10 −1 +1 +10). 
				Valor para o mercador = valor_base · qtd_base / (qtd_base + qtd que ele tem) (ItemData, grupo Comércio; padrão 10 e 5). 
				Ele aceita se receber ≥ (1 + margem) · o que dá (margem por loja no comando). 
				Estoque e ouro dele ficam salvos (variável loja_<id>). 
				layout: Balança (a mesa pende para o lado que vale mais, valor real sem a margem) 
				negociação: Pechincha (se faltar, ele pede mais ouro; 3 recusas e desiste por hoje). 
				

[ ] Personagens
	[ ] Fazer uma ficha de personagem, script de programa/ferramenta pra editar o database no geral?
		[?] Feito: ferramenta central (ferramentas/central/central.py ou abrir_central.bat): uma janela com abas
		Personalidades (tabela OCEAN, "no banco", nova, prévia de poção/item com doses), Itens (campos + matriz A),
		Catálogo (poções + matriz A), Eventos (o editor de eventos) e Balanceamento. Cada aba carrega só quando abre;
		salvar grava só o que mudou. As ferramentas antigas continuam funcionando sozinhas. Ver ferramentas/central/README.md.
		[?] Reformulada: Personalidades com a lista "depois da poção" ao lado (▲/▼ e cores), Itens com "Novo item", Catálogo com proibidas no fim,
		efeito na personalidade e comandos do efeito, Eventos e Balanceamento próprios (usam o motor das ferramentas antigas, sem matplotlib).
		Organização: nucleo/ (peças comuns) + abas/ (uma por arquivo). Pode apagar ferramentas/central/abas/balanceamento_aba.py (não é mais usado).
		Personalidades definidas: camponês C −3; rei O −6, C −4, A 2; bruxa 6, −1, −1, 1, 3.
		[?] Ajustes: Personalidades com os 5 traços antes juntos e depois os 5 modificados (sem Σ|Δ|); Balanceamento com chama e item escolhidos em lista (a chama com a cor dela), jogadora perfeita / calibrada / ruim, aba Chamas e aba "Chama × tempo" (segundos de um ingrediente × cor da chama antes dele, poção e só aquele ingrediente); Itens com a curva de aproveitamento por cor da chama.
		Jogadora ruim, mais branda (2,5 cliques/s, reação 0,4 s, chama ±12%, folga 5 °C, tempo ±4 s e 1,5 s atrasada): calma_profunda 82% (nome 8%), desenvoltura 98%, retorno 97%. O que travava era a velocidade: com menos de 2,5 cliques/s ou reação acima de ~0,45 s a chama branca não firma a tempo e as ervas passam do ponto (a calma pede reflexo).
		[?] Novas abas na central: Receitas, Falas, Flags, Onde é usado, Mapas, Mercadores, Chamas, Calibração, Verificação e Projeto (git só leitura). Falas/Flags/Onde é usado/Mapas/Verificação só leem e o duplo clique abre o evento na aba Eventos. Ver ferramentas/central/README.md.
		A Verificação achou: pegou_maca usada sem estar em dados/variaveis; missao01_convite ninguém testa; reputacao ninguém usa; cidadeA_in01_maca, cidadeA_in03_vazia, pensamento_inicio e pensamento_fim não estão em mapa nenhum e ninguém chama. REVISAR.
		Maçã: REMOVER o evento cidadeA_in01_maca (apagar o arquivo; pegou_maca só existe nele). O item maçã continua (loja).
	[?] Criar personalidades big five pra cada personagem
		[?] Feito (só as novas, escala + = 4, ++ = 7, − = −4, sem sinal = 0): dados/personalidades/ 
		mercador (A+), padre (O− C++ A+), 
		morador = NPC adulto (O−), 
		menina = NPC criança 1 (O++), 
		menino = NPC criança 2 (O++ A+). 
		Registradas em dados/banco.tres. 
		Onde era 0 ficou um valor aleatório em [−1,5; −0,5] ∪ [0,5; 1,5]. 
		As antigas não mudaram; camponês, guarda_ponte e guarda_estradaB agora também estão registradas no banco.
		REVISAR: ver se as personalidades estão ok e remover tópico.
	[ ] Cada personagem tem seu linguajar próprio e manias.
		[ ] Bruxa
		[ ] Campones N+ C-
		[ ] Guarda1 C- A+
		[ ] Guarda2 C+
		[ ] bosque_npc
		[ ] Cidade
			[ ] NPC Adulto O- 
			[ ] NPC Criança 1 O++ 
			[ ] NPC Criança 2 O++ A+
			[ ] Casa 1
				[ ] NPC 
			[ ] Casa 2
				[ ] Mercador Pai A+
				[ ] Mercador Filho E--
			[ ] Igreja
				[ ] Padre O- C++ A+
		[ ] Castelo
			[ ] Rei O- C- A+
			[ ] Princesa N++ A+ O+

[ ] Documentação e Organização
	[ ] organização da pasta Graphics(está sendo chamada de assets neste projeto) estilo rpgmaker:
		Animations (efeitos especiais, magias, etc)
		Characters (assets/eventos)
		Icons assets/icones
		Panoramas (imagens para cenário) ?
		Pictures (sprites para controlar na tela) ?
		Transitions ?
		Windowskins (janelas, etc) assets/ui
	[ ] Debug e ferramentas
	
[ ] Botão de Carregar deve ficar off se não houver nenhum save
[ ] Botão de menu de pause deve sumir em todo diálogo

[ ] Aplicar poção:
	[.] A ação da poção deve mostrar a personalidade mudando.
		Ideia: um pequeno menu com a face da pessoa e a personalidade dela mudando; a personalidade fica na carta Status. Layout ainda a definir.
		[?] Feito (1ª versão): MenuAplicarPocao (src/ui/menu_aplicar_pocao.gd). Abre junto com o inventário no "Aplicar poção": nome e face do alvo (dados/falantes/<personalidade>.tres, ou o campo "personagem" do comando) e o pentagrama O C E A N com a personalidade dele (só a forma, −10 a 10). Tocar numa poção mostra a prévia tracejada; aplicar anima a forma (setinhas ↑↓ removidas; as pontas que mudaram ainda pulsam); depois fecha. Fica sobre a carta Status, com a face e o nome numa carta logo acima (os outros jeitos e a tecla M saíram).
		[?] Escala da mudança: agora o pentagrama usa o valor real (−10 a 10) na prévia e ao aplicar, sem raiz. Mudanças pequenas ficam quase imperceptíveis. Contorno cinza = como estava.
	[ ] Representação de poções visual com matriz/grafo. (feito, versão simples: no pentágono cada ponta sai do traço que mais contribui e gira até a sua; diagonal = só escala com um pulo)
		[ ] (Cap. 2) Mostrar o pentagrama, cada aresta representa um componente. Pensei em relacionar as arestas com a_ij e criar um feedback útil visualmente.
		[ ] (Cap. 2) O pentagrama deve ter animações a depender da matriz. Por exemplo, matriz diagonal (ou próxima de diagonal a menos de ruído) só escala, então a animação do pentagram é escalar. Matriz que troca dois componentes deve trocar duas pontas do pentagrama suavemente, como uma permutação ou rotação.

Possíveis expansões (futuras)

[ ] Sistema de clima
[ ]	Sistema de fama
[ ]	Sistema de compra/venda
[ ]	Sistema de mercado/valor dinâmico

```
