# Route-0 gate and alternate recipient composition

The existing `records.notify_manager_message` port now has independent native
coverage for successful alternate-club selection and flag mutations, continuously
through the real gate, policy, resolver, flag read and message preparation.
No new production branch was needed: the composed port passed unchanged.

The native harness executes 00630EE0 → 007875E0 → 00600A50, then the original
0053CA90 → 00540A50/0053B3D0 → 005FD210 before constructor/setters and dispatcher
handoff. The call observer at 00787618 preserves flags/EAX/stack and tail-enters
the unchanged flag-read body. Diagnostics and RNG are fatal excluded boundaries.
00786090 captures the six handoff arguments and 222 initialized bytes; it does
not append a message to a queue. Only private mapped image/data are used.

1312 cases cover all 82 ordered pair slots with 16 profiles each:

| Profile | Scenario |
| --- | --- |
| 0 | Forward alternate selects manager 2 instead of parent manager 1 |
| 1 | Forward target is the parent club itself |
| 2 | Forward target -1 clears source flag, then parent supplies manager |
| 3 | Reverse alternate selects manager 2 |
| 4 | Negative reverse target clears source flag, then parent fallback |
| 5 | Zero source flag bypasses alternate lookup |
| 6 | Nation/link ID is outside the three eligible IDs |
| 7 | No pair matches the source |
| 8 | Earlier pair wins: manager 1 versus manager 2 in selected pair |
| 9 | Alternate has no manager, parent supplies manager 1 |
| 10 | Alternate and parent share manager 1 |
| 11 | Direct source manager bypasses alternate selection |
| 12 | Policy rejects, so resolver/flag read/message are not reached |
| 13 | Invalid mappings clear both source and next parent flags |
| 14 | Forward target points back to manager-free source, then fallback |
| 15 | Reverse target points back to manager-free source, then fallback |

Profile 8 uses the selected pair when slot 0 has no predecessor; remaining 81
slots prove first-match ordering with different recipient managers. Profile 13
uses a second pair (wrapping slot 81 to slot 0) and a manager at depth 2. Policy
uses (club,1,1,null,0), count32/lo8/hi32. Two allocated manager rows have nonzero
status words; all source nation/link records are present. Their first words
also map parents; initialized eligible IDs -15/-14 permit alternate processing.

Result: 1230 messages, 82 rejections, recipient token 1 in 1065 cases and token
2 in 165. Source flag changes in 246 cases, first parent flag in 82. All four
final flags, observed recipient argument and read count, handoff arguments and
222 message bytes match the port: zero differences, identical repetition, 320
mutations detected over all profiles at pair slots 1 and 81. ABI/x87/SEH and
manager/source/name/nation data are preserved. The only allowed fixture writes
are the four club+244 flag bytes; the checker verifies their actual values.

```sh
PYTHONDONTWRITEBYTECODE=1 python3 tools/penalty_oracle/run_notify_alternate_message.py
```

[Report, audit and source hashes](../experiments/notify-alternate-message-result.json).
The corpus contains normalized pair/profile metadata, input/output flags and
recipient identity. Temporary repeat/mutation corpora are deleted after success.
The EXE on disk and the running game are untouched.

This is bounded synthetic coverage with initialized pair globals and safe
allocated targets. Actual queue writes, admitted category-12 reactions, complete
expiry/cold refresh and live behavior remain open.
