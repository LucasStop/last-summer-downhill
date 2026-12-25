# Guia de marca: Últimas Férias

Status: aprovada em 2026-12-25 (Lucas).

Em português: **Últimas Férias**. Em inglês: **Last Summer Downhill**. Estúdio: **Draft Take**.

## Conceito
- **Produto:** jogo de descida em carrinho de rolimã, sozinho, contra amigos ou todos no mesmo carrinho.
- **Público:** de 1 a 4 pessoas, no computador; quem desceu ladeira na infância ou queria ter descido.
- **Personalidade:** nostálgico, livre, ralado.
- **Ideia central:** rua de bairro riscada a giz no fim da tarde. O nome é uma amarelinha no asfalto.
- **Visual do jogo:** luz laranja, sombras longas, rua de bairro; lugares imaginados com rabiscos de caderno.
- **Evitar:** corrida profissional, visual de kart, nostalgia triste, letra de giz pequena.

## Logo

| Arquivo | Uso |
|---|---|
| `logo-pt.svg`, `logo-pt.png` | Versão completa em português |
| `logo-en.svg`, `logo-en.png` | Versão completa em inglês, com o mesmo desenho |
| `logo-pt-uma-cor.svg`, `logo-en-uma-cor.svg` (e PNG) | Uma cor só: impressão, carimbo, marca d'água |
| `icone.svg`, `icone.png`, `icone-32.png` | Versão reduzida: a letra F numa casa da amarelinha. Aplicativo, avatar, janela |

- **Regra própria:** O nome aparece sempre sobre o asfalto. As letras coloridas seguem a ordem do desenho aprovado.
- **Área livre:** 5% da largura do logo em todos os lados.
- **Tamanho mínimo:** logo completo com 240 px de largura; abaixo disso, usar o ícone.
- **Fundos:** qualquer fundo claro ou médio, porque o asfalto já faz parte do logo. Não usar sobre grafite ou preto. Sobre cena do jogo ou fundo escuro, pôr uma chapa clara atrás.
- **Ícone em inglês:** a letra F vem do nome em português e não serve para Last Summer Downhill. O ícone em inglês é desenhado junto com a versão em inglês.
- **Dentro do jogo:** usar o PNG. A Godot pode não desenhar os filtros e recortes do SVG.
- **Origem:** gerado por `draft-take/ferramentas/`, fora deste repositório. O SVG daqui é o mestre.

## Cores

| Nome | Cor | Função |
|---|---|---|
| laranja | `#F2733D` | letras de destaque, sol |
| azul | `#4BA3C7` | letras de destaque, vento |
| papel | `#FBF1D8` | giz claro e fundo de texto |
| madeira | `#8A5A3B` | apoio: carrinho e cercas; o giz do carrinho usa o tom claro #C98F62 |
| grafite | `#33302E` | asfalto e texto |

Contraste medido. Texto pequeno pede pelo menos 4,5; texto grande e ícone, 3.

| Texto | Fundo | Contraste | Uso |
|---|---|---|---|
| papel | grafite | 11,6 | qualquer texto |
| laranja | grafite | 4,5 | qualquer texto |
| azul | grafite | 4,5 | qualquer texto |
| papel | madeira | 5,1 | qualquer texto |

## Fontes
- **Título e logo:** Gochi Hand, em `fonte/GochiHand-Regular.ttf`, licença OFL em `fonte/OFL.txt`. Tem os acentos do português. Só em títulos curtos.
- **Texto e interface:** Nunito (proposta), licença OFL, a mesma do Templo Torto. Entra em `assets/fonts/` quando a interface começar.

## Tom de voz
Frases curtas, em português do Brasil, com "você". Humor na situação, nunca contra quem joga. Erro diz o que houve e o próximo passo.

| Momento | Exemplo |
|---|---|
| Chegada | Dois joelhos ralados e um recorde. |
| Tombo | Perdeu uma roda. Ainda tem três. |
| Última ladeira | Amanhã o caminhão da mudança chega cedo. |

## Usos proibidos
- Esticar, girar, trocar cores ou refazer o nome com outra fonte.
- Acrescentar brilho, degradê ou sombra que não esteja no desenho.
- Usar a versão completa em tamanho de ícone.
- Misturar o nome em português com o desenho em inglês, ou o contrário.

## Loja
Capas e imagens da Steam e do itch.io dependem de cenas do jogo e ficam para uma issue própria. O logo vai sobre arte do jogo, sem frase de propaganda. A capa pequena usa logo grande e, no máximo, um personagem.

## Uso de IA
Logo e ícone foram desenhados por IA (Claude, em SVG) e escolhidos por Lucas Stopinski. Isso entra em `docs/ASSETS.md` e na declaração da Steam.
