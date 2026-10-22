# Route-0 preparation with manager-free parent clubs

`records.notify_parent_message` extends route-0 gate/preparation to a bounded
four-node club graph. Root manager identity remains selected during original
policy traversal. Ancestors in this fixture have no manager. An eligible root
manager admits immediately, regardless of its status fields; otherwise traversal
ends at a lower-partition club and rejects before inspecting message fields.

The native oracle executes original 00630EE0 → 007875E0 → 00600A50, including
005409B0 and 0053B3D0 for parent traversal. Admitted cases use the original
direct-root resolver, flag read, constructor and setters. Existing static audits
verify original instruction bytes, branch/call targets and relocated operands.
There is no replacement gate or parent lookup. Diagnostics and reaction RNG
are fatal boundaries. 00786090 remains a capture adapter, checking six handoff
arguments and copying only the 222 initialized message bytes, without enqueue.

4096 cases cover lengths 1..4, forward/reverse slot order, eight root profiles,
signed manager-ID boundaries, nonzero status words, 16 admitted nonreaction
event types and all 256 first-byte values. There are 2048 admissions and 2048
rejections, including 512 rejected type-77 inputs without entering reactions.
The nation/link record is present in every case: club+53 supplies the message
handoff nation and its +71 ID, while the record's first word selects the parent.
All four clubs, link records, source/names and manager row are unchanged after
execution; ABI, x87 and SEH are checked. Repeated acquisition is identical.

The checker compares the admission result and all message bytes. 46 deliberate
mutations are detected: 32 capture/payload corruptions, eight cyclic graphs and
six unsafe parent links. Cycles and unsafe links are rejected by the value API;
these mutations do not execute invalid graphs in the original program.

Run:

```sh
PYTHONDONTWRITEBYTECODE=1 python3 tools/penalty_oracle/run_notify_parent_message.py
```

[Result and source hashes](../experiments/notify-parent-message-result.json).
Only the original corpus remains in build; repeated/mutated corpora are removed.

Still open: ancestors with managers, the gate composed with parent-manager
resolution after admission, admitted category-12 reactions, actual queue writes,
full expiry/cold refresh and live behavior. This does not prove complete parent
gate coverage or enqueue a notification.
