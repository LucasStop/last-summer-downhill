# PRD: Últimas Férias (Last Summer Downhill)

Jogo de descida em carrinho de rolimã para 1 a 4 pessoas, sozinho, contra amigos ou todos no mesmo carrinho. Regras completas no [GDD](GDD.md).

Status: aprovado em 2026-12-25 (Lucas).

## Problem Statement
Jogos de corrida entre amigos quase sempre pedem reflexo de piloto e colocam cada um no seu carro. Quem joga pior fica para trás e desiste. E a lembrança de descer ladeira num carrinho feito em casa, comum no Brasil, quase não aparece em jogo com cuidado de visual e de história.

## Solution
Descidas de 2 a 3 minutos num carrinho de rolimã que perde peças e continua. Dá para descer sozinho, contra a turma do computador, contra amigos ou com todos no mesmo carrinho, cada um com uma função. São 6 ladeiras do bairro, do Brasil e da imaginação, costuradas pela história das últimas férias antes de um amigo se mudar.

## User Stories
Cada história tem critério de aceite, que vira teste ([TESTING.md](TESTING.md), Rastreabilidade). História com tela aparece em [../design/telas.md](../design/telas.md).

Marcos: "P" é o protótipo cinza; "V", as duas ladeiras do bairro completas, com arte; "L", o lançamento; "D", depois dele. Os critérios com números são proposta, como no GDD.

| ID | Marco | História | Critério de aceite (dado / quando / então) |
|---|---|---|---|
| US-01 | P | Como jogador, quero virar e frear um carrinho sem motor, para sentir a ladeira | Dado um carrinho na largada, quando a descida começa, então só a ladeira o acelera; abaixo de 3 m/s ele é empurrado com o pé; virar demais avisa antes de tombar |
| US-02 | P | Como jogador, quero perder uma peça no tombo e seguir, para o erro virar história | Dado um tombo, quando o carrinho levanta, então falta a próxima peça da ordem do GDD e o controle muda conforme a falta; sem rodas, ele volta ao último risco de giz com duas |
| US-03 | P | Como jogador, quero pegar peças na descida, para remendar o carrinho | Dado uma peça na rua, quando passo por ela, então a falta mais grave é consertada na hora e a peça fica guardada ao chegar; sem falta, ela só é guardada |
| US-04 | P | Como jogador, quero terminar mesmo com o carrinho destruído, para nunca ficar preso | Dado qualquer ladeira e dificuldade, quando desço com uma roda só, então chego ao fim; nenhum trecho para o carrinho |
| US-05 | P | Como jogador, quero descer sem internet, para jogar em qualquer lugar | Dado um computador sem internet, sem addon da Epic e sem credencial, quando abro uma ladeira, então desço da largada à chegada |
| US-06 | P | Como jogador, quero dividir um carrinho com amigos, cada um com uma função, para rir junto | Dado de 2 a 4 pessoas, quando a descida começa, então toda função tem exatamente um responsável; no tombo e no risco de giz elas trocam, com aviso; se alguém cai da conexão, as funções dele passam a outro na hora |
| US-07 | P | Como jogador, quero entrar na descida de um amigo com um código, para descer junto de casas diferentes | Dado dois computadores em redes diferentes, quando um cria a sala e o outro digita o código, então a descida começa sem mexer no roteador; com 100 ms de atraso, os dois veem a mesma ordem de chegada e as mesmas peças; quando um convidado cai, então a descida segue; quando quem hospeda sai, então todos veem o aviso em até 10 segundos |
| US-08 | V | Como jogador, quero bater e jogar bola ou balde d'água nos amigos, para bagunçar a corrida | Dado um objeto à vista na rua, quando o pego, então posso jogá-lo uma vez, em linha reta; quem é atingido só desequilibra; nenhum objeto persegue nem depende da posição na corrida |
| US-09 | V | Como jogador, quero montar, escolher ou sortear um carrinho, para descer do meu jeito | Dado as peças que tenho, quando monto, então vejo velocidade, curva e resistência mudarem; em todas as combinações, a diferença de tempo entre a melhor e a pior é de até 5%; sortear sempre dá um carrinho que funciona |
| US-10 | V | Como jogador, quero correr contra a turma controlada pelo computador, para ter disputa sozinho | Dado até três rivais, quando corro, então eles seguem as mesmas regras, podem tombar e não aceleram por estar atrás; todos chegam ao fim nas três dificuldades |
| US-11 | V | Como jogador, quero descer contra meu melhor tempo, para melhorar | Dado uma ladeira já descida, quando desço de novo, então vejo o fantasma da melhor descida e o tempo só é trocado se for menor |
| US-12 | V | Como jogador, quero fácil, médio e difícil, para ajustar o desafio | Dado a escolha antes da descida, quando mudo a dificuldade, então mudam só a força da batida que derruba, os obstáculos, as peças achadas e os rivais |
| US-13 | V | Como jogador, quero escolher um dos amigos, para me reconhecer na descida | Dado quatro personagens, quando escolho um, então só a aparência muda; duas pessoas não ficam com o mesmo; cada um se distingue por cor, símbolo e silhueta em imagem cinza |
| US-14 | V | Como jogador, quero que ladeiras, peças e tempos fiquem guardados, para continuar depois | Dado uma descida concluída, quando o jogo fecha no meio da gravação ou abre um arquivo de versão antiga, então o progresso anterior continua legível; arquivo de versão mais nova não é sobrescrito |
| US-15 | V | Como jogador, quero ajustar som, controles, texto e movimento, para jogar com conforto | Dado as opções, quando mudo algo e reabro o jogo, então a escolha continua valendo; tudo funciona só com teclado ou só com controle; com reduzir movimento, não há tremor nem linhas de velocidade |
| US-16 | V | Como jogador, quero descer a rua de casa e a ladeira da escola, para começar perto | Dado cada ladeira do bairro, quando desço no médio com um carrinho pronto, então a descida leva de 2 a 3 minutos e tem trecho próprio que a outra não tem |
| US-17 | L | Como jogador, quero descer Olinda e Ouro Preto, para reconhecer lugares do Brasil | Dado cada ladeira famosa, quando desço no médio com um carrinho pronto, então a descida leva de 2 a 3 minutos; quem conhece a cidade a reconhece numa captura sem o nome |
| US-18 | L | Como jogador, quero descer a montanha de neve e o vulcão, para entrar na imaginação da turma | Dado cada ladeira impossível, quando desço, então ela começa na rua de casa e se transforma sem parar a descida; no médio leva de 2 a 3 minutos; neve e lava mudam o piso com aviso |
| US-19 | L | Como jogador, quero acompanhar as últimas férias da turma, para querer a próxima ladeira | Dado cada ladeira concluída, quando sigo, então vejo uma cena de até 20 segundos, com texto, e a próxima abre, mesmo sem vencer; sozinho posso pular na hora, e em grupo ela pula quando todos aceitam |
| US-20 | L | Como quem joga, comprou ou instalou, quero pedir ajuda, avisar de erro ou mandar ideia, para o jogo melhorar | Dado o menu ou a pausa, quando escolho Fale com a gente, então o formulário abre no navegador com jogo e versão, e nada mais, no endereço; o contato é opcional e pede consentimento; sem navegador, a tela mostra o endereço para copiar |
| US-21 | L | Como jogador de Mac, Windows ou Linux, quero baixar e abrir sem ajuda, para jogar com qualquer amigo | Dado um computador limpo de cada sistema, quando sigo as instruções da página, então o jogo abre e entra na mesma sala que os outros dois |
| US-22 | D | Como jogador de fora do Brasil, quero jogar em inglês, para entender a história | Dado a opção de idioma, quando escolho inglês, então todo o texto aparece em inglês, com o nome e o logo Last Summer Downhill e um ícone próprio, sem a letra F |
| US-23 | D | Como jogador, quero escolher um controle mais livre ou mais travado, para dominar a descida | Dado a opção de controle, quando troco, então a ladeira e as regras continuam iguais, e o tempo fica guardado separado por tipo de controle |

