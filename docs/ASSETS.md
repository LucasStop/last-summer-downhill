# Assets: Últimas Férias

Lista de produção e registro de origem. Arquivo sem linha aqui não entra no jogo. A coluna IA alimenta a declaração exigida por itch.io e Steam.

Regra: só entra em repositório público o que permite redistribuição do arquivo.

## Onde cada coisa é feita

| Tipo | Ferramenta | Original | No jogo |
|---|---|---|---|
| Personagens, carrinhos, casas e objetos | Blockbench | `art/models/*.bbmodel` | `assets/models/*.glb` |
| Paleta e peças da interface | Pixelorama | `art/ui/*.pxo` | `assets/ui/*.png` |
| Montagem das ladeiras | Editor da Godot | `game/ladeiras/*.tscn` | o mesmo arquivo |
| Efeitos sonoros | A decidir na issue de áudio; o Templo Torto usa Earshot | `art/audio/` | `assets/audio/sfx/` |
| Música | A decidir na issue de áudio; o Templo Torto usa ACE-Step | pedido em texto, anotado aqui | `assets/audio/music/` |
| Logo e ícone | SVG gerado por script | `design/brand/` | `assets/ui/` |

## Lista de produção
Status: aprovado em 2026-12-25 (Lucas).

| ID | Nome | Tipo | Marco | Estado |
|---|---|---|---|---|
| A01 | Quatro amigos | personagem | fatia | a fazer |
| A02 | Carrinhos e peças | objeto | fatia | a fazer |
| A03 | Rua de casa | cenário | fatia | a fazer |
| A04 | Ladeira da escola | cenário | fatia | a fazer |
| A05 | Bola, balde e obstáculos | objeto | fatia | a fazer |
| A06 | Olinda | cenário | lançamento | a fazer |
| A07 | Ouro Preto | cenário | lançamento | a fazer |
| A08 | Montanha de neve | cenário | lançamento | a fazer |
| A09 | Vulcão | cenário | lançamento | a fazer |
| A10 | Páginas do caderno | ilustração | lançamento | a fazer |

## Origem e licença

| Arquivo | Autor / fonte | Licença | IA | Alterações |
|---|---|---|---|---|
| `design/brand/logo-*`, `design/brand/icone*` | Claude (IA), escolha de Lucas Stopinski | reservada, ver `LICENSE-ASSETS.md` | sim | nenhuma |
| `assets/ui/icone.png` | cópia de `design/brand/icone.png` | reservada, ver `LICENSE-ASSETS.md` | sim | nenhuma |
| `design/brand/fonte/GochiHand-Regular.ttf` | Gochi Hand, Google Fonts | SIL OFL 1.1 | não | nenhuma |
