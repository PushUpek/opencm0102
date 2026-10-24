# Active player-update event into the real queue: E1–E10 — 2026-10-23

This extends D's absent/stale receiver boundary to actual queue insertion:
004D9460→7861E0→785D40→784EB0/785670→786010/417C10. The input event is
constructed by the original from source/player/club/name/date inputs. The
native test does not supply a finished message or replace a reached helper's
result. Actual785D40 writes the allocated private ring.

Reproduce:
`PYTHONDONTWRITEBYTECODE=1 python3 tools/penalty_oracle/run_player_event_queue.py`.
[Machine report](../experiments/player-event-queue-result.json).

| Step | Targeted coverage |
| --- | --- |
| E1 | Receiver ID exactly count−16: equality enters the real active writer |
| E2 | EventBC0 traverses real classification, writes byte0 and copies all223 bytes |
| E3 | Name alias inputs remain correct in the constructed and queued event |
| E4 | Sequence counterFFFFFFFF→0, including duplicate comparison against zero |
| E5 | Previous slot has generated sequence ID: all1024 cases suppress insertion |
| E6 | Nonduplicate overwrite with destinationDA=0: unread decrement/increment |
| E7 | Nonduplicate overwrite with destinationDA=1: unread increment without decrement |
| E8 | All1024 position99 cases wrap to partition start |
| E9 | Existing partition starts at100 or200; other partitions remain untouched |
| E10 | Full original867240→event→active queue→tail and seven recursive update/cleanup calls |

Each group has1024 cases. These are ten bounded integration substeps. E1–E3
also exercise the shared ordinary ring behavior; this does not represent ten
independent top-level stage5 milestones.

## Real active writer and port composition

The receiver is club+CF, IDs0..7, global count16. The selected partition is
`receiver.id−count+16`, with its actual12-byte metadata row. The ring allocation
has300 records, stride223, with a selected100-record partition at0,100 or200.
Classification785670 returns class4 forBC0;784EB0 specifically mapsBC0 to
classification byte0. The latter is stored at event+4. EventDA is reset to0;
a missing sequenceD6 increments the wrapping queue counter before duplicate
comparison. The previous index wraps within the selected partition, not the
whole300-record allocation. Copy786010 writes223 bytes and advances/wraps the
absolute destination position. Duplicate handling still updates the source
event and sequence counter, but leaves destination/position/unread unchanged.

Production `player_event_queue_existing` composes normal004D9460 payload
construction with the existing ring algorithm. `notify_queue_existing` keeps
its original2001-only contract; a shared internal implementation now also
accepts the independently validatedBC0 classification-zero domain. D's API
still rejects active receivers. Its construction and post-event tail are
shared with the new active API instead of duplicating those semantics.

E10 enters original867240 from its first instruction. Actual guard/veto/gate
and original event/queue helpers run, followed by the seven ordered recursive
updates and549D60 cleanup. The production composition starts at8672F8 with
explicit eligibility conditions, as in D; a full production guard-prefix
integration into the reaction API remains open.

## Evidence and limits

10240 original/port cases have zero differences. The entire native corpus is
repeated; the two files must be identical. Each fixture also runs without
observers: full ring, player/mapping state, all partition metadata and queue
counter must agree with observed execution. Native guards permit changes only
to the selected ring destination and selected partition position/unread;
the other299 slots and15 metadata rows stay unchanged. Source, club, names,
auxiliary data, unrelated player/mapping rows, context and gate-list buffers
are guarded. Exact lookup cache pointers, ABI, x87 control/TOP and SEH are
checked. Static event/queue inventories are freshly decoded, checked against
PE bytes and used to validate absolute relocations.

All691 serialized output bytes (source event, player/mapping, call stats,
actual queue slot and metadata) are individually mutated; the checker must
reject every mutation. Reference corpus is about12.4MiB; duplicate and mutation
corpora are removed after success. No running game or EXE file is modified.

The actual005FD210 manager flag reader returns0 with the supplied empty human
manager table; formatting wordDD6BEC is0. Consequently784100 formatting and
its transitive00419840 path are not reached. This series proves actual ring
insertion, not presentation/formatting or downstream event handling. New
allocation, wider overlapping player/source records, reaction→expiry/queue
composition and live/full-match evidence remain open.
