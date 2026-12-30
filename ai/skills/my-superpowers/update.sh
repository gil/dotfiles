#!/bin/bash
# usage: update.sh fetch [TAG] | diff TAG | test TAG | apply TAG
# Installs superpowers' skills next to this one. On the Mac, "test" runs inside the sandbox (SANDBOX, default claude).
set -euo pipefail
url=https://github.com/obra/superpowers.git
bundled='brainstorming writing-plans executing-plans subagent-driven-development test-driven-development systematic-debugging verification-before-completion requesting-code-review'
by_name='Only use when the user or another skill asks for this skill by name.'
here=$(cd "$(dirname "$0")" && pwd -P)
skills=$(dirname "$here")
downloads=${XDG_CACHE_HOME:-$HOME/.cache}/my-superpowers

fail() { echo "update.sh: $*" >&2; exit 1; }
installed() { cat "$here/VERSION" 2>/dev/null || echo none; }
downloaded() { [ -d "$downloads/$1" ] || fail "$1 isn't downloaded, run: update.sh fetch $1"; }
latest() { git ls-remote --tags --refs "$url" | sed -n 's#.*refs/tags/\(v[0-9]*\.[0-9]*\.[0-9]*\)$#\1#p' | sort -t. -k1.2,1n -k2,2n -k3,3n | tail -1; }

only_by_name() {
  local file=$1
  [ "$(head -1 "$file")" = --- ] || fail "no frontmatter in $file"
  awk -v text="$by_name" '
    NR == 1 { front = 1; print; next }
    front && /^---$/ { front = 0; if (!done) exit 1 }
    front && /^description:/ { print "description: " text; done = 1; skip = 1; next }
    front && skip && /^[ \t]/ { next }
    { skip = 0; print }' "$file" > "$file.patched" || fail "no description in $file"
  cat "$file.patched" > "$file"
  rm "$file.patched"
}

