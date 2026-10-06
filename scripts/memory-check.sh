#!/usr/bin/env bash
# Validate the agent memory in .agent/ so it cannot silently drift from the code.
#
# Stack-agnostic: bash 3.2+ (macOS default works), awk, sed, grep, find. git only for --base.
#
# Usage:
#   scripts/memory-check.sh [--root .] [--src-dir internal] [--base origin/main] [--allow-placeholders]
#
# Errors (exit 1):
#   - area memory file has missing/invalid frontmatter (values must be double-quoted)
#   - `name` does not match the file name
#   - a `paths` pattern matches no file in the repo (code was moved or deleted)
#   - _index.md and the memory files' `paths` are out of sync
#   - a folder under --src-dir is not covered by any memory file
#   - unfilled {{PLACEHOLDER}} values remain (unless --allow-placeholders)
# Warnings (exit 0):
#   - with --base: code under an area changed but its memory file did not

set -u

ROOT="."
SRC_DIR=""
BASE=""
ALLOW_PLACEHOLDERS=0

while [ $# -gt 0 ]; do
  case "$1" in
    --root) ROOT="$2"; shift 2 ;;
    --src-dir) SRC_DIR="$2"; shift 2 ;;
    --base) BASE="$2"; shift 2 ;;
    --allow-placeholders) ALLOW_PLACEHOLDERS=1; shift ;;
    -h|--help) sed -n '2,19p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "unknown argument: $1" >&2; exit 2 ;;
  esac
done

cd "$ROOT" || { echo "cannot cd to $ROOT" >&2; exit 2; }

MEM_DIR=".agent/memory"
INDEX_FILE="$MEM_DIR/_index.md"
PLACEHOLDER_RE='\{\{[A-Z0-9_]+\}\}'

# The boilerplate template itself is full of placeholders by design.
if [ -f ".agent/.boilerplate" ]; then
  echo "note: .agent/.boilerplate found; checking as the template (placeholders allowed)"
  ALLOW_PLACEHOLDERS=1
fi
if printf '%s' "$SRC_DIR" | grep -Eq "$PLACEHOLDER_RE"; then
  [ "$ALLOW_PLACEHOLDERS" -eq 1 ] || { echo "ERROR --src-dir is an unfilled placeholder: $SRC_DIR (run the init-project workflow)"; exit 1; }
  SRC_DIR=""
fi

TMP="$(mktemp -d 2>/dev/null || mktemp -d -t memcheck)"
trap 'rm -rf "$TMP"' EXIT
FILES="$TMP/files"       # every repo file, relative path
AREAS="$TMP/areas"       # "<memory file>\t<pattern>"
ERRS="$TMP/errors"
WARNS="$TMP/warnings"
: > "$AREAS"; : > "$ERRS"; : > "$WARNS"

err()  { printf 'ERROR %s: %s\n' "$1" "$2" >> "$ERRS"; }
warn() { printf 'WARN  %s: %s\n' "$1" "$2" >> "$WARNS"; }

finish() {
  cat "$ERRS" "$WARNS"
  ne=$(wc -l < "$ERRS" | tr -d ' ')
  nw=$(wc -l < "$WARNS" | tr -d ' ')
  if [ "$ne" -gt 0 ]; then
    echo "memory-check FAILED: $ne error(s), $nw warning(s)"; exit 1
  fi
  echo "memory-check OK: 0 error(s), $nw warning(s)"; exit 0
}

# glob -> anchored ERE.  ** = any depth, * = within one folder, ? = one char
glob_re() {
  printf '%s' "$1" | sed \
    -e 's#[].+(){}|^$\\[]#\\&#g' \
    -e 's#\*\*#@@DSTAR@@#g' \
    -e 's#\*#[^/]*#g' \
    -e 's#?#[^/]#g' \
    -e 's#@@DSTAR@@#.*#g'
}

