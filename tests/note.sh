#!/usr/bin/env bash
# Tests bin/note on throwaway vaults (two "PCs", one remote). Run after editing it: tests/note.sh
set -euo pipefail
note="$(dirname "$(realpath "$0")")/../bin/note"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
export HOME="$T/home" NOTES_REPO="$T/remote.git" PATH="$T/bin:$PATH"
export GIT_{AUTHOR,COMMITTER}_NAME=test GIT_{AUTHOR,COMMITTER}_EMAIL=test@test GIT_CONFIG_NOSYSTEM=1
mkdir -p "$HOME/.claude" "$T/bin" "$T/seed"/{notes,sources,templates,.claude/skills/notes}

# fake nvim: prints the file and appends $TYPE to it. fake fzf: picks the last line, "+ new note".
printf '#!/bin/bash\necho "$1"\n[[ -z "${TYPE:-}" ]] || echo "$TYPE" >>"$1"\n' >"$T/bin/nvim"
printf '#!/bin/bash\n[[ " $* " == *" --filter "* ]] && exec %q "$@"\ntail -1\n' "$(command -v fzf)" >"$T/bin/fzf"
chmod +x "$T/bin/"*

cd "$T/seed"
echo '# {{title}}' >templates/note.md; echo '# Inbox' >inbox.md; echo acid >notes/ACID.md
echo skill >.claude/skills/notes/SKILL.md; touch sources/.gitkeep; echo 'inbox.md merge=union' >.gitattributes
git init -qb main; git add -A; git commit -qm seed; git clone -q --bare . "$T/remote.git"

pc() { NOTES_DIR="$T/$1" "$note" "${@:2}" 2>>"$T/log"; }
ok() { if eval "$2"; then echo "ok    $1"; else echo "FAIL  $1"; cat "$T/log"; exit 1; fi; }

ok "failed clone: stops" '! NOTES_REPO=/none pc c -a text && [[ ! -e "$T/c" ]]'
ok "opens a note, any case" '[[ $(pc a acid) == notes/ACID.md ]]'
TYPE=text pc a 'arr[0] what?' >/dev/null
ok "name with [ ] ? opens the existing note" '[[ $(pc a "arr[0] what?") == "notes/arr[0] what?.md" ]] && grep -q text "$T/a/notes/arr[0] what?.md"'
ok "? is not a wildcard" '[[ $(pc a "ACI?") == "notes/ACI?.md" ]]'
ok "untouched new note is removed" '[[ ! -e "$T/a/notes/ACI?.md" ]]'
pc b sync
ok "other PC gets the note" '[[ -f "$T/b/notes/arr[0] what?.md" ]]'
pc a -a from a; pc b -a from b; pc a sync
ok "inbox keeps lines from both PCs" 'grep -q "from a" "$T/a/inbox.md" && grep -q "from b" "$T/a/inbox.md"'
printf 'no newline' >>"$T/a/inbox.md"; pc a -a own line
ok "inbox line never joins the one above" 'grep -q "^no newline$" "$T/a/inbox.md" && grep -q "^- .* own line$" "$T/a/inbox.md"'
mv "$T/remote.git" "$T/gone"
ok "offline: reports it, keeps a local commit" '! pc a -a offline && [[ -z $(git -C "$T/a" status --short) ]]'
mv "$T/gone" "$T/remote.git"; pc a sync; pc b sync
echo A >>"$T/a/notes/ACID.md"; echo B >>"$T/b/notes/ACID.md"; pc a sync
ok "conflict: reports it, keeps my version" '! pc b sync && [[ $(tail -1 "$T/b/notes/ACID.md") == B && ! -d "$T/b/.git/rebase-merge" ]]'
mv "$T/a" "$T/moved"; pc moved sync
ok "Claude skill link follows a moved vault" '[[ -f "$HOME/.claude/skills/notes/SKILL.md" ]]'
