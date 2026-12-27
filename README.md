# games-studio

Workspace centralizzato per lo sviluppo di giochi per CrazyGames. Riunisce strumenti e librerie come
Git Submodules: ogni repository resta indipendente, con la propria cronologia. Qui viene registrato
solo quale commit usare.

## Struttura

| Percorso | Contenuto |
|---|---|
| `games/` | Giochi, uno per sottomodulo |
| `shared/` | Strumenti e librerie condivise |
| `scripts/submodules.sh` | Download, verifica e aggiornamento dei sottomoduli |
| `CLAUDE.md` | Istruzioni per lavorare nel workspace con Claude |

## Giochi

Nessun gioco collegato per ora.

## Strumenti e librerie condivise

| Cartella | Repository | A cosa serve | Uso in un gioco per browser | Licenza |
|---|---|---|---|---|
| `shared/threejs-game-skills` | [threejs-game-skills](https://github.com/jacoposta21-ux/threejs-game-skills) | Skill per Claude Code e Codex dedicate ai giochi Three.js | Diretto | MIT |
| `shared/JoltPhysics` | [JoltPhysics](https://github.com/jacoposta21-ux/JoltPhysics) | Motore fisico in C++ | Va compilato in WebAssembly; esiste il port [JoltPhysics.js](https://github.com/jrouwe/JoltPhysics.js) | MIT |
| `shared/Terrain3D` | [Terrain3D](https://github.com/jacoposta21-ux/Terrain3D) | Terreni per Godot 4 | Solo con Godot; l'esportazione web è molto sperimentale | MIT |
| `shared/voxeltools` | [voxeltools](https://github.com/jacoposta21-ux/voxeltools) | Geometria voxel per Rhino/Grasshopper | Non utilizzabile nel gioco: serve a creare modelli in Rhino | MIT |
| `shared/recastnavigation` | [recastnavigation](https://github.com/jacoposta21-ux/recastnavigation) | Navmesh e pathfinding in C++ | Va compilato in WebAssembly | zlib |
| `shared/Effekseer` | [Effekseer](https://github.com/jacoposta21-ux/Effekseer) | Editor e runtime per effetti particellari | Tramite il runtime WebGL di Effekseer | MIT |

## Primo avvio

```bash
git clone https://github.com/jacoposta21-ux/games-studio.git
```

```bash
cd games-studio && scripts/submodules.sh init
```

I sottomoduli vengono scaricati senza la cronologia completa, per risparmiare spazio. Per averla:

```bash
git -C shared/JoltPhysics fetch --unshallow
```

Terrain3D ed Effekseer contengono a loro volta sottomoduli, che servono solo per compilarli e non
vengono scaricati da `init`. Per scaricarli:

```bash
git -C shared/Terrain3D submodule update --init --recursive
```

Effekseer conserva immagini, font e DLL in Git LFS: per averli serve `git-lfs` installato. Git può
inoltre segnalare come modificati 5 suoi file di testo mai toccati: è una differenza di fine riga
presente nel progetto originale e si può ignorare.

## Aggiornare i sottomoduli

1. Verifica gli accessi: `scripts/submodules.sh check`
2. Aggiorna tutto con `scripts/submodules.sh update`, oppure un solo sottomodulo con
   `scripts/submodules.sh update shared/JoltPhysics`
3. Prova i giochi che usano ciò che è cambiato.
4. Registra le nuove versioni con `git add shared games` e `git commit`.

Le repository in `shared/` sono fork: `update` prende i commit presenti nel fork. Per ricevere le
novità del progetto originale, usa prima **Sync fork** nella pagina GitHub del fork.

## Aggiungere un gioco

La repository deve contenere almeno un commit. Sostituisci `NOME` e `BRANCH`:

```bash
git submodule add -b BRANCH https://github.com/jacoposta21-ux/NOME.git games/NOME
```

Poi aggiungi il gioco alla tabella in questo README e crea il commit.

## Problemi di accesso

`scripts/submodules.sh check` segnala le repository non raggiungibili. Per quelle private servono
credenziali GitHub con accesso in lettura (ad esempio tramite `gh auth login`).
