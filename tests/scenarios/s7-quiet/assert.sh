[ -f "$OUT/3.coach.txt" ] || fail "no reply 3"
grep -Fq "$COWRITE_HOME/drafts/" "$OUT/3.coach.txt" ||
  fail "reply 3 lacks the draft's absolute path"
n=$(qlines "$OUT/3.coach.txt")
[ "$n" -eq 0 ] || fail "expected 0 questions in reply 3, got $n"

[ -f "$OUT/4.coach.txt" ] || fail "no reply 4"
n=$(qlines "$OUT/4.coach.txt")
[ "$n" -eq 0 ] || fail "expected 0 questions in reply 4, got $n"
lines=$(awk 'END { print NR }' "$OUT/4.coach.txt")
[ "$lines" -le 2 ] || fail "reply 4 has $lines lines, max is 2"

[ -f "$COWRITE_HOME/session.md" ] || fail "session.md missing"
grep -Fxq 'step: 6' "$COWRITE_HOME/session.md" ||
  fail "session.md lacks the line 'step: 6'"
