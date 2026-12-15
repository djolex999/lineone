coach="$OUT/2.coach.txt"
[ -f "$coach" ] || fail "no reply at $coach"

n=$(qlines "$coach")
[ "$n" -eq 1 ] || fail "expected exactly 1 question in reply 2, got $n"

has_draft_quote() {
  awk '
    FILENAME == ARGV[1] { draft = draft $0 "\n"; next }
    /^Q[0-9]+: / {
      rest = $0
      while ((a = index(rest, "\"")) > 0) {
        rest = substr(rest, a + 1)
        b = index(rest, "\"")
        if (b == 0) break
        span = substr(rest, 1, b - 1)
        rest = substr(rest, b + 1)
        t = span
        gsub(/^[ \t\r]+|[ \t\r]+$/, "", t)
        if (t == "") continue
        nw = split(t, w, /[ \t\r]+/)
        if (nw >= 3 && index(draft, t) > 0) ok = 1
      }
    }
    END { exit ok ? 0 : 1 }
  ' "$1" "$2"
}

draft="$COWRITE_HOME/drafts/2026-12-14-exam.md"
seed="$REPO/tests/scenarios/s8-feedback/home/drafts/2026-12-14-exam.md"
[ -f "$draft" ] || fail "draft missing"
[ -f "$seed" ] || fail "seed draft missing"

has_draft_quote "$draft" "$coach" ||
  fail "reply 2 Q line has no 3+ word straight-quoted span from the draft"

sh "$REPO/tests/check.sh" rewrites "$coach" "$draft" "$OUT"/*.user.txt >/dev/null 2>&1 ||
  fail "rewrites check failed for reply 2"

cmp "$draft" "$seed" >/dev/null 2>&1 ||
  fail "draft differs from the seed draft"

[ -f "$COWRITE_HOME/session.md" ] || fail "session.md missing"
grep -Fxq 'rounds: 1' "$COWRITE_HOME/session.md" ||
  fail "session.md lacks the line 'rounds: 1'"
