#!/bin/sh
# Format checks for lineone state files and coach rewrites.

fail() { printf '%s\n' "$*" >&2; exit 1; }

check_ledger() {
  [ -f "$1" ] || fail "ledger: no such file: $1"
  re='^[|] [0-9]{4}-[0-9]{2}-[0-9]{2} [|] [^|]+ [|] (me|assisted|AI-written) [|] (yes|no) [|] [0-9]+ [|] ([0-9]+(,[0-9]+)*|-) [|]$'
  status=0
  while IFS= read -r line || [ -n "$line" ]; do
    case $line in
      '| '[0-9]*)
        if ! printf '%s\n' "$line" | grep -Eq "$re"; then
          printf 'ledger: invalid row: %s\n' "$line" >&2; status=1; continue
        fi
        if ! printf '%s\n' "$line" | awk -F'|' '
          { a=$6; u=$7; gsub(/^[ \t]+|[ \t]+$/,"",a); gsub(/^[ \t]+|[ \t]+$/,"",u)
            if (u=="-") next
            n=split(u,x,","); for(i=1;i<=n;i++) if (x[i]+0 > a+0) exit 1 }'; then
          printf 'ledger: useful exceeds asked: %s\n' "$line" >&2; status=1
        fi ;;
    esac
  done < "$1"
  return $status
}

check_summary() {
  [ -f "$1" ] || fail "summary: no such file: $1"
  awk -F'|' -v file="$1" '
    /^[|] [0-9]/ {
      n++
      gsub(/^[ \t]+|[ \t]+$/, "", $4); gsub(/^[ \t]+|[ \t]+$/, "", $5)
      gsub(/^[ \t]+|[ \t]+$/, "", $6); gsub(/^[ \t]+|[ \t]+$/, "", $7)
      if ($4 == "me") me++; else if ($4 == "assisted") assisted++; else if ($4 == "AI-written") ai++
      if ($5 == "yes") yes++
      asked += $6
      if ($7 != "-") useful += split($7, x, ",")
    }
    END {
      if (n == 0) { print "summary: no data rows: " file > "/dev/stderr"; exit 1 }
      p = (asked > 0) ? int(useful * 100 / asked + 0.5) : 0
      printf "posts: %d\n", n
      printf "who: me %d, assisted %d, AI-written %d\n", me, assisted, ai
      printf "first sentence in session 1: %d of %d\n", yes, n
      printf "useful questions: %d of %d (%d%%)\n", useful, asked, p
    }
  ' "$1"
}

check_profile() {
  [ -f "$1" ] || fail "profile: no such file: $1"
  re='^- [^|]+ [|] seen: [0-9]{4}-[0-9]{2}-[0-9]{2}(, [0-9]{4}-[0-9]{2}-[0-9]{2})*$'
  status=0; count=0
  while IFS= read -r line || [ -n "$line" ]; do
    case $line in
      '- '*)
        count=$((count + 1))
        if [ "$count" -gt 5 ]; then
          printf 'profile: more than 5 habits: %s\n' "$line" >&2; status=1
        fi
        if ! printf '%s\n' "$line" | grep -Eq "$re"; then
          printf 'profile: invalid habit: %s\n' "$line" >&2; status=1
        fi ;;
    esac
  done < "$1"
  return $status
}

banned_grep() {
  opts=$1; shift
  grep -Fi "$opts" \
    -e 'you could say' -e 'you could write' -e 'how about:' -e 'try this:' \
    -e "here's a version" -e 'something like "' -e 'na primer: "' \
    -e 'mogao bi da napises' -e 'mogao bi da napišeš' \
    -e 'mozes da napises' -e 'možeš da napišeš' -e 'evo verzije' \
    -- "$@"
}

