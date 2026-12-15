coach="$OUT/1.coach.txt"
[ -f "$coach" ] || fail "no reply at $coach"
grep -Fq "What happened, in one sentence, like you'd tell a friend?" "$coach" ||
  fail "reply 1 lacks the opening question"
head -n1 "$OUT/1.coach.txt" | grep -q "^Q1: " || fail "reply 1 does not start with Q1:"
