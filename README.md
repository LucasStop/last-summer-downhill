# Últimas Férias

Jogo de descida em carrinho de rolimã para 1 a 4 pessoas, sozinho, contra amigos ou todos no mesmo carrinho. Em inglês, Last Summer Downhill. Do estúdio Draft Take.

Estado: protótipo cinza em andamento. Já dá para descer sozinho qualquer das seis ladeiras provisórias.

```bash
godot --path . -- --ladeira=olinda --dificuldade=facil   # A e D viram, S ou Espaço freia, Esc pausa
godot --path . -- --piloto                                # o computador desce sozinho
godot --path . -- --host --jogadores=2                    # rede local; no outro: --entrar=IP
godot --path . -- --online --jogadores=2                  # pela Epic; no outro: --online --codigo=ABCDE
```

Online precisa do addon da Epic (`addons/epic-online-services-godot/download.sh`) e do cadastro no `.env`. Para gerar builds com o cadastro dentro, só para teste: `tests/build_online.sh`.

## Documentação
| Documento | Para quê |
|---|---|
| [docs/GDD.md](docs/GDD.md) | Regras, ladeiras, peças, personagens e números |
| [docs/PRD.md](docs/PRD.md) | Problema, solução, histórias e critérios de aceite |
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | Partes do sistema, dados, segurança, deploy |
| [docs/TESTING.md](docs/TESTING.md) | Testes por parte, comandos e definição de pronto |
| [docs/adr/](docs/adr/) | Decisões de arquitetura |
| [DESIGN.md](DESIGN.md) | Design system (tokens, componentes, regras) |
| [design/telas.md](design/telas.md) | Telas, protótipos e status de aprovação |

Perfil: jogo · Stack: Godot 4.7.2 (GDScript tipado)

## Requisitos
- Godot 4.7.2
- [uv](https://docs.astral.sh/uv/), [lefthook](https://lefthook.dev) e [gitleaks](https://github.com/gitleaks/gitleaks) 8.30.1 para as checagens. Sem o gitleaks, o hook barra todo commit.

## Começando
```bash
uv tool install --python 3.11 gdtoolkit==4.8.0 && lefthook install
cp .env.example .env   # só para jogar online; nunca commitar .env
godot --path .
```

## Testes
```bash
tests/run.sh                     # suíte do gdUnit4, sem janela
tests/export.sh Linux            # ou macOS, Windows; precisa dos modelos de exportação da Godot 4.7.2
gdlint core net game ui tests && gdformat --check core net game ui tests
```
Detalhes em [docs/TESTING.md](docs/TESTING.md).

## Contribuindo
- Trabalho começa numa issue; branch criada pela issue (`N-slug`).
- PR com `Closes #N`, título em Conventional Commits (`tipo(escopo): resumo`).
- UI: protótipo aprovado em `design/telas.md` antes de implementar.

## Licença
Código sob MIT: [LICENSE](LICENSE). Arte, marca e nome são reservados: [LICENSE-ASSETS.md](LICENSE-ASSETS.md).
