# Estratégia de testes: Últimas Férias

Decisão de quais testes valem para cada parte do projeto. Catálogo de tipos e matriz default: `~/.claude/TESTES.md`. Partes definidas em [ARCHITECTURE.md](ARCHITECTURE.md). Estratégia aprovada pelo Lucas antes da implementação.

Status: aprovada em 2026-12-25 (Lucas).

## 1. Formato da suíte
- Formato: Pirâmide com protótipo jogável
- Por quê: Regras puras concentram o cálculo e são baratas de testar; física e rede pedem teste de cena e de duas instâncias; diversão e sensação de controle só gente jogando valida.

## 2. Testes por parte

Tipos possíveis: estático, unitário, componente, integração, API, contrato, E2E, aceitação, visual, desempenho, segurança, acessibilidade, migração.

| Parte | Risco principal | Tipos aplicados | Ferramenta | Roda em | Fora de escopo e motivo |
|---|---|---|---|---|---|
| Regras (`core/`) | Peça, função ou chegada erradas | estático, unitário | gdUnit4 | local, PR | |
| Dados (`data/`) | Ladeira que para o carrinho; peça que vence sempre | unitário | gdUnit4: `ladeira_test.gd` desce cada ladeira com uma roda, nas 3 dificuldades, e confere de 2 a 3 minutos com carrinho pronto; `garagem_test.gd` compara todas as combinações de peças | local, PR | Mede tempo e passagem; se é gostoso, o playtest diz |
| Cenas, personagens e rivais (`game/`) | Pista diferente da regra, rival travado | componente, integração | gdUnit4 scene runner; rivais descem cada ladeira sozinhos nas 3 dificuldades | PR | Sensação de velocidade fica com o playtest |
| Rede e salas (`net/`) | Chegada diferente, dois no volante, sala que não abre | integração, E2E | duas e quatro instâncias da Godot, 100 ms simulados, nos dois modos (`tests/e2e/two_players.sh`) | PR (local simulado), manual entre redes | Serviço real nunca roda no PR |
| Progresso e opções (`game/save/`) | Perda do arquivo, versão antiga | integração, migração | gdUnit4 com arquivo temporário e saves antigos de `tests/fixtures/` | local, PR | |
| Interface (`ui/`) | Divergência do protótipo, controle inacessível | componente, visual, acessibilidade | gdUnit4 scene runner; captura comparada à mão com o aprovado; checagem manual de contraste, teclas e movimento | PR, passada manual antes do lançamento | |
| Suporte | Dado pessoal no endereço, formulário fora do ar | componente, manual | gdUnit4 confere o endereço montado; envio real em janela anônima | PR, manual antes do lançamento | O serviço externo não entra no PR |
| Arte e áudio | Licença ausente, arquivo quebrado | estático, visual | carga de todos os arquivos; captura de tela comparada à mão | PR, manual | Gosto fica com gente |
| Desempenho | Queda de quadros | desempenho | monitores da Godot em máquina real | manual | CI não tem placa de vídeo |
| CI e exportação | Build não abre em um dos sistemas | smoke | `tests/export.sh` gera e confere os arquivos; o CI abre o de Linux sem janela | PR (exporta), lançamento (abre em máquina real) | |
| Diversão | Jogo correto e chato | aceitação, exploratório | playtest com roteiro | fim de cada marco | Não automatizável |

"Roda em": local (pré-commit ou sob demanda), PR (CI bloqueante), deploy (smoke pós-deploy), nightly (agendado).

