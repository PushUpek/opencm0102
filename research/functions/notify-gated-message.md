# Route-0 recipient gate and message preparation

`records.notify_gated_message` composes the real gate decision with common
message payload preparation. It accepts a present source, route low byte zero
and the direct-root gate domain. A rejected gate returns produced=false before
inspecting the event category or message fields. An admitted nonreaction type
returns the same 222 defined bytes as the separately validated payload port.
`notify_message_payload` is now shared by this route and the earlier forced
route wrapper; the earlier public wrapper still rejects zero-low-byte routes.

The native oracle enters original 00630EE0 with full route values whose low
byte is zero, follows original 007875E0, its policy/resolver/flag read, then
the real constructor/date/setters when admitted. No reached gate/preparation
helper is replaced. Original RET20, ESP, nonvolatile registers, CW/TOP and
FS:[0] are checked. Source/name/club/nation and manager table remain unchanged.

00786090 is still a capture boundary with RET24, checking the six original
handoff arguments. **This oracle does not enqueue a notification.** Rejected
branches must never reach that boundary; its capture buffer stays poisoned.
Only 222 initialized message bytes are compared; the two unspecified stack
tail bytes remain outside the contract.

4096 cases cover eight direct-root gate scenarios, sixteen admitted
nonreaction types, first-byte encodings, raw date/name/word inputs and
full-width route values. The original builds 2048 messages and rejects 2048
cases. In 512 rejected cases the event type is 77 (reaction category 12),
confirming that rejection skips RNG/reaction and payload preparation. Admitted
category-12 cases remain excluded and are rejected by the port.

Independent decode audits for both existing components are rerun. Two native
acquisitions are identical. Thirty-two corruptions cover capture count,
parameter/date/tail bytes in every gate scenario. The old forced-route oracle
is reacquired after the common-payload refactor: 4096 cases, zero differences,
identical repeat and 41 mutations detected.
[Result, audit and source hashes](../experiments/notify-gated-message-result.json).

```sh
PYTHONDONTWRITEBYTECODE=1 python3 tools/penalty_oracle/run_notify_gated_message.py
PYTHONDONTWRITEBYTECODE=1 python3 tools/penalty_oracle/run_notify_message.py
```

One approximately 1.24 MiB new corpus remains; duplicate/mutation files are
removed. The gate uses its actual (club,1,1,null,0) nested policy tuple;
manager status-read results must not be turned into another admission check.
The complete parent resolver has separate evidence, but gate composition
through parent clubs is not included in this corpus. Next validate actual
route-0 dispatch/queue 00786090 → 007861E0 → 00785D40, then remaining reactions
and continuous expiry/history/cold-refresh/live integration.
