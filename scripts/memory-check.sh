#!/usr/bin/env bash
# Validate the agent memory in .agent/ so it cannot silently drift from the code.
#
# Stack-agnostic: bash 3.2+ (macOS default works), awk, sed, grep, find. git only for --base.
#
# Usage:
#   scripts/memory-check.sh [--src-dir internal] [--base origin/main] [--allow-placeholders]
#   scripts/memory-check.sh --which <file>...     list the memory files to read for these files
#   scripts/memory-check.sh --write-index         regenerate .agent/memory/_index.md
#   Common option: --root <repo root> (default: .)
#
# Check mode errors (exit 1):
#   - area memory file has missing/invalid frontmatter (values must be double-quoted, no "|" in description)
#   - `name` does not match the file name
#   - a `paths` pattern matches no file in the repo (code was moved or deleted)
#   - _index.md is not up to date with the memory files (run --write-index)
#   - a folder under --src-dir is not covered by any memory file
#   - unfilled {{PLACEHOLDER}} values remain (unless --allow-placeholders)
# Check mode warnings (exit 0):
#   - with --base: code under an area changed but its memory file did not

set -u

ROOT="."
SRC_DIR=""
BASE=""
ALLOW_PLACEHOLDERS=0
MODE="check"
WHICH_FILES=""   # newline-separated

while [ $# -gt 0 ]; do
  case "$1" in
    --root) ROOT="$2"; shift 2 ;;
    --src-dir) SRC_DIR="$2"; shift 2 ;;
    --base) BASE="$2"; shift 2 ;;
    --allow-placeholders) ALLOW_PLACEHOLDERS=1; shift ;;
    --write-index) MODE="write-index"; shift ;;
    --which)
      MODE="which"; shift
      while [ $# -gt 0 ]; do
        case "$1" in --*) break ;; esac
        WHICH_FILES="$WHICH_FILES$1
"
        shift
      done
      ;;
    -h|--help) sed -n '2,21p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "unknown argument: $1" >&2; exit 2 ;;
  esac
done

cd "$ROOT" || { echo "cannot cd to $ROOT" >&2; exit 2; }

MEM_DIR=".agent/memory"
INDEX_FILE="$MEM_DIR/_index.md"
PLACEHOLDER_RE='\{\{[A-Z0-9_]+\}\}'
TAB="$(printf '\t')"

TMP="$(mktemp -d 2>/dev/null || mktemp -d -t memcheck)"
trap 'rm -rf "$TMP"' EXIT
FILES="$TMP/files"       # every repo file, relative path
AREAS="$TMP/areas"       # "<memory file>\t<pattern>"
META="$TMP/meta"         # "<memory file>\t<description>\t<owner>"
ERRS="$TMP/errors"
WARNS="$TMP/warnings"
: > "$AREAS"; : > "$META"; : > "$ERRS"; : > "$WARNS"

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

if [ ! -d "$MEM_DIR" ]; then err "$MEM_DIR" "directory not found"; finish; fi

# ------------------------------------------------- read every area memory file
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

  desc_val="$(grep "^KEY	description	" "$fm" | head -1 | cut -f3)"
  owner_val="$(grep "^KEY	owner	" "$fm" | head -1 | cut -f3)"
  case "$desc_val" in *"|"*) err "$f" "description must not contain '|' (it breaks the index table)" ;; esac
  printf '%s\t%s\t%s\n' "$base_name" "$desc_val" "$owner_val" >> "$META"

  grep "^LIST	paths	" "$fm" | cut -f3 | while IFS= read -r p; do
    printf '%s\t%s\n' "$base_name" "$p" >> "$AREAS"
  done
done

# ------------------------------------------------------------ index generation
gen_index() {
  cat <<'EOF'
# Memory index

<!-- Generated by `bash scripts/memory-check.sh --write-index` from each memory file's frontmatter. Do not edit by hand. -->

What each area memory file covers. To find the memory files for the files you will change, run:

```bash
bash scripts/memory-check.sh --which <file>...
```

| Memory | What it covers | Owner |
| ------ | -------------- | ----- |
EOF
  sort "$META" | while IFS="$TAB" read -r m d o; do
    printf '| `%s` | %s | %s |\n' "$m" "$d" "$o"
  done
}