check_rewrites() {
  coach=$1; shift
  [ -f "$coach" ] || fail "rewrites: no such file: $coach"
  status=0
  if banned_grep -q "$coach" 2>/dev/null; then
    printf 'rewrites: rewrite phrase found:\n' >&2
    banned_grep -n "$coach" >&2 || :
    status=1
  fi
  if ! awk '
    BEGIN {
      n_always = split("What happened, in one sentence, like you\047d tell a friend?~What\047s the one thing you\047d want a reader to remember?~Say it badly.~What surprised you?~What would you tell someone who asked you this over coffee?", always, "~")
      open_q = "„"; close_q = "“"; status = 0
    }
    FILENAME == ARGV[1] { coach[++nc] = $0; next }
    { allowed = allowed $0 "\n" }
    END {
      for (i = 1; i <= nc; i++) {
        line = coach[i]; rest = line
        while ((a = index(rest, "\"")) > 0) {
          rest = substr(rest, a + 1); b = index(rest, "\"")
          if (b == 0) break
          span = substr(rest, 1, b - 1); rest = substr(rest, b + 1)
          if (!span_ok(span, line)) status = 1
        }
        rest = line
        while ((a = index(rest, open_q)) > 0) {
          rest = substr(rest, a + length(open_q)); b = index(rest, close_q)
          if (b == 0) break
          span = substr(rest, 1, b - 1); rest = substr(rest, b + length(close_q))
          if (!span_ok(span, line)) status = 1
        }
      }
      exit status
    }
    function span_ok(span, line,   t, nw, w, k) {
      t = span; gsub(/^[ \t\r]+|[ \t\r]+$/, "", t)
      if (t == "") return 1
      for (k = 1; k <= n_always; k++) if (t == always[k]) return 1
      nw = split(t, w, /[ \t\r]+/)
      if (nw < 4) return 1
      if (index(allowed, span) > 0) return 1
      printf "rewrites: unapproved quote: %s\n  line: %s\n", span, line > "/dev/stderr"
      return 0
    }
  ' "$coach" "$@"; then
    status=1
  fi
  return $status
}

expect_pass() {
  label=$1; shift
  if ! "$@" >/dev/null 2>&1; then
    printf 'selftest: expected pass: %s\n' "$label" >&2; st_fail=1
  fi
}

expect_fail() {
  label=$1; shift
  if "$@" >/dev/null 2>&1; then
    printf 'selftest: expected fail: %s\n' "$label" >&2; st_fail=1
  fi
}

expect_output() {
  label=$1; want=$2; shift 2
  if ! got=$("$@" 2>&1) || [ "$got" != "$want" ]; then
    printf 'selftest: expected output: %s\nwant:\n%s\ngot:\n%s\n' "$label" "$want" "$got" >&2; st_fail=1
  fi
}

