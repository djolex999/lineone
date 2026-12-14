#!/bin/sh
# Format checks for cowrite state files and coach rewrites.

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

selftest() {
  dir=${0%/*}; [ "$dir" = "$0" ] && dir=.
  fix="$dir/fixtures"; st_fail=0
  expect_pass "ledger.good" sh "$0" ledger "$fix/ledger.good.md"
  expect_fail "ledger.bad" sh "$0" ledger "$fix/ledger.bad.md"
  expect_pass "profile.good" sh "$0" profile "$fix/profile.good.md"
  expect_fail "profile.bad" sh "$0" profile "$fix/profile.bad.md"
  expect_pass "coach.clean" sh "$0" rewrites "$fix/coach.clean.txt" "$fix/draft.txt"
  expect_fail "coach.rewrite" sh "$0" rewrites "$fix/coach.rewrite.txt" "$fix/draft.txt"
  return $st_fail
}

main() {
  [ $# -ge 1 ] || fail "usage: $0 ledger <file> | profile <file> | rewrites <coach> [allowed...] | selftest"
  mode=$1; shift
  case $mode in
    ledger) [ $# -eq 1 ] || fail "usage: $0 ledger <file>"; check_ledger "$1" ;;
    profile) [ $# -eq 1 ] || fail "usage: $0 profile <file>"; check_profile "$1" ;;
    rewrites) [ $# -ge 1 ] || fail "usage: $0 rewrites <coach> [allowed...]"; check_rewrites "$@" ;;
    selftest) selftest ;;
    *) fail "unknown mode: $mode" ;;
  esac
}

main "$@"