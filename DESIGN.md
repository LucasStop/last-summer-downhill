# Últimas Férias: DESIGN.md

Fonte única da identidade visual e dos padrões de interface. Regras do jogo ficam no [GDD](docs/GDD.md).

Status do design system: aprovado em 2026-12-25 (Lucas).

## 1. Brand
- Produto: jogo de descida em carrinho de rolimã, sozinho, contra amigos ou todos no mesmo carrinho.
- Público: de 1 a 4 pessoas, no computador; quem desceu ladeira na infância ou queria ter descido.
- Personalidade: nostálgico, livre, ralado.
- Conceito visual: rua de bairro riscada a giz no fim da tarde. O nome é uma amarelinha no asfalto.
- Visual do jogo: luz laranja, sombras longas, rua de bairro; lugares imaginados com rabiscos de caderno.
- Anti-referências: corrida profissional, visual de kart, nostalgia triste, letra de giz pequena.
- Logo, ícone, cores, fontes e regras de uso: [design/brand/README.md](design/brand/README.md)

## 2. Princípios
1. Ler a rua vem antes de enfeitar.
2. A silhueta identifica; a cor confirma.
3. Perigo aparece sempre em som e imagem.
4. O jogo é pixelado; o texto é nítido.

## 3. Imagem do jogo (proposta)

| Item | Regra |
|---|---|
| Câmera | Perspectiva, atrás e acima do carrinho. Não gira junto no tombo |
| Altura interna | 360 linhas, ampliadas por número inteiro com `nearest`. O teste de arte confirma se a imagem fica estável em movimento |
| Texturas | Até 128 × 128, sem suavizar de perto; ao longe, versões menores para não cintilar |
| Contorno | Nenhum. A separação vem de luz e cor |
| Luz | Fim de tarde laranja, sombras longas, céu em faixas de cor |
| Formas | Poucos polígonos, casas de bairro, muro com grafite inventado, sem marca real |
| Lugares imaginados | Rabisco de caderno por cima do cenário: linha de lápis, folha pautada no céu |

Diferença para o Sucata GP, que usa o mesmo estilo: luz natural no lugar de neon, madeira e giz no lugar de metal e adesivo, rua no lugar de circuito.

## 4. Tokens da interface (proposta)
Valores no tema da Godot. Nenhum componente usa valor literal. Tema único, claro.

### 4.1 Cor

| Token | Valor | Uso | Contraste |
|---|---|---|---|
| `background` | `#FBF1D8` | Fundo de tela |  |
| `surface` | `#FFFAEC` | Painel e HUD |  |
| `foreground` | `#33302E` | Texto | 11,6 |
| `muted` | `#6B5D50` | Texto secundário | 5,6 |
| `outline` | `#33302E` | Bordas | 11,6 |
| `primary` | `#A8431A` | Ação principal, com texto branco | 6,0 |
| `highlight` | `#F2733D` | Seleção e destaque, só com texto preto | 7,2 |
| `danger` | `#A61B29` | Erro e perigo, com texto branco | 7,4 |
| `warning` | `#7A4F00` | Atenção | 6,3 |
| `focus-ring` | `#1F5F80` | Foco de teclado e controle | 6,2 |

Contraste medido contra `background`, ou contra o texto indicado.

HUD sobre o jogo usa painel opaco, nunca texto solto.

### 4.2 Tipografia
Títulos em Gochi Hand, texto e interface em Nunito. As duas têm licença OFL e acentos do português.

| Estilo | Tamanho / linha em 1080p | Fonte | Uso |
|---|---|---|---|
| `display` | 72 / 80 | Gochi Hand | Chegada |
| `h1` | 48 / 56 | Gochi Hand | Título de tela |
| `h2` | 32 / 40 | Gochi Hand | Seção |
| `body` | 24 / 32 | Nunito 600 | Texto e botões |
| `caption` | 20 / 28 | Nunito 600 | Dicas e legendas |
| `code` | 40 / 48 | Nunito 700 | Código da sala |

O texto acompanha a altura da janela. A opção de tamanho vai de 100% a 150%.

### 4.3 Espaço, forma e movimento
- Escala em 1080p: 8, 16, 24, 32, 48, 64. Margem de segurança: 48.
- Raio de 8 em botão e 16 em painel. Borda de 3. Elevação é faixa sólida de 4, sem desfoque.
- Resposta de botão em 100 ms, painel em 200 ms, resultado em 400 ms.
- Com "reduzir movimento", a câmera não treme e o painel aparece sem deslizar.

### 4.4 Ícones
PNG de 16 × 16 ampliado por número inteiro, com contorno. O ícone de botão muda conforme teclado ou controle.

## 5. Componentes
Estados obrigatórios: padrão, foco, pressionado e desabilitado; carregando e erro quando houver rede.

| Componente | Variantes | Telas |
|---|---|---|
| Botão | primário, secundário, perigo | todas |
| Cartão de amigo | livre, ocupado, escolhido | T02 |
| Seletor de dificuldade | fácil, médio, difícil | T02 |
| Seletor de carrinho | cada um no seu, todos no mesmo | T02 |
| Campo de código | vazio, preenchido, erro | T03 |
| Cartão de peça | disponível, usada, nova | T04 |
| Medida do carrinho | velocidade, curva, resistência | T04 |
| Estado do carrinho | peça inteira, faltando, consertada | T05 |
| Função atual | virar, frear, peso, segurar; troca chegando | T05 |
| Relógio | correndo, melhor tempo, atrás do fantasma | T05 |
| Linha de chegada | posição, tempo, peças achadas | T06 |
| Página do caderno | ladeira aberta, fechada, concluída; cena | T07 |
| Linha de tecla | normal, ouvindo, conflito | T08 |
| Diálogo e aviso | confirmação, informação, erro | todas |

## 6. Padrões
- Tudo funciona só com teclado ou só com controle. O foco começa na ação principal.
- Um botão primário por tela.
- Espera de rede mostra texto depois de 300 ms, sempre com opção de cancelar.
- Só sair no meio da descida e apagar carrinho montado pedem confirmação.

## 7. Acessibilidade
- Contraste mínimo de 4,5:1 em texto e 3:1 em ícone.
- Teclas configuráveis, texto ajustável, legendas, reduzir movimento.
- Peça que falta aparece em figura e em som, nunca só em cor.
- Conferência manual com teclado, controle, imagem em cinza e som desligado.

## 8. Texto
- Português do Brasil, "você", frases curtas. Botão começa com verbo: "Criar sala".
- Erro diz o que houve e o que fazer: "Sala não encontrada. Confira o código com quem criou."
- Texto mora em `ui/texts.csv`, nunca na cena. O inglês entra depois, na mesma tabela.

## 9. Regras
Nenhuma tela é prototipada antes da B00 aprovada, nem implementada sem protótipo aprovado ([design/telas.md](design/telas.md)). Mudança em token ou componente atualiza este arquivo no mesmo PR.

## Histórico
- 2026-12-25: marca escolhida pelo Lucas; primeira versão deste documento.
