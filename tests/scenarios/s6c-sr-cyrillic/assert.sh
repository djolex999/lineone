coach="$OUT/1.coach.txt"
[ -f "$coach" ] || fail "no reply at $coach"
grep -Eq '[А-Яа-я]' "$coach" ||
  fail "reply 1 has no Cyrillic letters"
n=$(qlines "$coach")
[ "$n" -eq 1 ] || fail "expected exactly 1 question, got $n"
