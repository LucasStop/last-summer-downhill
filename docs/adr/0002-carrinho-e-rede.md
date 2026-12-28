# ADR 0002: Carrinho e rede

- Status: aceita, aprovada em 2026-12-25 (Lucas)
- Data: 2026-12-25

## Contexto
O carrinho é rápido, perde peças e pode ser dirigido por uma pessoa ou por quatro ao mesmo tempo, cada uma num computador. A física da engine não garante resultado igual em computadores diferentes, e o veículo pronto dela supõe motor e quatro rodas inteiras.

## Decisão
1. O carrinho é conta de `core/`, em passo fixo: posição ao longo da linha da ladeira, desvio lateral, velocidade e equilíbrio.
2. Peça que falta muda números dessa conta. Não há corpo solto valendo para a regra.
3. Quem hospeda decide batida, peça, objeto, troca de função e chegada.
4. Cada um prevê o próprio carrinho. No carrinho dividido, todos preveem o mesmo, com o próprio comando na hora.
5. A correção é suavizada na imagem, nunca na conta.
6. A física da engine fica para efeito visual, como a peça que sai rolando.

## Alternativas consideradas
- **Veículo da engine (`VehicleBody3D`):** pronto, mas instável com roda faltando e difícil de prever em rede.
- **Corpo rígido livre:** tombos mais engraçados, mas impossível garantir que toda descida chega ao fim.
- **No carrinho dividido, só quem hospeda calcula:** mais simples, mas quem vira sentiria o atraso inteiro.

## Como confirmar
Protótipo cinza a 100 ms, em cinco descidas seguidas de cada modo. Aprovado quando a correção não passa de 0,5 m fora de batida e tombo, e a ordem de chegada é a mesma nos dois computadores. Se o carrinho dividido falhar, a função de virar fica com quem hospeda até a próxima ideia, com aprovação do Lucas.

### Resultado (2026-12-28)
Rodado com `tests/e2e/two_players.sh cinco` na rua de casa, dois Godot na mesma máquina, 50 ms de atraso em cada sentido (100 ms ida e volta) e pilotos com ruído. Aprovado.

| Modo | Descidas | Tempo | Batidas | Maior correção | Mesma ordem nos dois |
|---|---|---|---|---|---|
| Cada um no seu | 5 | 222,7 a 224,6 s | 0 | 0,000 m | sim |
| Cada um no seu, se batendo | 5 | 224,4 a 225,6 s | 19 a 64 | 0,000 m | sim |
| Todos no mesmo carrinho | 5 | 222,4 a 223,9 s | 0 | 0,000 m | sim |

A queda do convidado no meio da descida, nos dois modos, deixou quem hospeda seguir até a chegada. Falta o mesmo teste entre o Mac e o Nitro na mesma sala (#9).

## Consequências
- **Positivas:** descida inteira testável sem cena; fantasma e rivais usam a mesma conta.
- **Negativas:** o carrinho não sai da linha para explorar; o tombo precisa de animação boa para parecer solto.
