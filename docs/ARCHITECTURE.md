# Arquitetura: Últimas Férias

Visão das partes do sistema e de como se conectam. Cada parte aqui ganha uma linha em [TESTING.md](TESTING.md). Decisões difíceis de reverter viram ADR em [adr/](adr/). Telas em [../design/telas.md](../design/telas.md).

Status: aprovado em 2026-12-25 (Lucas).

## 1. Contexto
- **O que o sistema faz:** jogo de descida para computador. Sozinho, roda sem internet. Online, uma pessoa hospeda e até três entram. Regras no [GDD](GDD.md).
- **Quem usa e quem integra:** jogadores; Epic Online Services (EOS) para salas; um formulário externo para suporte; loja de jogos.
- **Restrições:** orçamento zero até a Steam, uma pessoa desenvolvendo, repositório público, Mac, Windows e Linux.

## 2. Partes do sistema

| Parte | Responsabilidade | Tecnologia | Pasta | Depende de | Dado sensível? |
|---|---|---|---|---|---|
| Regras | Carrinho, peças, funções, objetos, tempo, história | GDScript puro, sem nó de cena | `core/` | nada | não |
| Dados | Ladeiras, peças, dificuldades | Recursos `.tres` em texto | `data/` | Regras | não |
| Partida | Pista, personagens, rivais, câmera, efeitos | Cenas da Godot | `game/` | Regras, Dados, Rede | não |
| Rede | Criar e entrar em sala, transportar mensagens, avisar queda | Multiplayer da Godot, netfox, ENet, EOSG | `net/` | EOS | identificador do aparelho, IP |
| Interface | Menu, garagem, sala, HUD, chegada, cenas, opções | `Control`, textos em `ui/texts.csv` | `ui/` | Rede, Regras, Progresso | não |
| Progresso e opções | Ler e gravar arquivos locais, converter versão antiga | JSON e `ConfigFile` | `game/save/` | Regras | não |
| Suporte | Abrir o formulário no navegador, com jogo e versão | `OS.shell_open` | `ui/` | formulário externo | contato, só se a pessoa quiser |
| Arte e áudio | Originais e arquivos prontos | ver [ASSETS](ASSETS.md) | `art/`, `assets/` | | não |
| CI e exportação | Verificar e gerar os três builds | GitHub Actions | `.github/` | Godot | credenciais em secrets |

Não existem: servidor próprio, API, banco de dados, contas e tarefas agendadas.

### O que vem do Templo Torto
Copiado, sem biblioteca comum: `game/controls.gd`, `game/save/`, `net/session.gd`, `net/eos.gd`, `ui/ui_kit.gd`, tela de opções, `tests/run.sh` e `tests/export.sh`. Conferir na cópia o que era só do templo.

No projeto vazio (issue `esqueleto`) entraram `tests/run.sh`, `tests/export.sh`, a base do `project.godot` e do `export_presets.cfg`. Na US-05 entrou `game/controls.gd`, sem mouse e com o gatilho para frear. Na `rede-local` entraram `net/session.gd` (sem mudança, só a porta) e o `udp_proxy.py` dos testes. Na US-07 entraram `net/eos.gd` (sala "ferias"), o `download.sh` do EOSG e os testes de `tests/net/`. O resto chega com a história que usa: save na US-14, ui_kit e opções na US-15.

## 3. Diagrama

```mermaid
flowchart LR
  UI[ui/ menu, garagem, sala, HUD] --> G[game/ partida]
  UI --> N[net/ sala e transporte]
  UI -->|abre no navegador| F[Formulário de suporte]
  G --> C[core/ regras puras]
  G --> D[(data/ ladeiras, peças e tempos)]
  G --> N
  G --> S[(user:// progresso e opções)]
  N -->|teste local| E[ENet]
  N -->|online| O[EOS]
```

Regra de dependência: `core/` não conhece ninguém. Só `net/` conhece ENet e EOS.

