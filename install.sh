#!/usr/bin/env bash
# install.sh — symlink every file under ./home/ to its matching path under $HOME.
#
# Idempotent: re-running just re-confirms existing links.
# By default refuses to clobber a real file at the destination — pass --force to
# back up the existing file (as <path>.bak.<timestamp>) before linking.

set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
SRC="$REPO_DIR/home"

if [[ ! -d "$SRC" ]]; then
  echo "error: no $SRC dir — run this from inside the scripts repo" >&2
  exit 1
fi

FORCE=0
[[ "${1:-}" == "--force" ]] && FORCE=1

linked=0
ok=0
skipped=0

while IFS= read -r -d '' src_file; do
  rel="${src_file#"$SRC/"}"
  dest="$HOME/$rel"

  # Already a correct symlink? nothing to do
  if [[ -L "$dest" && "$(readlink "$dest")" == "$src_file" ]]; then
    echo "ok    $dest"
    ok=$((ok + 1))
    continue
  fi

  # Real file in the way?
  if [[ -e "$dest" && ! -L "$dest" ]]; then
    if (( FORCE )); then
      backup="${dest}.bak.$(date +%s)"
      mv "$dest" "$backup"
      echo "back  $dest -> $backup"
    else
      echo "skip  $dest (exists; --force to back up and replace)"
      skipped=$((skipped + 1))
      continue
    fi
  fi

  mkdir -p "$(dirname "$dest")"
  ln -sfn "$src_file" "$dest"
  echo "link  $dest"
  linked=$((linked + 1))
done < <(find "$SRC" -type f -print0)

echo
echo "summary: $linked linked, $ok already ok, $skipped skipped"
