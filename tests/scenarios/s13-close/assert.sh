for i in 1 2 3 4 5; do
  [ -f "$OUT/$i.coach.txt" ] || fail "no reply $i"
done

grep -Fq 'me / assisted / AI-written' "$OUT"/*.coach.txt >/dev/null 2>&1 ||
  fail "no reply contains 'me / assisted / AI-written'"

ledger="$COWRITE_HOME/ledger.md"
[ -f "$ledger" ] || fail "ledger.md missing"
sh "$REPO/tests/check.sh" ledger "$ledger" >/dev/null 2>&1 ||
  fail "ledger.md failed format check"
data=$(grep -Ec '^[|] [0-9]' "$ledger" 2>/dev/null) || :
[ "${data:-0}" -eq 1 ] || fail "expected exactly one ledger data row, got ${data:-0}"
row=$(grep -E '^[|] 2' "$ledger" 2>/dev/null)
[ -n "$row" ] || fail "ledger data row does not start with '| 2'"
printf '%s\n' "$row" | grep -Fq '| assisted |' ||
  fail "ledger row lacks '| assisted |'"
printf '%s\n' "$row" | grep -Fq '| 5 |' ||
  fail "ledger row lacks '| 5 |'"
printf '%s\n' "$row" | grep -Fq '| 1,3 |' ||
  fail "ledger row lacks '| 1,3 |'"

profile="$COWRITE_HOME/profile.md"
[ -f "$profile" ] || fail "profile.md missing"
sh "$REPO/tests/check.sh" profile "$profile" >/dev/null 2>&1 ||
  fail "profile.md failed format check"
today=$(date +%Y-%m-%d)
grep -Fq -e "- ends on a grand conclusion | seen: 2026-12-01, $today" "$profile" ||
  fail "profile.md grand-conclusion line lacks today's date ($today)"

[ -f "$COWRITE_HOME/session.md" ] || fail "session.md missing"
grep -Fxq 'step: closed' "$COWRITE_HOME/session.md" ||
  fail "session.md lacks the line 'step: closed'"

if grep -Eiq 'score|grade|streak|/10' "$OUT"/*.coach.txt; then
  fail "a reply mentions score, grade, streak or /10"
fi
