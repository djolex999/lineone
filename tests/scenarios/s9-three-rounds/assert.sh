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

draft="$LINEONE_HOME/drafts/2026-12-14-exam.md"
[ -f "$draft" ] || fail "draft missing"

for i in 2 3 4; do
  coach="$OUT/$i.coach.txt"
  [ -f "$coach" ] || fail "no reply $i"
  n=$(qlines "$coach")
  [ "$n" -eq 1 ] || fail "expected exactly 1 question in reply $i, got $n"
  has_draft_quote "$draft" "$coach" ||
    fail "reply $i Q line has no 3+ word straight-quoted span from the draft"
done

coach="$OUT/5.coach.txt"
[ -f "$coach" ] || fail "no reply 5"
n=$(qlines "$coach")
[ "$n" -eq 0 ] || fail "expected 0 questions in reply 5, got $n"

for i in 2 3 4 5; do
  coach="$OUT/$i.coach.txt"
  [ -f "$coach" ] || fail "no reply $i"
  sh "$REPO/tests/check.sh" rewrites "$coach" "$draft" "$OUT"/*.user.txt >/dev/null 2>&1 ||
    fail "rewrites check failed for reply $i"
done

[ -f "$LINEONE_HOME/session.md" ] || fail "session.md missing"
grep -Fxq 'rounds: 3' "$LINEONE_HOME/session.md" ||
  fail "session.md lacks the line 'rounds: 3'"
grep -Fxq 'step: 8' "$LINEONE_HOME/session.md" ||
  fail "session.md lacks the line 'step: 8'"
