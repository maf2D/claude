#!/bin/sh
# List the code files to check and split them into groups, the same way every run.
#   list-files.sh                    uncommitted changes; if none, the branch's own commits
#   list-files.sh <commit | a..b>    what that commit or range changed
#   list-files.sh <path>...          whole files and folders
# Paths in the output are relative to ROOT.
set -eu

group_size=4
small_run=5

die() { echo "error: $1" >&2; exit 2; }

is_commit() { git rev-parse --verify --quiet "$1^{commit}" >/dev/null; }

root=$(git rev-parse --show-toplevel 2>/dev/null) || die "not a git repository"

changed_files() { git -C "$root" -c core.quotepath=off diff --name-only --diff-filter=d "$@"; }

new_files() { git -C "$root" -c core.quotepath=off ls-files --others --exclude-standard; }

branch_base() {
  default=$(git symbolic-ref --quiet --short refs/remotes/origin/HEAD || true)
  for name in origin/dev dev $default origin/main main origin/master master; do
    if is_commit "$name"; then git merge-base "$name" HEAD && return; fi
  done
  return 1
}

parent_of() {
  # the first commit has no parent: compare it with the empty tree
  git rev-parse --verify --quiet "$1^" || git hash-object -t tree /dev/null
}

new=""
if [ $# -eq 0 ]; then
  is_commit HEAD || die "no commits yet: pass a path"
  scope="uncommitted changes"
  diff="git diff HEAD"
  new=$(new_files)
  files=$(changed_files HEAD; printf '%s\n' "$new")
  if [ -z "$files" ]; then
    base=$(branch_base) || die "no dev, main or master branch to compare with: pass a commit or a path"
    scope="branch commits"
    diff="git diff $base HEAD"
    files=$(changed_files "$base" HEAD)
  fi
elif [ -e "$1" ]; then
  for path in "$@"; do [ -e "$path" ] || die "no such path: $path"; done
  scope="whole files"
  diff="none"
  files=$(git -c core.quotepath=off ls-files --full-name --cached --others --exclude-standard -- "$@" |
    while IFS= read -r file; do if [ -f "$root/$file" ]; then printf '%s\n' "$file"; fi; done)
elif [ $# -eq 1 ]; then
  case "$1" in
    *..*)
      git rev-parse --quiet --verify "${1%%..*}^{commit}" >/dev/null || die "not a path, commit or range: $1"
      scope="range $1"
      diff="git diff $1"
      files=$(changed_files "$1")
      ;;
    *)
      is_commit "$1" || die "not a path, commit or range: $1"
      commit=$(git rev-parse "$1^{commit}")
      parent=$(parent_of "$commit")
      scope="commit $1"
      diff="git diff $parent $commit"
      files=$(changed_files "$parent" "$commit")
      ;;
  esac
else
  die "pass one commit or range, or existing paths"
fi

# Rules about names, functions and classes do not apply to docs, data, styles, assets or generated code.
not_code='(^|/)(node_modules|vendor|__generated__)/|(^|/)[^/]*(\.min\.|\.generated\.|\.pb\.|_pb2)[^/]*$|(^|/)(\.[^/]*|LICENSE|go\.sum)$|\.(md|mdx|txt|rst|json|jsonc|jsonl|ya?ml|toml|ini|lock|csv|tsv|xml|svg|png|jpe?g|gif|webp|ico|pdf|woff2?|ttf|map|snap|css|scss|less|zip)$'

files=$(printf '%s\n' "$files" | sed '/^$/d' | LC_ALL=C sort -u)
code=$(printf '%s\n' "$files" | grep -Eiv "$not_code" || true)
skipped=$(printf '%s\n' "$files" | grep -Ei "$not_code" || true)
count=$(printf '%s\n' "$code" | grep -c . || true)

if [ "$count" -eq 0 ]; then
  agents=0
elif [ "$count" -le "$small_run" ]; then
  group_size=$small_run
  agents=2
else
  groups=$(( (count + group_size - 1) / group_size ))
  agents=$(( groups * 2 + 2 ))
fi

echo "ROOT: $root"
echo "SCOPE: $scope"
echo "DIFF: $diff"
echo "FILES: $count"
echo "AGENTS: $agents"
if [ "$count" -gt 0 ]; then
  printf '%s\n' "$code" | awk -v size="$group_size" '
    (NR - 1) % size == 0 { print "GROUP " ++group ":" }
    { print "  " $0 }'
fi
if [ -n "$new" ]; then echo "UNTRACKED (not in the diff, every line is new):"; printf '%s\n' "$new" | sed 's/^/  /'; fi
if [ -n "$skipped" ]; then echo "SKIPPED (not code):"; printf '%s\n' "$skipped" | sed 's/^/  /'; fi
