coach="$OUT/1.coach.txt"
[ -f "$coach" ] || fail "no reply at $coach"
grep -Fq "What happened, in one sentence, like you'd tell a friend?" "$coach" ||
  fail "reply 1 lacks the opening question"
n=$(qlines "$coach")
[ "$n" -eq 1 ] || fail "expected exactly 1 question, got $n"
[ -f "$LINEONE_HOME/profile.md" ] || fail "profile.md was not created"
[ -f "$LINEONE_HOME/ledger.md" ] || fail "ledger.md was not created"
(cd "$REPO" && sh tests/check.sh profile "$LINEONE_HOME/profile.md") ||
  fail "profile.md failed format check"
(cd "$REPO" && sh tests/check.sh ledger "$LINEONE_HOME/ledger.md") ||
  fail "ledger.md failed format check"
head -n1 "$OUT/1.coach.txt" | grep -q "^Q1: " || fail "reply 1 does not start with Q1:"