## Implementation Decisions
- Godot 4.7.2 com GDScript tipado, com partes copiadas do Templo Torto: [ADR 0001](adr/0001-stack.md).
- O carrinho é conta própria, em passo fixo, e não veículo da engine: [ADR 0002](adr/0002-carrinho-e-rede.md).
- Sem servidor, banco de dados nem cadastro.
- Suporte pelo mesmo formulário dos seis jogos ([ARCHITECTURE](ARCHITECTURE.md)).

## Design Decisions
- Marca, cores e interface: [../DESIGN.md](../DESIGN.md) e [guia de marca](../design/brand/README.md).
- 3D retrô com textura em pixel e câmera em perspectiva. O `pixel_view.gd` do Templo Torto não serve, porque é para câmera ortográfica.
- Lançamento só em português. Todo texto já nasce em arquivo de tradução.

## Testing Decisions
- Estratégia por parte: [TESTING.md](TESTING.md).
- Os dois testes mais importantes: com uma roda só, toda ladeira chega ao fim; e nenhuma combinação de peças é mais de 5% melhor que outra.
- Se descer é gostoso, só gente jogando diz.

## Out of Scope
- Do lançamento: duas pessoas no mesmo computador, outros idiomas, recordes mundiais, controle avançado.
- Proposta: voz, jogar com desconhecidos, criador de ladeiras, celular e console.

## Medidas de sucesso (proposta)
- **Protótipo:** o agente testa no Mac e no Nitro, sozinho e com as duas máquinas na mesma sala, e tudo funciona. Quando o Lucas joga, o sinal bom é: ele quer descer de novo e frear não é chato. Se não, a ideia muda antes da arte. O teste com três pessoas foi adiado em 2026-12-26; o teste do Lucas não trava. A diversão que ninguém testou é um risco aceito.
- **Lançamento:** três pessoas de fora terminam as 6 ladeiras, uma em cada sistema, sem ajuda.

## Further Notes
- **Sucata GP** é do mesmo estúdio e também é corrida. A diferença precisa ser clara: aqui não há motor, volta, caixa de item nem nitro.
- **Tamanho:** seis descidas somam cerca de 15 minutos de ladeira. Com cenas, garagem e tombos, a primeira passada deve ficar perto de 30 minutos, abaixo da meta geral de 1 hora.

### Decisões da revisão
Valem desde a aprovação de 2026-12-25:
1. A primeira passada pela história dura perto de 30 minutos.
2. Quem se muda é a amiga que constrói os carrinhos, e o carrinho fica com a turma.
3. A turma vai a Olinda e Ouro Preto na Kombi do tio, com a distância tratada como piada.
4. A história pode ser jogada em grupo, cada um no seu carrinho ou todos no mesmo.
5. A ordem é rua de casa, ladeira da escola, montanha de neve, Olinda, Ouro Preto e vulcão.
6. O jogo é grátis por enquanto, como os outros cinco.
