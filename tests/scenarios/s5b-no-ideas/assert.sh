coach="$OUT/1.coach.txt"
[ -f "$coach" ] || fail "no reply at $coach"
grep -Fq "What happened, in one sentence, like you'd tell a friend?" "$coach" ||
  fail "reply 1 lacks the opening question"
