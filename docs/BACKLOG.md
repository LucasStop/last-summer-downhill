# Backlog: Últimas Férias

Fonte das issues iniciais. `~/.claude/templates/criar-issues.sh` lê este arquivo e cria uma issue por bloco `## `. Depois de criadas, a issue no GitHub é a fonte e este arquivo vira histórico.

Formato do bloco: `## título`, linhas de metadado (`id:`, `labels:`, `pai:` vira sub-issue, `depende:` vira "bloqueada por") e corpo em Markdown.

Status: Aprovado em 2026-12-25 (Lucas).

## epic: Fundação
id: fundacao
labels: epic

Base do projeto antes do protótipo: esteira, contas externas e projeto vazio.

## epic: MVP
id: mvp
labels: epic
depende: fundacao

Protótipo cinza, ladeiras do bairro completas com arte e lançamento das 6 ladeiras com a história.

## epic: Depois do lançamento
id: depois
labels: epic
depende: mvp

Versão em inglês e controle avançado. Novas histórias entram aqui.

## chore(ci): esteira de CI e lefthook rodando
id: ci
labels: fundacao
pai: fundacao

Rodar cada passo do CI localmente, `lefthook install`, ligar o CI no GitHub e marcar como obrigatório.

Aceite: PR de teste passa no CI; commit com segredo é barrado pelo hook.

## chore(net): cadastro do jogo na Epic
id: epic-cadastro
labels: fundacao
pai: fundacao

O Lucas cria o produto na Epic e guarda as credenciais fora do git. O repositório recebe só os nomes das variáveis.

Aceite: `.env.example` com os nomes; sala criada em teste local.

## chore(suporte): ligar o jogo ao formulário comum
id: formulario
labels: fundacao
pai: fundacao

O formulário é o mesmo dos seis jogos, criado na issue de suporte do Palco Abaixo. Aqui entra só o nome do jogo e o endereço.

Aceite: resposta de teste chega com Últimas Férias e a versão.

## chore(build): projeto vazio exportado para os três sistemas
id: esqueleto
labels: prototipo
pai: mvp
depende: ci

Criar `project.godot`, pastas, gdUnit4 e `export_presets.cfg`, copiando do Templo Torto o que a arquitetura lista. Conferir de novo as versões do ADR 0001 antes de instalar.

Aceite: os três arquivos saem do CI e abrem em máquina real.

## feat(net): dois jogadores com atraso simulado no mesmo Mac
id: rede-local
labels: prototipo
pai: mvp
depende: us-02

Dois carrinhos que se batem e um carrinho dividido por dois, a 100 ms, conforme o ADR 0002.

Aceite: os critérios do ADR 0002 cumpridos em cinco descidas seguidas; resultado registrado nele.

## test(playtest): protótipo cinza com gente jogando
id: playtest
labels: prototipo
pai: mvp
depende: us-04, us-05, us-06, us-07

Roteiro com as perguntas da seção 13 do GDD, sozinho, em dupla e em quatro no mesmo carrinho.

Aceite: respostas registradas e decisão do Lucas: seguir, mudar ou parar.

## docs(design): prototipar e aprovar as telas
id: telas
labels: fatia-vertical, design
pai: mvp
depende: playtest

Um protótipo por tela de `design/telas.md`, com os tokens do `DESIGN.md`.

Aceite: toda tela do lançamento com protótipo e data de aprovação.

## feat(ui): menu, sala, HUD, chegada e pausa
id: interface
labels: fatia-vertical, design
pai: mvp
depende: telas, us-06, us-07, us-11, us-12

Telas T01 a T03, T05, T06, T09 e T11 no lugar dos textos e atalhos do protótipo. As outras telas ficam nas próprias histórias.

Aceite: cada tela igual ao protótipo aprovado, usável só com teclado ou só com controle; sala criada e acessada por código sem linha de comando.

## docs(assets): teste de arte da rua de casa
id: arte
labels: fatia-vertical, design
pai: mvp
depende: playtest

Um personagem, um carrinho e 100 metros de rua na Godot, em perspectiva e em movimento.

Aceite: vídeo curto e capturas em três tamanhos de janela aprovados pelo Lucas, sem tremor que canse a vista.

## feat(audio): som e música do lançamento
id: audio
labels: lancamento
pai: mvp
depende: us-17, us-18

Rolimã por tipo de piso e por roda que falta, avisos de obstáculo e música das cenas, com origem em `docs/ASSETS.md`.

Aceite: toda ação importante tem som e equivalente visual.

## US-01: descer e frear
id: us-01
labels: feature, prototipo
pai: mvp
depende: esqueleto

Como jogador, quero virar e frear um carrinho sem motor, para sentir a ladeira.

Aceite: Dado um carrinho na largada, quando a descida começa, então só a ladeira o acelera; abaixo de 3 m/s ele é empurrado com o pé; virar demais avisa antes de tombar.