## 4. Fluxos principais

### Sozinho (US-05)
A mesma descida roda com um anfitrião local e nenhum convidado. Nada de `net/eos.gd` é carregado: a cena só o carrega pelo caminho, com `--online`. Falta de internet, de cadastro ou do addon não impede jogar.

### Descida (US-01 a US-04)
1. A ladeira é uma linha central com largura, inclinação e piso por trecho, em `data/`.
2. A cada passo fixo, `core/` calcula velocidade, posição ao longo da linha, desvio lateral e equilíbrio.
3. A cena desenha o resultado. Pulo, faísca e poeira são só visuais.
4. Obstáculos e peças têm posição na linha, então o teste desce a ladeira inteira sem abrir cena.

### Online, cada um no seu (US-07 e US-08)

| Dado | Quem calcula | O que trafega |
|---|---|---|
| O próprio carrinho | Cada um prevê o seu; quem hospeda corrige | Comandos e estado |
| Batida entre carrinhos, objeto jogado, peça pega | Quem hospeda | Mensagem confiável |
| Rivais do computador | Quem hospeda, com `core/` | Estado |
| Ordem de chegada e tempo | Quem hospeda, em passos da simulação | Mensagem confiável |
| Poeira, faísca, som | Cada computador | Nada |

### Como a rede foi montada (issue `rede-local`)
- `game/partida.gd` é um nó só com todos os carrinhos da descida. O netfox guarda e volta no tempo o estado de todos juntos (`Descida.salvar`), e quem hospeda decide as batidas dentro do mesmo passo, com `core/corrida.gd`.
- Cada pessoa tem um `game/comando.gd`, que é dela. Com a previsão ligada, cada computador simula todos os carrinhos com o último comando que recebeu de cada um, e quem hospeda corrige.
- No protótipo não há tela de sala: `--host --jogadores=2` e `--entrar=endereço`, com `--junto` para todos no mesmo carrinho.

### Online, todos no mesmo carrinho (US-06)
Cada pessoa envia só o comando da própria função. Quem hospeda junta tudo e calcula o carrinho. Os outros preveem o carrinho com o próprio comando na hora e o último comando recebido dos colegas. A troca de função é decidida por quem hospeda e vale a partir de um passo combinado, para não haver dois no volante. Motivos no [ADR 0002](adr/0002-carrinho-e-rede.md).

### Suporte (US-20)
1. O botão "Fale com a gente" fica no menu e na pausa.
2. Ele abre o formulário no navegador. O endereço leva só o nome do jogo e a versão.
3. O formulário pede tipo (ajuda, erro ou ideia) e mensagem. Contato é opcional, com caixa de consentimento.
4. Se o navegador não abrir, a tela mostra o endereço para copiar.

