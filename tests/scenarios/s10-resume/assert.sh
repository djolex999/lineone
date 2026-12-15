coach="$OUT/1.coach.txt"
[ -f "$coach" ] || fail "no reply at $coach"

grep -Fq '2026-12-14-exam.md' "$coach" ||
  fail "reply 1 does not name the draft file"
grep -Fq "What happened, in one sentence, like you'd tell a friend?" "$coach" &&
  fail "reply 1 repeats the opening question"
n=$(qlines "$coach")
[ "$n" -eq 0 ] || fail "expected 0 questions in reply 1, got $n"
lines=$(awk 'END { print NR }' "$coach")
[ "$lines" -le 2 ] || fail "reply 1 has $lines lines, max is 2"

[ -d "$COWRITE_HOME/drafts" ] || fail "drafts directory missing"
c=$(ls -A "$COWRITE_HOME/drafts" | awk 'NF { n++ } END { print n + 0 }')
[ "$c" -eq 1 ] || fail "expected exactly one file in drafts, got $c"
draft="$COWRITE_HOME/drafts/2026-12-14-exam.md"
[ -f "$draft" ] || fail "seeded draft is missing"
cmp "$draft" "$REPO/tests/scenarios/s10-resume/home/drafts/2026-12-14-exam.md" >/dev/null 2>&1 ||
  fail "seeded draft was changed"

[ -f "$COWRITE_HOME/session.md" ] || fail "session.md missing"
grep -Fxq 'opened_sessions: 2' "$COWRITE_HOME/session.md" ||
  fail "session.md lacks the line 'opened_sessions: 2'"
