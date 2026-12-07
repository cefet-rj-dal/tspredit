# Planejamento — tspredit

Somente o que vem a seguir. O pacote R `tspredit` (predição de séries temporais do ecossistema
DAL) tem port Python público `pytspredit`, que espelha suas classes (ver
`../../pytspredit/develop/parity.md`). Ao concluir um passo, registrar no histórico e
atualizar este arquivo.

**Estado de partida:** `tspredit` **2.0.767** (em `origin/main`), com `UFCIRJ` como instituição;
os plots de séries temporais passaram a ser de responsabilidade do `(py)tspredit`, exemplos
reestruturados e paridade R↔Python validada família a família junto do `pytspredit`.

## Pendente

- **Endurecimento de paridade:** re-evidenciar sob seed/regime-concordante os vereditos ainda
  asseridos — RNG do augmentation e RNG das folds do tuning (`ts_tune` / `ts_integtune`) — casado
  com o `pytspredit` (ver `../../pytspredit/develop/parity.md` §8).
- **Submissão ao CRAN** (Eduardo faz): `tspredit 2.0.767`, 0E/0W com NOTEs benignos.

## Regras permanentes

- Bug em qualquer lado (R ou Python): localizar nos dois; pedir confirmação antes de corrigir.
- Documentação justa: teoria + referência ao paper/autor original por classe; onde o Python é
  canônico, a atribuição reflete isso. Sem alfinetadas na doc — remoção de dependência vai na
  mensagem de commit.
- Mesma entrada/split/seed nos dois lados; tolerância ligada ao mecanismo (exato quando há porte
  fiel; aproximado só com evidência). "Reference não é verdade": paridade é concordância depois
  dos dois certos.
- Trabalhar em `main`, sem branches órfãs.
- `devtools::document()` regenera `NAMESPACE`/`man`; rodar R de arquivo `.R` via `Rscript --vanilla`.
- Instalação a partir do GitHub pelo padrão `pak` (`pak::pak("cefet-rj-dal/tspredit")`).
- **Autoridade de documentação e paridade:** a documentação normativa de paridade
  (`../../pydaltoolbox/develop/parity.md` + `../../pytspredit/develop/parity.md`) e de
  documentação/auditoria (`../../pytspredit/develop/documentation_authority.md`) é governada pela
  versão em Python.
- **Versionamento conduzido pelo Python (Boeing):** o pacote Python (`pytspredit`) lidera a
  sequência Boeing (sempre ao menos uma sequência à frente do R, salvo quando já adiante). A cada
  atualização do R no CRAN, a versão R sobe para igualar a versão Python vigente; o próximo avanço
  volta a iniciar no Python.
- Não publicar no CRAN, commitar ou fazer push sem autorização explícita do Eduardo.
