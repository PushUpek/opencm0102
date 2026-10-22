# Route-0 parent-manager gate, resolver and message preparation

`records.notify_manager_message` composes 00630EE0's actual route-0 gate,
parent-manager policy, recipient resolver and shared message preparation. The
policy tuple is (club,1,1,null,0): manager status words are bypassed, unlike the
expiry policy tuple already covered by `club_notify_manager_chain`. Ancestor
checks still use 005FD480/005FD6B0 after the first hop. The selected manager
pointer persists; a later different manager does not replace it.

The oracle executes the original gate, policy, parent lookup, alternate lookup,
resolver, flag-read body and message constructor/setters in one call. Static
inventories are independently decoded against the unchanged source EXE, and
all mapped absolute references are checked before relocation. The only reached
observational boundaries are the dispatcher and a call observer at 00787618.
That observer records the manager pointer, preserves flags/EAX/stack and then
tail-enters unchanged 005FD210. Its result remains discarded by the original
gate. Source EXE, running game and live memory are untouched.

8192 cases combine eight graph profiles, all 256 flag-byte values, and four
relation profiles (absent, 399, 400, -1). Four clubs and two manager rows cover:

- Managers at ancestor depths 1, 2 and 3, both class branches, and signed IDs
  just below the cutoff versus eligible IDs 16/17.
- A below-cutoff manager at the root or first ancestor, followed by a different
  eligible manager: all 2048 such cases reject because selection is sticky.
- An eligible root manager: all 1024 cases admit before ancestor helper checks.
- A selected manager repeated at the next ancestor, including a relation-based
  rejection at one node followed by admission via the other class branch.

Every manager row has nonzero 9ACE/9A01 words, demonstrating the actual tuple's
status bypass. 16 nonreaction event types and signed message field conversions
are included. The nation/link record is always present; the source club's
nation and +71 ID remain the handoff arguments even when its recipient manager
comes from a parent.

Result: 5104 messages, 3088 rejections; resolved token 1 in 2550 cases and token
2 in 2554. Zero port differences, identical repeated acquisition, 224 deliberate
mutations detected across every graph/relation profile. The checker compares
capture count, observed recipient token, flag-read count, all four club flags
and 222 initialized bytes (excluding undefined stack padding). All fixture
sources are unchanged; original ABI, x87 and SEH state are preserved.

Run:

```sh
PYTHONDONTWRITEBYTECODE=1 python3 tools/penalty_oracle/run_notify_manager_message.py
```

[Machine-readable report and source hashes](../experiments/notify-manager-message-result.json).
Repeated/mutated corpora are removed; build keeps one reference corpus.

Scope: alternate lookup runs, but the initialized three eligible nation IDs
exclude the parent-link records, so successful alternate selection and its flag
mutations are not yet composed with the gate. The value API permits arbitrary
bounded graphs; this fixture does not establish exhaustive graph/alias coverage.
00786090 remains a capture adapter: no notification queue write occurs. Admitted
category-12 reactions, full expiry/cold refresh and live behavior remain open.
