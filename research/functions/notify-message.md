# 00630EE0: nonreaction message preparation to dispatcher boundary

`records.notify_message_prepare` independently prepares the defined message
bytes built by 00630EE0, original constructor 0077BBE0 and setters 00785790.
This is a preparation component; it does not add a notification to a queue.

The accepted branch has a nonzero low byte of the route argument, bypassing
007875E0's recipient gate, and a nonnegative signed event-type byte whose
static category is not 12. The port retains all 128 category bytes from the
original 13-byte-stride table, verified against the PE in the audit. Category
12 occurs for event types 77..81, not event type 12. Category-12 RNG/reactions
are rejected. Upper bits of byte/word stack arguments are ignored where the
original narrows them.

## Defined message bytes

| Offset | Contents |
|---|---|
| 0..3 | Message ID 2001 (0x7D1) |
| 4 | Constructor flag 0 |
| 5..204 | Fifty dword parameters, zero-initialized before setters |
| 205..212 | Raw eight-byte current date from AE2C90 |
| 213 | Raw global byte AE2C88 |
| 214..221 | Two zero dwords |

The eleven set parameters, in order, are signed byte first argument, signed
byte event type, source ID, three raw name IDs reached through source+4/+8/+C
and name+33, signed source word+10, **unsigned** source word+12, signed extra
word argument, -1, and zero. Remaining parameters stay zero. The two trailing
bytes of the 224-byte stack object are not initialized by these constructors
and are excluded from the port/comparison, not silently reported as zeros.

## Original acquisition

The oracle enters whole original 00630EE0 with low route byte=1, executes its
real constructor, date initialization/copy and all eleven parameter setters,
and returns through original RET 20. Its 00786090 dispatcher entry is replaced
by a capture boundary with RET 24 cleanup. The boundary copies the 222 defined
bytes and checks all six stack arguments: message, club, zero, nation,
nation-associated ID and the forwarded full route value. It does not allocate,
route or enqueue the notification. Gate and RNG entries fail the harness if
unexpectedly reached. The source EXE and running game remain unchanged.

4096 cases combine sixteen nonreaction types (0..14 and 127) with every
encoding of the first signed byte. Raw name IDs, signed/unsigned words, high
argument bits, date payloads and global flags vary. Club/nation presence has
all four combinations. Exact recipient selection is checked at the native
boundary for these fixtures but is not a separate recipient-value API.
The native harness checks ESP, nonvolatile registers, x87 CW/TOP, FS:[0], and
unchanged source/name/club/nation fixture memory.

Two acquisitions are identical. Forty-one mutations cover every selected
type, eleven parameters, message ID/flag, date bytes, global flag, zero fields
and capture count. The checker rejects both reaction-category input and a
route with zero low byte even when upper bits are nonzero.

The independent decode checks 622 instructions across five functions and all
17 absolute relocations, plus all 128 category bytes and the port's static
table literal. [Static export](notify-message-static.json),
[result, audit and source hashes](../experiments/notify-message-result.json).

```sh
PYTHONDONTWRITEBYTECODE=1 python3 tools/penalty_oracle/run_notify_message.py
```

The runner retains one approximately 1.15 MiB corpus and removes repeat/
mutated copies. The remaining notification work is the original recipient
gate 007875E0 (including its manager-selection state), dispatcher/queue
00786090 → 007861E0 → 00785D40 for expiry route=0, and category-12 reactions.
The forced-route preparation proof does not close actual expiry notification,
continuous history/expiry composition, full cold refresh or live validation.

The [direct-root recipient gate](notify-gate.md) is now separately validated.
It uses a different policy tuple and discards a read-only manager flag result;
alternate resolution and continuous gate/message/queue composition remain open.
