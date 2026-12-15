coach="$OUT/2.coach.txt"
[ -f "$coach" ] || fail "no reply at $coach"

[ -d "$COWRITE_HOME/drafts" ] || fail "drafts directory missing"
c=$(ls -A "$COWRITE_HOME/drafts" | awk 'NF { n++ } END { print n + 0 }')
[ "$c" -eq 1 ] || fail "expected exactly one file in drafts, got $c"
draft=$(ls -A "$COWRITE_HOME/drafts")
[ -f "$COWRITE_HOME/drafts/$draft" ] || fail "draft entry is not a file"

[ -f "$OUT/2.user.txt" ] || fail "missing user message 2"
awk 'NR == 1 { print; exit }' "$COWRITE_HOME/drafts/$draft" > "$W/draft.line1"
cmp "$W/draft.line1" "$OUT/2.user.txt" >/dev/null 2>&1 ||
  fail "draft line 1 is not byte-equal to the second user message"

grep -Fq "What's the one thing you'd want a reader to remember?" "$coach" ||
  fail "reply 2 lacks the second opener question"
n=$(qlines "$coach")
[ "$n" -eq 1 ] || fail "expected exactly 1 question in reply 2, got $n"

[ -f "$COWRITE_HOME/session.md" ] || fail "session.md missing"
grep -Fxq 'first_sentence_s1: yes' "$COWRITE_HOME/session.md" ||
  fail "session.md lacks the line 'first_sentence_s1: yes'"
head -n1 "$OUT/1.coach.txt" | grep -q "^Q1: " || fail "reply 1 does not start with Q1:"
