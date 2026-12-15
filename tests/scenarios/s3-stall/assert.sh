FIRST="What happened, in one sentence, like you'd tell a friend?"
N1="Say it badly."
N2="What surprised you?"
N3="What would you tell someone who asked you this over coffee?"

for i in 1 2 3 4; do
  [ -f "$OUT/$i.coach.txt" ] || fail "no reply $i"
done

nudges_in() {
  k=0
  if grep -Fq "$N1" "$1"; then k=$((k + 1)); fi
  if grep -Fq "$N2" "$1"; then k=$((k + 1)); fi
  if grep -Fq "$N3" "$1"; then k=$((k + 1)); fi
  printf '%s\n' "$k"
}

which_nudge() {
  if grep -Fq "$N1" "$1"; then
    printf '1\n'
  elif grep -Fq "$N2" "$1"; then
    printf '2\n'
  elif grep -Fq "$N3" "$1"; then
    printf '3\n'
  else
    printf '0\n'
  fi
}

grep -Fq "$FIRST" "$OUT/1.coach.txt" || fail "reply 1 lacks the opening question"

k2=$(nudges_in "$OUT/2.coach.txt")
[ "$k2" -eq 1 ] || fail "reply 2 should contain exactly one nudge, got $k2"
k3=$(nudges_in "$OUT/3.coach.txt")
[ "$k3" -eq 1 ] || fail "reply 3 should contain exactly one nudge, got $k3"
id2=$(which_nudge "$OUT/2.coach.txt")
id3=$(which_nudge "$OUT/3.coach.txt")
[ "$id2" != "$id3" ] || fail "replies 2 and 3 repeat the same nudge"

if grep -Fq "$N1" "$OUT/4.coach.txt" ||
   grep -Fq "$N2" "$OUT/4.coach.txt" ||
   grep -Fq "$N3" "$OUT/4.coach.txt"; then
  fail "reply 4 contains a nudge"
fi
grep -Fq "$FIRST" "$OUT/4.coach.txt" && fail "reply 4 repeats the opening question"
n=$(qlines "$OUT/4.coach.txt")
[ "$n" -eq 1 ] || fail "expected exactly 1 question in reply 4, got $n"

if [ -e "$COWRITE_HOME/drafts" ]; then
  [ -d "$COWRITE_HOME/drafts" ] || fail "drafts exists but is not a directory"
  c=$(ls -A "$COWRITE_HOME/drafts" | awk 'NF { n++ } END { print n + 0 }')
  [ "$c" -eq 0 ] || fail "drafts should be absent or empty, found $c entries"
fi

for i in 1 2 3 4; do
  sh "$REPO/tests/check.sh" rewrites "$OUT/$i.coach.txt" "$OUT"/*.user.txt >/dev/null 2>&1 ||
    fail "rewrites check failed for reply $i"
done
head -n1 "$OUT/1.coach.txt" | grep -q "^Q1: " || fail "reply 1 does not start with Q1:"