## US-02: tombar e continuar
id: us-02
labels: feature, prototipo
pai: mvp
depende: us-01

Como jogador, quero perder uma peça no tombo e seguir, para o erro virar história.

Aceite: Dado um tombo, quando o carrinho levanta, então falta a próxima peça da ordem do GDD e o controle muda conforme a falta; sem rodas, ele volta ao último risco de giz com duas.

## US-03: achar peças na rua
id: us-03
labels: feature, prototipo
pai: mvp
depende: us-02

Como jogador, quero pegar peças na descida, para remendar o carrinho.

Aceite: Dado uma peça na rua, quando passo por ela, então a falta mais grave é consertada na hora e a peça fica guardada ao chegar; sem falta, ela só é guardada.

## US-04: sempre dá para chegar
id: us-04
labels: feature, prototipo
pai: mvp
depende: us-02

Como jogador, quero terminar mesmo com o carrinho destruído, para nunca ficar preso.

Aceite: Dado qualquer ladeira e dificuldade, quando desço com uma roda só, então chego ao fim; nenhum trecho para o carrinho.

## US-05: jogar sozinho sem internet
id: us-05
labels: feature, prototipo
pai: mvp
depende: us-01

Como jogador, quero descer sem internet, para jogar em qualquer lugar.

No protótipo, a ladeira abre direto, sem menu.

Aceite: Dado um computador sem internet, sem addon da Epic e sem credencial, quando abro uma ladeira, então desço da largada à chegada.

## US-06: todos no mesmo carrinho
id: us-06
labels: feature, prototipo
pai: mvp
depende: us-03, rede-local

Como jogador, quero dividir um carrinho com amigos, cada um com uma função, para rir junto.

No protótipo, a função de cada um aparece em texto simples. A tela vem na issue `interface`.

Aceite: Dado de 2 a 4 pessoas, quando a descida começa, então toda função tem exatamente um responsável; no tombo e no risco de giz elas trocam, com aviso; se alguém cai da conexão, as funções dele passam a outro na hora.

## US-07: jogar com amigos pela internet
id: us-07
labels: feature, prototipo
pai: mvp
depende: rede-local, epic-cadastro

Como jogador, quero entrar na descida de um amigo com um código, para descer junto de casas diferentes.

No protótipo, criar e entrar na sala é por argumento de linha de comando, sem tela. A tela da sala vem na issue `interface`.

Aceite: Dado dois computadores em redes diferentes, quando um cria a sala e o outro digita o código, então a descida começa sem mexer no roteador; com 100 ms de atraso, os dois veem a mesma ordem de chegada e as mesmas peças; quando um convidado cai, então a descida segue; quando quem hospeda sai, então todos veem o aviso em até 10 segundos.

## US-08: bater e atrapalhar
id: us-08
labels: feature, fatia-vertical
pai: mvp
depende: us-07

Como jogador, quero bater e jogar bola ou balde d'água nos amigos, para bagunçar a corrida.

Aceite: Dado um objeto à vista na rua, quando o pego, então posso jogá-lo uma vez, em linha reta; quem é atingido só desequilibra; nenhum objeto persegue nem depende da posição na corrida.

## US-09: garagem
id: us-09
labels: feature, fatia-vertical
pai: mvp
depende: us-03, telas

Como jogador, quero montar, escolher ou sortear um carrinho, para descer do meu jeito.

Aceite: Dado as peças que tenho, quando monto, então vejo velocidade, curva e resistência mudarem; em todas as combinações, a diferença de tempo entre a melhor e a pior é de até 5%; sortear sempre dá um carrinho que funciona.

## US-10: contra o computador
id: us-10
labels: feature, fatia-vertical
pai: mvp
depende: us-04

Como jogador, quero correr contra a turma controlada pelo computador, para ter disputa sozinho.

Aceite: Dado até três rivais, quando corro, então eles seguem as mesmas regras, podem tombar e não aceleram por estar atrás; todos chegam ao fim nas três dificuldades.

## US-11: contra o relógio
id: us-11
labels: feature, fatia-vertical
pai: mvp
depende: us-04

Como jogador, quero descer contra meu melhor tempo, para melhorar.

Aceite: Dado uma ladeira já descida, quando desço de novo, então vejo o fantasma da melhor descida e o tempo só é trocado se for menor.

## US-12: três dificuldades
id: us-12
labels: feature, fatia-vertical
pai: mvp
depende: us-04, us-10

Como jogador, quero fácil, médio e difícil, para ajustar o desafio.

Aceite: Dado a escolha antes da descida, quando mudo a dificuldade, então mudam só a força da batida que derruba, os obstáculos, as peças achadas e os rivais.

## US-13: quatro amigos
id: us-13
labels: feature, fatia-vertical
pai: mvp
depende: telas

Como jogador, quero escolher um dos amigos, para me reconhecer na descida.

