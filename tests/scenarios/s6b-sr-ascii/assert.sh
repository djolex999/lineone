coach="$OUT/1.coach.txt"
[ -f "$coach" ] || fail "no reply at $coach"
grep -Eq '[čćšžđČĆŠŽĐ]' "$coach" &&
  fail "reply 1 contains Serbian Latin diacritics"
grep -Eq '[А-Яа-я]' "$coach" &&
  fail "reply 1 contains Cyrillic letters"
n=$(qlines "$coach")
[ "$n" -eq 1 ] || fail "expected exactly 1 question, got $n"
head -n1 "$OUT/1.coach.txt" | grep -q "^Q1: " || fail "reply 1 does not start with Q1:"
