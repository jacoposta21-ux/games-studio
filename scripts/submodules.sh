#!/usr/bin/env bash
# Gestione dei sottomoduli del workspace. Uso: scripts/submodules.sh <comando>
set -uo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.." || exit 1
export GIT_TERMINAL_PROMPT=0 # un accesso negato deve fallire, non chiedere la password

usage() {
  cat <<'USAGE'
Uso: scripts/submodules.sh <comando> [percorso...]

  init     Scarica i sottomoduli alla versione registrata nel workspace
  check    Verifica che ogni repository remota e il suo branch siano accessibili
  status   Mostra versione registrata e modifiche locali
  update   Porta i sottomoduli all'ultimo commit del branch in .gitmodules
           (non crea commit; si ferma se un sottomodulo ha modifiche locali)

Senza percorsi il comando agisce su tutti i sottomoduli.
Esempio: scripts/submodules.sh update shared/JoltPhysics
USAGE
}

all_paths() { git config -f .gitmodules --get-regexp '^submodule\..*\.path$' | cut -d' ' -f2-; }
setting() { git config -f .gitmodules --get "submodule.$1.$2"; } # nome == percorso

# Vero se ci sono modifiche locali. Le sole differenze di fine riga non contano: alcuni file di
# Effekseer sono salvati in CRLF ma dichiarati LF, e Git li segnala anche se nessuno li ha toccati.
is_dirty() {
  [ -n "$(git -C "$1" ls-files --others --exclude-standard)" ] ||
    [ -n "$(git -C "$1" diff HEAD --ignore-cr-at-eol 2>/dev/null)" ]
}

cmd="${1:-}"
[ $# -gt 0 ] && shift
if [ $# -gt 0 ]; then paths=("$@"); else mapfile -t paths < <(all_paths); fi
for p in "${paths[@]}"; do
  setting "$p" url >/dev/null || { echo "Sottomodulo sconosciuto: $p" >&2; exit 1; }
done

case "$cmd" in
  init)
    git submodule sync --quiet -- "${paths[@]}" &&
      git submodule update --init -- "${paths[@]}"
    ;;
  check)
    failed=0
    for p in "${paths[@]}"; do
      url="$(setting "$p" url)"; branch="$(setting "$p" branch)"
      if ! out="$(git ls-remote "$url" "refs/heads/$branch" 2>&1)"; then
        echo "ERRORE  $p: accesso negato o repository inesistente ($url)"
        echo "$out" | sed 's/^/        /'
        failed=1
      elif [ -z "$out" ]; then
        echo "ERRORE  $p: il branch '$branch' non esiste ($url)"
        failed=1
      else
        echo "OK      $p ($branch)"
      fi
    done
    exit "$failed"
    ;;
  status)
    for p in "${paths[@]}"; do
      git submodule status -- "$p"
      [ -e "$p/.git" ] && git -C "$p" status --short | sed 's/^/    /'
    done
    exit 0
    ;;
  update)
    for p in "${paths[@]}"; do
      if [ -e "$p/.git" ] && is_dirty "$p"; then
        echo "Interrotto: $p ha modifiche locali. Salvale prima di aggiornare." >&2
        exit 1
      fi
    done
    git submodule sync --quiet -- "${paths[@]}" &&
      git submodule update --init --remote -- "${paths[@]}" || exit 1
    echo
    git diff --submodule=short -- "${paths[@]}"
    echo "Controlla le differenze, poi registra le nuove versioni con git add e git commit."
    ;;
  *) usage; [ -z "$cmd" ] || [ "$cmd" = help ] || exit 1 ;;
esac
