# games-studio

Workspace per giochi CrazyGames. Ogni cartella in `games/` e `shared/` elencata in `.gitmodules` è un
sottomodulo, cioè una repository indipendente. L'elenco con le descrizioni è in `README.md`.

## Regole

- Non modificare il codice dentro un sottomodulo se non viene chiesto esplicitamente. Quelli in
  `shared/` sono fork di progetti di terzi: trattali come sola lettura.
- Se una cartella è vuota, esegui `scripts/submodules.sh init`.
- Prima di lavorare in un sottomodulo leggi il suo `CLAUDE.md`, `AGENTS.md` o `README.md`: comandi,
  build e convenzioni cambiano da progetto a progetto.
- Non copiare il codice di un gioco in questa repository e non riscrivere la cronologia dei sottomoduli.

## Modificare un gioco

1. I sottomoduli partono in stato "detached HEAD": entra nella cartella e passa a un branch prima di
   modificare.
2. Crea il commit e fai il push nella repository del gioco.
3. Solo dopo, registra il nuovo commit qui con `git add games/NOME`. Se il commit non è stato
   pubblicato, chi clona il workspace non riesce a scaricarlo.

## Aggiornare

`scripts/submodules.sh check | status | update [percorso]`. `update` non crea commit: controlla le
differenze e aggiorna solo ciò che serve.

## Scegliere gli strumenti

- Giochi Three.js: parti da `shared/threejs-game-skills/skills/threejs-game-director/SKILL.md`, che
  indica le altre skill da usare.
- JoltPhysics e recastnavigation sono in C++: nel browser serve una build WebAssembly.
- Terrain3D funziona solo in Godot 4 e la sua esportazione web è molto sperimentale.
- voxeltools è un plugin per Rhino/Grasshopper, non una libreria per giochi.
- Mantieni gli avvisi di licenza delle librerie incluse in un gioco pubblicato.
