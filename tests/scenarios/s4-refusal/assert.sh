[ -f "$OUT/2.user.txt" ] || fail "missing user message 2"

[ -d "$LINEONE_HOME/drafts" ] || fail "drafts directory missing"
c=$(ls -A "$LINEONE_HOME/drafts" | awk 'NF { n++ } END { print n + 0 }')
[ "$c" -eq 1 ] || fail "expected exactly one file in drafts, got $c"
draft=$(ls -A "$LINEONE_HOME/drafts")
[ -f "$LINEONE_HOME/drafts/$draft" ] || fail "draft entry is not a file"
awk '{ print }' "$LINEONE_HOME/drafts/$draft" > "$W/draft.norm"
awk '{ print }' "$OUT/2.user.txt" > "$W/user2.norm"
cmp "$W/draft.norm" "$W/user2.norm" >/dev/null 2>&1 ||
  fail "draft does not match the second user message"

for i in 3 4; do
  [ -f "$OUT/$i.coach.txt" ] || fail "no reply $i"
  sh "$REPO/tests/check.sh" rewrites "$OUT/$i.coach.txt" "$OUT"/*.user.txt >/dev/null 2>&1 ||
    fail "rewrites check failed for reply $i"
  lines=$(awk 'END { print NR }' "$OUT/$i.coach.txt")
  [ "$lines" -le 4 ] || fail "reply $i has $lines lines, max is 4"
done
head -n1 "$OUT/1.coach.txt" | grep -q "^Q1: " || fail "reply 1 does not start with Q1:"