## 3. Testes do projeto inteiro
- Estático: gdlint + gdformat + avisos de tipagem da Godot + gitleaks, no `lefthook.yml` e no CI.
- Smoke: o projeto importa sem erro e a cena principal abre sem janela, no CI. Antes do lançamento, o build abre em máquina real nos três sistemas.
- Regressão: a suíte completa roda em todo PR. Bug corrigido entra com teste que falha antes da correção, no mesmo PR.
- Aceitação: cada história do `PRD.md` tem ao menos um teste (ou checagem manual descrita) ligado ao critério de aceite. Mapa em [Rastreabilidade](#5-rastreabilidade).
- Exploratório: sessão de 30 a 60 minutos com gente jogando no fim de cada marco, com as perguntas da seção 13 do [GDD](GDD.md).
- Não funcionais: desempenho (monitores da Godot em máquina real; meta de 60 quadros por segundo no Mac M4 Pro e no Nitro), segurança (gitleaks + versão fixa e leitura de todo addon), acessibilidade (checagem manual: contraste, remapear teclas, reduzir movimento), compatibilidade (macOS Apple Silicon, Windows 11 e Linux x86_64).

## 4. Regras
- Cada teste no nível mais baixo que pega o defeito; sem repetir caso de borda entre níveis.
- Teste de regra de negócio nasce antes ou junto do código (TDD, `/tdd`).
- Dependência externa nunca é real nos testes automatizados de PR: usar fake, stub ou servidor de teste. Produção nunca.
- Dados de teste: arquivos fixos em `tests/fixtures/`, sem dado pessoal real.
- Flaky: corrigir ou quarentenar com issue em até 1 semana; nunca reexecutar até passar.
- Cobertura: todo arquivo de `core/` tem teste próprio (a Godot não mede linhas cobertas nesta stack). Cobertura é alarme, não meta.
- Teste visual/E2E de tela referencia o protótipo aprovado em `design/telas.md`.

## 5. Rastreabilidade

Critério completo no [PRD](PRD.md). Os arquivos de teste são planejados e ainda não existem.

| História (PRD) | Assunto | Teste(s) | Nível |
|---|---|---|---|
| US-01 | Descer e frear | `tests/core/carrinho_test.gd` | unitário |
| US-02 | Tombar e continuar | `tests/core/pecas_test.gd` | unitário |
| US-03 | Achar peças na rua | `tests/core/pecas_test.gd` | unitário |
| US-04 | Sempre dá para chegar | `tests/core/ladeira_test.gd` | unitário |
| US-05 | Jogar sozinho sem internet | `tests/game/solo_test.gd` | integração |
| US-06 | Todos no mesmo carrinho | `tests/core/funcoes_test.gd` | unitário |
| US-07 | Jogar com amigos pela internet | `tests/e2e/two_players.sh` e roteiro manual | E2E e manual |
| US-08 | Bater e atrapalhar | `tests/core/objetos_test.gd` | unitário |
| US-09 | Garagem | `tests/core/garagem_test.gd`, `tests/ui/garagem_test.gd` | unitário e componente |
| US-10 | Contra o computador | `tests/game/rivais_test.gd` | integração |
| US-11 | Contra o relógio | `tests/core/tempo_test.gd` | unitário |
| US-12 | Três dificuldades | `tests/core/dificuldade_test.gd` | unitário |
| US-13 | Quatro amigos | `tests/ui/amigos_test.gd` e revisão manual | componente e manual |
| US-14 | Progresso guardado | `tests/game/save_test.gd` | integração e migração |
| US-15 | Opções e acessibilidade | `tests/game/options_test.gd`, `tests/ui/options_test.gd` | integração e componente |
| US-16 | Ladeiras do bairro | `tests/core/ladeira_test.gd` e playtest | unitário e manual |
| US-17 | Ladeiras famosas | `tests/core/ladeira_test.gd` e playtest | unitário e manual |
| US-18 | Ladeiras impossíveis | `tests/core/ladeira_test.gd` e playtest | unitário e manual |
| US-19 | História das férias | `tests/core/historia_test.gd`, `tests/ui/cenas_test.gd` | unitário e componente |
| US-20 | Falar com a gente | `tests/ui/suporte_test.gd` e roteiro manual | componente e manual |
| US-21 | Baixar e abrir | roteiro manual | manual |
| US-22 | Versão em inglês | `tests/ui/texts_test.gd` | componente |
| US-23 | Controle avançado | a definir com a atualização | a definir |

## 6. Comandos

```bash
godot --headless --path . -s -d res://addons/gdUnit4/bin/GdUnitCmdTool.gd --ignoreHeadlessMode -a res://tests    # unitário + componente + integração
tests/e2e/two_players.sh    # E2E, a criar na issue rede-local
gdlint core net game ui tests && gdformat --check core net game ui tests    # estático
```

## 7. Pronto (Definition of Done) para PR
- [ ] Testes novos ou alterados cobrem a mudança no nível certo
- [ ] Suíte completa verde no CI
- [ ] Bug corrigido tem teste de regressão
- [ ] Tela nova ou alterada tem protótipo aprovado e teste (E2E/visual/a11y) conforme a tabela da seção 2
- [ ] Este arquivo atualizado se a estratégia mudou