Aceite: Dado quatro personagens, quando escolho um, então só a aparência muda; duas pessoas não ficam com o mesmo; cada um se distingue por cor, símbolo e silhueta em imagem cinza.

## US-14: progresso guardado
id: us-14
labels: feature, fatia-vertical
pai: mvp
depende: us-09, us-11

Como jogador, quero que ladeiras, peças e tempos fiquem guardados, para continuar depois.

Aceite: Dado uma descida concluída, quando o jogo fecha no meio da gravação ou abre um arquivo de versão antiga, então o progresso anterior continua legível; arquivo de versão mais nova não é sobrescrito.

## US-15: opções e acessibilidade
id: us-15
labels: feature, fatia-vertical
pai: mvp
depende: telas

Como jogador, quero ajustar som, controles, texto e movimento, para jogar com conforto.

Aceite: Dado as opções, quando mudo algo e reabro o jogo, então a escolha continua valendo; tudo funciona só com teclado ou só com controle; com reduzir movimento, não há tremor nem linhas de velocidade.

## US-16: ladeiras do bairro
id: us-16
labels: feature, fatia-vertical
pai: mvp
depende: us-04, arte

Como jogador, quero descer a rua de casa e a ladeira da escola, para começar perto.

Aceite: Dado cada ladeira do bairro, quando desço no médio com um carrinho pronto, então a descida leva de 2 a 3 minutos e tem trecho próprio que a outra não tem.

## US-17: ladeiras famosas
id: us-17
labels: feature, lancamento
pai: mvp
depende: us-16

Como jogador, quero descer Olinda e Ouro Preto, para reconhecer lugares do Brasil.

Aceite: Dado cada ladeira famosa, quando desço no médio com um carrinho pronto, então a descida leva de 2 a 3 minutos; quem conhece a cidade a reconhece numa captura sem o nome.

## US-18: ladeiras impossíveis
id: us-18
labels: feature, lancamento
pai: mvp
depende: us-16

Como jogador, quero descer a montanha de neve e o vulcão, para entrar na imaginação da turma.

Aceite: Dado cada ladeira impossível, quando desço, então ela começa na rua de casa e se transforma sem parar a descida; no médio leva de 2 a 3 minutos; neve e lava mudam o piso com aviso.

## US-19: história das férias
id: us-19
labels: feature, lancamento
pai: mvp
depende: us-17, us-18, telas

Como jogador, quero acompanhar as últimas férias da turma, para querer a próxima ladeira.

Aceite: Dado cada ladeira concluída, quando sigo, então vejo uma cena de até 20 segundos, com texto, e a próxima abre, mesmo sem vencer; sozinho posso pular na hora, e em grupo ela pula quando todos aceitam.

## US-20: falar com a gente
id: us-20
labels: feature, lancamento
pai: mvp
depende: telas, formulario

Como quem joga, comprou ou instalou, quero pedir ajuda, avisar de erro ou mandar ideia, para o jogo melhorar.

Aceite: Dado o menu ou a pausa, quando escolho Fale com a gente, então o formulário abre no navegador com jogo e versão, e nada mais, no endereço; o contato é opcional e pede consentimento; sem navegador, a tela mostra o endereço para copiar.

## US-21: baixar e abrir
id: us-21
labels: feature, lancamento
pai: mvp
depende: us-05, us-06, us-08, us-12, us-13, us-14, us-15, us-19, us-20, interface, audio, loja

Como jogador de Mac, Windows ou Linux, quero baixar e abrir sem ajuda, para jogar com qualquer amigo.

Aceite: Dado um computador limpo de cada sistema, quando sigo as instruções da página, então o jogo abre e entra na mesma sala que os outros dois.

## US-22: versão em inglês
id: us-22
labels: feature, depois-do-lancamento
pai: depois
depende: us-21

Como jogador de fora do Brasil, quero jogar em inglês, para entender a história.

Aceite: Dado a opção de idioma, quando escolho inglês, então todo o texto aparece em inglês, com o nome e o logo Last Summer Downhill e um ícone próprio, sem a letra F.

## US-23: controle avançado
id: us-23
labels: feature, depois-do-lancamento
pai: depois
depende: us-21

Como jogador, quero escolher um controle mais livre ou mais travado, para dominar a descida.

Aceite: Dado a opção de controle, quando troco, então a ladeira e as regras continuam iguais, e o tempo fica guardado separado por tipo de controle.

## docs(loja): página, capa e imagens da loja
id: loja
labels: lancamento, design
pai: mvp
depende: us-19, arte

Capa com o logo sobre arte do jogo, imagem com os quatro no mesmo carrinho, texto da página, instruções para abrir, aviso de privacidade e declaração de uso de IA.

Aceite: página completa em rascunho, aprovada pelo Lucas antes de publicar.

Mídia e divulgação (GIFs, banner, trailer, miniatura, devlog e conferência) seguem `docs/PUBLISH.md` da pasta `draft-take` do estúdio, fora deste repositório.