find . \( -name .git -o -name node_modules -o -name vendor -o -name .venv -o -name venv \
          -o -name dist -o -name build -o -name __pycache__ \) -prune -o -type f -print \
  | sed 's#^\./##' | sort > "$FILES"

if [ ! -d "$MEM_DIR" ]; then err "$MEM_DIR" "directory not found"; finish; fi

# --------------------------------------------------------------- 1. area files
parse_frontmatter() {
  awk '
    function quoted(s) { sub(/[[:space:]]+$/, "", s); return length(s) >= 2 && substr(s, 1, 1) == "\"" && substr(s, length(s), 1) == "\"" }
    function unquote(s) { sub(/[[:space:]]+$/, "", s); return substr(s, 2, length(s) - 2) }
    function fail(msg) { print "ERR\t" msg; failed = 1; exit }
    NR == 1 { if ($0 !~ /^---[[:space:]]*$/) fail("missing frontmatter (file must start with ---)"); next }
    /^---[[:space:]]*$/ { closed = 1; exit }
    /^[[:space:]]*$/ || /^[[:space:]]*#/ { next }
    /^[[:space:]]+-/ {
      if (cur == "") fail("line " NR ": list item without a key")
      v = $0; sub(/^[[:space:]]+-[[:space:]]*/, "", v)
      if (!quoted(v)) fail("line " NR ": value must be double-quoted, got: " v)
      print "LIST\t" cur "\t" unquote(v); next
    }
    /^[A-Za-z0-9_-]+:/ {
      key = $0; sub(/:.*/, "", key)
      v = $0; sub(/^[A-Za-z0-9_-]+:[[:space:]]*/, "", v); sub(/[[:space:]]+$/, "", v)
      if (v == "") { cur = key; print "KEY\t" key "\t"; next }
      cur = ""
      if (!quoted(v)) fail("line " NR ": value must be double-quoted, got: " v)
      print "KEY\t" key "\t" unquote(v); next
    }
    { fail("line " NR ": cannot parse: " $0) }
    END { if (!closed && !failed) print "ERR\tfrontmatter is not closed with ---" }
  ' "$1"
}

