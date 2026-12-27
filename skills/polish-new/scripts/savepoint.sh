#!/bin/sh
# Snapshot the whole working tree (tracked + untracked, minus untracked ignored files),
# or put chosen files back, without touching the real index, HEAD, or stash.
#   savepoint.sh save                      -> prints a tree id
#   savepoint.sh restore <tree> <path>...  -> these paths match <tree> again, the rest stays
# Paths are relative to the repo root.
set -eu
cd "$(git rev-parse --show-toplevel)"
export GIT_LITERAL_PATHSPECS=1
tmp_index=$(mktemp -u "${TMPDIR:-/tmp}/polish-index.XXXXXX")
trap 'rm -f "$tmp_index"' EXIT

snapshot() {
  # start from the real index: it knows tracked files that .gitignore also matches
  real_index=$(git rev-parse --git-path index)
  if [ -f "$real_index" ]; then cp "$real_index" "$tmp_index"; fi
  GIT_INDEX_FILE="$tmp_index" git add -A
  GIT_INDEX_FILE="$tmp_index" git write-tree
  rm -f "$tmp_index"
}

case "${1:-}" in
  save)
    snapshot
    ;;
  restore)
    if [ $# -lt 3 ]; then
      echo "usage: savepoint.sh restore <tree> <path>..." >&2
      exit 2
    fi
    target=$2
    shift 2
    now=$(snapshot)
    # check every path first, so a typo changes nothing
    for p in "$@"; do
      if [ -z "$(git ls-tree "$target" -- "$p")$(git ls-tree "$now" -- "$p")" ]; then
        echo "not in the save point or the working tree: $p" >&2
        exit 1
      fi
    done
    # files that exist now but not in the save point: delete them
    git diff -z --name-only --no-renames --diff-filter=A "$target" "$now" -- "$@" | xargs -0 rm -f --
    # folders left empty by that: remove them
    git diff -z --name-only --no-renames --diff-filter=A "$target" "$now" -- "$@" | xargs -0 -n1 dirname | sort -u | while IFS= read -r d; do
      [ "$d" = . ] || rmdir -p "$d" 2>/dev/null || true
    done
    # files that changed or are gone since the save point: write them back
    GIT_INDEX_FILE="$tmp_index" git read-tree "$target"
    git diff -z --name-only --no-renames --diff-filter=a "$target" "$now" -- "$@" |
      GIT_INDEX_FILE="$tmp_index" git checkout-index -f -z --stdin
    ;;
  *)
    echo "usage: savepoint.sh save | restore <tree> <path>..." >&2
    exit 2
    ;;
esac