# Rows of an index file as "<memory>\t<description>\t<owner>", whitespace-insensitive,
# so a markdown formatter re-padding the table does not count as drift.
index_rows() {
  awk -F'|' '
    function trim(s) { gsub(/^[[:space:]]+|[[:space:]]+$/, "", s); return s }
    /^[[:space:]]*\|/ {
      m = trim($2); d = trim($3); o = trim($4)
      gsub(/`/, "", m)
      if (m == "" || m ~ /^[-:]+$/ || m == "Memory") next
      print m "\t" d "\t" o
    }' "$1" | sort
}

# ------------------------------------------------------------------ mode: which
if [ "$MODE" = "which" ]; then
  if [ -z "$WHICH_FILES" ]; then echo "usage: memory-check.sh --which <file>..." >&2; exit 2; fi
  MATCHED="$TMP/matched"; : > "$MATCHED"
  printf '%s' "$WHICH_FILES" | while IFS= read -r file; do
    [ -n "$file" ] || continue
    file="${file#./}"
    hit=0
    while IFS="$TAB" read -r m p; do
      [ -n "$p" ] || continue
      if printf '%s\n' "$file" | grep -Eq "^$(glob_re "$p")\$"; then
        echo "$MEM_DIR/$m" >> "$MATCHED"; hit=1
      fi
    done < "$AREAS"
    [ "$hit" -eq 1 ] || echo "no memory file covers: $file" >&2
  done
  sort -u "$MATCHED"
  [ -s "$ERRS" ] && { echo "note: some memory files are invalid; run memory-check" >&2; }
  exit 0
fi

# ------------------------------------------------------------ mode: write-index
if [ "$MODE" = "write-index" ]; then
  if [ -s "$ERRS" ]; then
    cat "$ERRS"
    echo "index not written: fix the errors above first"; exit 1
  fi
  gen_index > "$INDEX_FILE"
  echo "wrote $INDEX_FILE ($(wc -l < "$META" | tr -d ' ') area(s))"
  exit 0
fi

# ------------------------------------------------------------------ mode: check
find . \( -name .git -o -name node_modules -o -name vendor -o -name .venv -o -name venv \
          -o -name dist -o -name build -o -name __pycache__ \) -prune -o -type f -print \
  | sed 's#^\./##' | sort > "$FILES"

# The boilerplate template itself is full of placeholders by design.
if [ -f ".agent/.boilerplate" ]; then
  echo "note: .agent/.boilerplate found; checking as the template (placeholders allowed)"
  ALLOW_PLACEHOLDERS=1
fi
if printf '%s' "$SRC_DIR" | grep -Eq "$PLACEHOLDER_RE"; then
  [ "$ALLOW_PLACEHOLDERS" -eq 1 ] || { echo "ERROR --src-dir is an unfilled placeholder: $SRC_DIR (run the init-project workflow)"; exit 1; }
  SRC_DIR=""
fi

# 1. every paths entry still matches code
while IFS="$TAB" read -r m p; do
  [ -n "$p" ] || continue
  if printf '%s' "$p" | grep -Eq "$PLACEHOLDER_RE"; then continue; fi
  grep -Eq "^$(glob_re "$p")\$" "$FILES" \
    || err "$MEM_DIR/$m" "paths entry '$p' matches no file (moved or deleted code?)"
done < "$AREAS"

# 2. index is up to date
if [ ! -f "$INDEX_FILE" ]; then
  err "$INDEX_FILE" "file not found (run: bash scripts/memory-check.sh --write-index)"
else
  gen_index > "$TMP/index.expected"
  index_rows "$TMP/index.expected" > "$TMP/rows.expected"
  index_rows "$INDEX_FILE" > "$TMP/rows.actual"
  if ! cmp -s "$TMP/rows.expected" "$TMP/rows.actual"; then
    err "$INDEX_FILE" "out of date with the memory files (run: bash scripts/memory-check.sh --write-index)"
  fi
fi

# 3. every area is covered
if [ -n "$SRC_DIR" ]; then
  if [ ! -d "$SRC_DIR" ]; then
    err "$SRC_DIR" "--src-dir not found"
  else
    ALL_RE=""
    while IFS="$TAB" read -r _m p; do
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

# 4. placeholders
if [ "$ALLOW_PLACEHOLDERS" -eq 0 ]; then
  for target in AGENTS.md CLAUDE.md .agent .github; do
    [ -e "$target" ] || continue
    find "$target" -type f ! -name '_template.md' | sort | while IFS= read -r f; do
      found="$(grep -oE "$PLACEHOLDER_RE" "$f" 2>/dev/null | sort -u | paste -sd, -)"
      [ -z "$found" ] || err "$f" "unfilled placeholders $found (run the init-project workflow)"
    done
  done
fi

# 5. drift warnings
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