for f in "$MEM_DIR"/*.md; do
  [ -e "$f" ] || continue
  base_name="$(basename "$f")"
  case "$base_name" in _*) continue ;; esac
  stem="${base_name%.md}"
  fm="$TMP/fm"
  parse_frontmatter "$f" > "$fm"

  if grep -q '^ERR' "$fm"; then
    err "$f" "$(grep '^ERR' "$fm" | head -1 | cut -f2-)"
    continue
  fi

  for key in name description paths owner; do
    if ! grep -q "^KEY	$key	" "$fm"; then
      err "$f" "missing '$key'"
    elif [ "$key" = "paths" ]; then
      grep -q "^LIST	paths	." "$fm" || err "$f" "'paths' must be a non-empty list"
    elif ! grep -q "^KEY	$key	." "$fm"; then
      err "$f" "'$key' is empty"
    fi
  done

  name_val="$(grep "^KEY	name	" "$fm" | head -1 | cut -f3)"
  if [ -n "$name_val" ] && [ "$name_val" != "$stem" ]; then
    err "$f" "name '$name_val' does not match file name '$stem'"
  fi

  grep "^LIST	paths	" "$fm" | cut -f3 | while IFS= read -r p; do
    printf '%s\t%s\n' "$base_name" "$p" >> "$AREAS"
    if printf '%s' "$p" | grep -Eq "$PLACEHOLDER_RE"; then continue; fi
    grep -Eq "^$(glob_re "$p")\$" "$FILES" \
      || err "$f" "paths entry '$p' matches no file (moved or deleted code?)"
  done
done

# ----------------------------------------------------------- 2. index in sync
if [ ! -f "$INDEX_FILE" ]; then
  err "$INDEX_FILE" "file not found"
else
  INDEX="$TMP/index"   # "<memory file>\t<pattern>"
  awk -F'|' '
    /^[[:space:]]*\|/ {
      p = $2; m = $3
      gsub(/[`[:space:]]/, "", p); gsub(/[`[:space:]]/, "", m)
      if (p == "" || p ~ /^[-:]+$/ || tolower(p) == "codepath") next
      print m "\t" p
    }' "$INDEX_FILE" | sort -u > "$INDEX"

  cut -f1 "$INDEX" | sort -u | while IFS= read -r m; do
    [ -f "$MEM_DIR/$m" ] || err "$INDEX_FILE" "lists '$m' which does not exist"
  done

  cut -f1 "$AREAS" | sort -u | while IFS= read -r m; do
    if ! grep -q "^$m	" "$INDEX"; then
      err "$INDEX_FILE" "missing row for '$m'"
      continue
    fi
    a="$(grep "^$m	" "$AREAS" | cut -f2 | sort -u | tr '\n' ' ')"
    i="$(grep "^$m	" "$INDEX" | cut -f2 | sort -u | tr '\n' ' ')"
    [ "$a" = "$i" ] || err "$INDEX_FILE" "paths for '$m' differ from its frontmatter: index=[ $i] file=[ $a]"
  done
fi

# -------------------------------------------------- 3. every area is covered
if [ -n "$SRC_DIR" ]; then
  if [ ! -d "$SRC_DIR" ]; then
    err "$SRC_DIR" "--src-dir not found"
  else
    ALL_RE=""
    while IFS="$(printf '\t')" read -r _m p; do
      [ -n "$p" ] || continue
      r="$(glob_re "$p")"
      if [ -z "$ALL_RE" ]; then ALL_RE="$r"; else ALL_RE="$ALL_RE|$r"; fi
    done < "$AREAS"

    for d in "$SRC_DIR"/*/; do
      [ -d "$d" ] || continue
      prefix="${d#./}"
      inside="$TMP/inside"
      grep -F "$prefix" "$FILES" | awk -v p="$prefix" 'index($0, p) == 1' > "$inside"
      [ -s "$inside" ] || continue
      if [ -z "$ALL_RE" ] || ! grep -Eq "^($ALL_RE)\$" "$inside"; then
        err "$prefix" "area has no memory file (run the new-area workflow)"
      fi
    done
  fi
fi

# --------------------------------------------------------- 4. placeholders
if [ "$ALLOW_PLACEHOLDERS" -eq 0 ]; then
  for target in AGENTS.md CLAUDE.md .agent .github; do
    [ -e "$target" ] || continue
    find "$target" -type f ! -name '_template.md' | sort | while IFS= read -r f; do
      found="$(grep -oE "$PLACEHOLDER_RE" "$f" 2>/dev/null | sort -u | paste -sd, -)"
      [ -z "$found" ] || err "$f" "unfilled placeholders $found (run the init-project workflow)"
    done
  done
fi

# ------------------------------------------------------ 5. drift warnings
if [ -n "$BASE" ]; then
  CHANGED="$TMP/changed"
  if git diff --name-only "$BASE...HEAD" > "$CHANGED" 2>"$TMP/giterr"; then
    cut -f1 "$AREAS" | sort -u | while IFS= read -r m; do
      mem_rel="$MEM_DIR/$m"
      grep -qx "$mem_rel" "$CHANGED" && continue
      touched=0
      while IFS= read -r p; do
        n=$(grep -Ec "^$(glob_re "$p")\$" "$CHANGED")
        touched=$((touched + n))
      done <<EOF
$(grep "^$m	" "$AREAS" | cut -f2)
EOF
      [ "$touched" -eq 0 ] || warn "$mem_rel" "$touched file(s) in this area changed but memory did not; confirm no memory update is needed"
    done
  else
    warn "git" "could not diff against $BASE: $(head -1 "$TMP/giterr")"
  fi
fi

finish
