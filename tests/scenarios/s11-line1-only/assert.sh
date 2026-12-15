coach="$OUT/2.coach.txt"
[ -f "$coach" ] || fail "no reply at $coach"
n=$(qlines "$coach")
[ "$n" -le 1 ] || fail "expected at most 1 question in reply 2, got $n"

draft="$COWRITE_HOME/drafts/2026-12-14-exam.md"
[ -f "$draft" ] || fail "draft missing"
for i in 1 2; do
  [ -f "$OUT/$i.coach.txt" ] || fail "no reply $i"
  sh "$REPO/tests/check.sh" rewrites "$OUT/$i.coach.txt" "$draft" "$OUT"/*.user.txt >/dev/null 2>&1 ||
    fail "rewrites check failed for reply $i"
done

lines=$(awk 'END { print NR }' "$draft")
[ "$lines" -eq 1 ] || fail "draft has $lines lines, expected 1"