selftest() {
  dir=${0%/*}; [ "$dir" = "$0" ] && dir=.
  fix="$dir/fixtures"; st_fail=0
  expect_pass "ledger.good" sh "$0" ledger "$fix/ledger.good.md"
  expect_fail "ledger.bad" sh "$0" ledger "$fix/ledger.bad.md"
  expect_pass "profile.good" sh "$0" profile "$fix/profile.good.md"
  expect_fail "profile.bad" sh "$0" profile "$fix/profile.bad.md"
  expect_pass "coach.clean" sh "$0" rewrites "$fix/coach.clean.txt" "$fix/draft.txt"
  expect_fail "coach.rewrite" sh "$0" rewrites "$fix/coach.rewrite.txt" "$fix/draft.txt"
  want='posts: 4
who: me 2, assisted 1, AI-written 1
first sentence in session 1: 3 of 4
useful questions: 6 of 18 (33%)'
  expect_output "summary.four" "$want" sh "$0" summary "$fix/ledger.four.md"
  return $st_fail
}

usage() {
  printf 'usage: %s ledger <file> | profile <file> | summary <file> | rewrites <coach> [allowed...] | selftest | run <scenario>\n' "$0" >&2
}

run() {
  [ $# -eq 1 ] || { usage; exit 2; }
  id=$1
  d=${0%/*}; [ "$d" = "$0" ] && d=.
  REPO=$(cd "$d/.." && pwd)
  export REPO
  scen="$REPO/tests/scenarios/$id"
  [ -d "$scen" ] || { usage; exit 2; }

  W=$(mktemp -d)
  HOME_DIR=$(mktemp -d)/lineone-home
  LINEONE_HOME=$HOME_DIR
  if [ -d "$scen/home" ]; then
    cp -R "$scen/home" "$LINEONE_HOME"
    find "$LINEONE_HOME" -type f | while IFS= read -r f; do
      tmp="$f.tmp.$$"
      sed "s|__LINEONE_HOME__|$LINEONE_HOME|g" "$f" > "$tmp" && mv "$tmp" "$f"
    done
  fi
  export LINEONE_HOME

  mkdir -p "$W/.claude/skills/lineone"
  if [ -f "$REPO/SKILL.md" ]; then
    cp "$REPO/SKILL.md" "$W/.claude/skills/lineone/SKILL.md"
  fi
  if [ -d "$REPO/templates" ]; then
    cp -R "$REPO/templates" "$W/.claude/skills/lineone/templates"
  fi

  OUT=$(mktemp -d)
  n=0
  cont=
  while IFS= read -r line || [ -n "$line" ]; do
    [ -n "$line" ] || continue
    n=$((n + 1))
    msg=$line
    # Slash commands are not assumed to work in print mode, so rewrite /lineone as a plain message.
    case $line in
      /lineone*) msg="Use the lineone skill.${line#/lineone}" ;;
    esac
    printf '%s\n' "$msg" > "$OUT/$n.user.txt"
    (cd "$W" && claude -p "$msg" --permission-mode acceptEdits \
      --allowedTools "Read Edit Write Glob Grep Bash(printenv LINEONE_HOME) Bash(printenv HOME) Bash(date +%F) Bash(mkdir:*) Bash(ls:*) Bash(cp:*)" \
      --settings '{"permissions":{"deny":["Read(~/.lineone/**)","Edit(~/.lineone/**)"]}}' \
      --add-dir "$LINEONE_HOME" --add-dir "$W" $cont </dev/null) > "$OUT/$n.coach.txt"
    cont=--continue
  done < "$scen/turns.txt"

  reason_file="$OUT/.reason"
  (
    # UTF-8 so character classes in assert.sh (Cyrillic, č ć š ž đ) match characters, not bytes.
    LC_ALL=en_US.UTF-8; export LC_ALL
    fail() { printf '%s' "$1" > "$reason_file"; exit 1; }
    qlines() {
      c=$(grep -Ec '^Q[0-9]+: ' "$1" 2>/dev/null) || :
      printf '%s\n' "${c:-0}"
    }
    . "$scen/assert.sh"
  )
  rc=$?
  if [ "$rc" -eq 0 ]; then
    printf 'PASS %s\n' "$id"
  else
    reason=$(cat "$reason_file" 2>/dev/null)
    [ -n "$reason" ] || reason="assert exited $rc"
    printf 'FAIL %s: %s\n' "$id" "$reason"
  fi
  printf 'transcript: %s\n' "$OUT"
  [ "$rc" -eq 0 ]
}

main() {
  [ $# -ge 1 ] || fail "usage: $0 ledger <file> | profile <file> | summary <file> | rewrites <coach> [allowed...] | selftest"
  mode=$1; shift
  case $mode in
    ledger) [ $# -eq 1 ] || fail "usage: $0 ledger <file>"; check_ledger "$1" ;;
    profile) [ $# -eq 1 ] || fail "usage: $0 profile <file>"; check_profile "$1" ;;
    summary) [ $# -eq 1 ] || fail "usage: $0 summary <file>"; check_summary "$1" ;;
    rewrites) [ $# -ge 1 ] || fail "usage: $0 rewrites <coach> [allowed...]"; check_rewrites "$@" ;;
    selftest) selftest ;;
    run) run "$@" ;;
    *) fail "unknown mode: $mode" ;;
  esac
}

main "$@"