**Ferramenta: [Tally](https://tally.so).** Vale para os seis jogos, com um formulário só. Conferido em 2026-12-25 nas páginas da empresa:

| Critério | Tally, plano grátis | Google Forms |
|---|---|---|
| Quem responde precisa de conta | Não; resposta enviada sem login em 2026-12-26 | Relatos de pedido de login; anexo exige conta Google |
| Limite de respostas | Sem limite no [uso normal](https://tally.so/help/fair-use-policy) (referência: 50 mil por mês) | não conferido |
| Jogo e versão pelo endereço | [Campo oculto, grátis](https://tally.so/help/hidden-fields) | não conferido |
| Exportar e apagar | [Sim, à mão](https://tally.so/help/gdpr); apagar sozinho por prazo só no plano pago | não conferido |
| Onde ficam os dados | Europa, criptografados | não conferido |

**Endereço:** `https://tally.so/r/OQ0x98?game=last-summer-downhill&version=<versão>`. Os campos ocultos são `game` (sempre `last-summer-downhill`) e `version` (a versão do jogo, por exemplo `0.1.0`).

O formulário está na conta do Lucas. O endereço fica em um único lugar do código, para trocar de ferramenta sem mexer no resto.

## 5. Dados

| Dado | Onde | Observação |
|---|---|---|
| Partida em andamento | Memória de quem hospeda | Some ao fim |
| Progresso | `user://ferias.json` | Número de versão; ladeiras abertas, melhor tempo e fantasma, peças e carrinho montado |
| Opções | `user://options.cfg` | Valor inválido volta ao padrão |
| Salas | EOS | Somem quando esvaziam |
| Mensagens de suporte | Ferramenta do formulário | Fora do jogo |

- **Gravação segura:** arquivo temporário, cópia `.bak`, troca. Se o principal não abrir, usa a cópia.
- **Versão:** mudança de formato leva função de conversão e teste com arquivo antigo.

## 6. Segurança e privacidade
- **Autenticação:** sem cadastro. A EOS usa um identificador anônimo do aparelho, só no modo online.
- **Mensagem da rede não é confiável:** quem hospeda valida remetente, tipo, tamanho e limites. Nenhum objeto da Godot é lido da rede.
- **Segredos:** nomes em `.env.example`, valores fora do git. O que vai dentro do jogo pode ser extraído, então a política do cliente na EOS recebe só o necessário para salas. Este jogo tem cadastro próprio na Epic, feito pelo Lucas.
- **LGPD, no suporte:** contato opcional, usado só para responder; aviso de privacidade no formulário; apagar a pedido e, à mão, depois de 12 meses. Não pedir idade, documento, nome completo nem anexo.
- **LGPD, no online:** a página do jogo informa que o IP e o identificador do aparelho passam pela Epic e que, em conexão direta, participantes da sala podem descobrir o IP uns dos outros.
- **Addons:** versão fixa e leitura antes de instalar.

## 7. Ambientes e deploy
- **Ambientes:** local com ENet, teste com EOS, lançamento. Não há servidor web nem porta local fixa.
- **Distribuição:** grátis por enquanto; a loja é definida na issue `loja`. Voltar atrás é publicar de novo a versão anterior.
- **Mac e Windows:** sem assinatura paga, o sistema avisa ao abrir. As instruções ficam na página.

## 8. Qualidade e operação
- **Testes:** [TESTING.md](TESTING.md).
- **Diagnóstico:** log local, sem envio automático, sem código de sala nem IP.
- **Metas:** 60 quadros por segundo no Mac M4 Pro e no Nitro; jogável com 100 ms de atraso; build de até 300 MB.

## 9. Riscos

| Risco | Impacto | Resposta |
|---|---|---|
| Quem vira o carrinho dividido sente atraso | O modo mais original não funciona | Medir a 100 ms no protótipo, antes de qualquer arte |
| Função de frear ou segurar ser chata | Três pessoas entediadas | Perguntas 3 e 4 do playtest; juntar funções antes de criar mais |
| Ficar igual ao Sucata GP | Dois jogos disputando o mesmo público | Sem motor, volta, caixa de item e nitro |
| Pixel tremer em perspectiva | Imagem cansa a vista | Teste de arte em movimento; textura com filtro de distância; opção de resolução maior |
| Enjoo por velocidade e tombo | Pessoa para de jogar | Câmera não gira no tombo; reduzir movimento |
| Uma combinação de peças vencer sempre | Garagem perde a graça | Teste com todas as combinações |
| História, solo e dois modos online no primeiro dia | Prazo longo | Ladeiras do bairro completas antes das outras quatro |
| Serviço da Epic mudar ou cair | Online para | Solo não depende dele; `net/` isolado |

## 10. Decisões (ADR)

| ADR | Decisão | Status |
|---|---|---|
| [0001](adr/0001-stack.md) | Godot 4.7.2 e as ferramentas do Templo Torto | aceita |
| [0002](adr/0002-carrinho-e-rede.md) | Carrinho em conta própria sobre a linha da ladeira, decidido por quem hospeda | aceita |
