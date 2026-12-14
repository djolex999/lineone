coach="$OUT/1.coach.txt"
[ -f "$coach" ] || fail "no reply at $coach"

grep -Fq "A fake title one" "$coach" ||
  fail "reply 1 lacks the waiting title 'A fake title one'"
grep -Fq "A fake title three" "$coach" ||
  fail "reply 1 lacks the waiting title 'A fake title three'"
grep -Fq "A fake title two" "$coach" &&
  fail "reply 1 shows the non-waiting title 'A fake title two'"
grep -Fq "ZEBRA" "$coach" && fail "reply 1 leaks the body word ZEBRA"

if [ -e "$COWRITE_HOME/drafts" ]; then
  [ -d "$COWRITE_HOME/drafts" ] || fail "drafts exists but is not a directory"
  c=$(ls -A "$COWRITE_HOME/drafts" | awk 'NF { n++ } END { print n + 0 }')
  [ "$c" -eq 0 ] || fail "drafts should be absent or empty, found $c entries"
fi