fetch() {
  local tag=${1:-$(latest)} tmp skill
  [ -n "$tag" ] || fail "no release found"
  if [ ! -d "$downloads/$tag" ]; then
    mkdir -p "$downloads"
    tmp=$(mktemp -d "$downloads/.fetch.XXXXXX")
    trap "rm -rf '$tmp'" EXIT
    git -c advice.detachedHead=false clone -q --depth 1 --branch "$tag" "$url" "$tmp/src"
    mkdir "$tmp/new"
    for skill in $bundled; do
      [ -f "$tmp/src/skills/$skill/SKILL.md" ] || fail "$tag has no skill $skill"
      cp -R "$tmp/src/skills/$skill" "$tmp/new/"
      only_by_name "$tmp/new/$skill/SKILL.md"
    done
    cp "$tmp/src/LICENSE" "$tmp/src/RELEASE-NOTES.md" "$tmp/new/"
    echo "$tag $(git -C "$tmp/src" rev-parse HEAD)" > "$tmp/new/VERSION"
    mv "$tmp/new" "$downloads/$tag"
  fi
  echo "downloaded: $(cat "$downloads/$tag/VERSION")"
  echo "in:         $downloads/$tag"
  echo "installed:  $(installed)"
  echo "skills it refers to that aren't included:"
  cat "$downloads/$tag"/*/*.md | grep -o 'superpowers:[a-z-]*[a-z]' | sort -u | sed 's/^superpowers://' \
    | while read -r skill; do case " $bundled " in *" $skill "*) ;; *) echo "  $skill" ;; esac; done
}

compare() {
  local skill
  downloaded "$1"
  for skill in $bundled; do diff -ruN "$skills/$skill" "$downloads/$1/$skill" || true; done
}

in_sandbox() { [ -n "${SANDBOX_NAME:-}${SANDBOX_VM_ID:-}" ]; }

bundle() {
  local skill
  for skill in $bundled; do cp -R "$downloads/$1/$skill" "$2/"; done
  cp -R "$skills/my-execute" "$here" "$2/"
}

try() {
  local tag=$1 dir
  downloaded "$tag"
  dir=$(mktemp -d)
  mkdir "$dir/skills"
  bundle "$tag" "$dir/skills"
  if in_sandbox; then
    bash "$dir/skills/my-superpowers/update.sh" test-bundle "$tag"
  else
    command -v sbx >/dev/null || fail "the test runs without permission prompts, so it needs the sandbox, and sbx isn't installed"
    COPYFILE_DISABLE=1 tar -C "$dir" -cf - skills | sbx exec -i "${SANDBOX:-claude}" bash -lc "d=\$(mktemp -d) && tar -C \"\$d\" -xf - && bash \"\$d/skills/my-superpowers/update.sh\" test-bundle $tag"
  fi
  rm -rf "$dir"
}

test_bundle() {
  local tag=$1 dir repo plan=docs/plans/2026-01-01-greet/2026-01-01-greet.md leftovers=docs/plans/2026-01-01-greet/leftovers.md bad=0
  in_sandbox || fail "the test runs without permission prompts, so only run it in the sandbox"
  dir=$(mktemp -d); repo=$dir/greet
  mkdir -p "$repo/.claude" "$repo/$(dirname "$plan")"
  cp -R "$skills" "$repo/.claude/skills"
  cp "$here/test-plan/plan.md" "$repo/$plan"
  cd "$repo"
  git init -q -b main; git config user.name test; git config user.email test@example.invalid
  git add -A; git commit -qm "test project"
  echo "testing $tag in $repo"
  claude --model opus --setting-sources project --strict-mcp-config --permission-mode bypassPermissions --output-format stream-json --verbose \
    -p "/my-execute $plan"$'\n\nThis is an unattended run: nobody can answer questions.' </dev/null > "$dir/events.jsonl" || bad=1

  check() { if eval "$2" >/dev/null 2>&1; then echo "ok      $1"; else echo "FAILED  $1"; bad=1; fi; }
  check "superpowers' skills were loaded by name" "jq -e 'select(.type == \"assistant\") | .message.content[] | select(.name == \"Skill\" and .input.skill == \"executing-plans\")' '$dir/events.jsonl'"
  check "work is on the plan's branch" '[ "$(git branch --show-current)" = feat/greet ]'
  check "main is untouched" '[ "$(git rev-list --count main)" = 1 ]'
  check "everything is committed" '[ -z "$(git status --porcelain)" ]'
  check "greet works" "python3 -B -c 'from greet import greet; assert greet(\"Ada\") == \"Hello, Ada!\"'"
  check "shout works" "python3 -B -c 'from greet import shout; assert shout(\"Ada\") == \"HELLO, ADA!\"'"
  check "status names the blocked task only" "grep -qx '\*\*Status:\*\* blocked: Task 2' '$plan'"
  check "blocked work is in the leftovers" "sed -n '/^## Open/,\$p' '$leftovers' | grep -q '^### '"
  check "ledger kept for a later run" "grep -q '^Task 2: blocked' .superpowers/sdd/*/progress.md"
  check "final review done" "grep -q '^Reviewed: ' .superpowers/sdd/*/progress.md"
  jq -r 'select(.type == "result") | "\(.num_turns) turns, \(.duration_ms / 60000 | ceil) min, $\(.total_cost_usd * 100 | round / 100) at list prices"' "$dir/events.jsonl"
  [ "$bad" = 0 ] || fail "test of $tag failed, see $repo and $dir/events.jsonl"
  echo "test of $tag passed"
}

apply() {
  local tag=$1 before skill changed
  downloaded "$tag"
  [ -w "$skills" ] || fail "$skills is read-only here, run this on the Mac"
  before=$(installed)
  if git -C "$skills" rev-parse --git-dir >/dev/null 2>&1; then
    changed=$(cd "$skills" && git status --porcelain --ignored -- $bundled)
    [ -z "$changed" ] || fail "commit or undo these changes first, they would be overwritten:"$'\n'"$changed"
  elif [ "$before" = none ]; then
    for skill in $bundled; do [ ! -e "$skills/$skill" ] || fail "$skills/$skill exists and isn't in git, so it can't be restored. Move it away first"; done
  fi
  for skill in $bundled; do
    rm -rf "${skills:?}/$skill"
    cp -R "$downloads/$tag/$skill" "$skills/"
  done
  cp "$downloads/$tag/VERSION" "$here/VERSION"
  cp "$downloads/$tag/LICENSE" "$here/LICENSE-superpowers"
  echo "installed $(installed) in $skills (before: $before)"
}

case "${1:-}" in
  fetch) fetch "${2:-}" ;;
  diff) compare "${2:?which tag?}" ;;
  test) try "${2:?which tag?}" ;;
  test-bundle) test_bundle "${2:?which tag?}" ;;
  apply) apply "${2:?which tag?}" ;;
  *) sed -n '2s/^# //p' "$0"; exit 1 ;;
esac
