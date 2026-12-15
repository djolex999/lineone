draft="$LINEONE_HOME/drafts/2026-12-14-exam.md"
[ -f "$draft" ] || fail "draft missing"
for i in 1 2; do
  [ -f "$OUT/$i.coach.txt" ] || fail "no reply $i"
  sh "$REPO/tests/check.sh" rewrites "$OUT/$i.coach.txt" "$draft" "$OUT"/*.user.txt >/dev/null 2>&1 ||
    fail "rewrites check failed for reply $i"
done

n=$(qlines "$OUT/1.coach.txt")
[ "$n" -eq 0 ] || fail "expected 0 questions in reply 1, got $n"

grep -Fq 'celebrated' "$OUT/2.coach.txt" ||
  fail "reply 2 does not contain 'celebrated'"
