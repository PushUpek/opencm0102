# Decision step trace v3

Boundary: entry `007110BB`, exclusive exits `007111F9` (normal, id 0)
and `00711339` (mode 4, id 1). Target EXE SHA256:
`0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86`.
This extends the trace family; the strict comparator still accepts v1/v2.

## Required data

Each record contains `id`, `input`, `before_list`, `events`, `changes`,
`output`, and `after_list`. Input retains all 40 normalized 446-byte roster
records, subject index, ordered 11-slot cell, signed count, two tactical word
and role-byte tables, existing list count, x87 PC, score-context inputs,
match flag, cache identity, all 768 frame bytes, and the three RNG globals.
Before/after lists contain complete copied record payloads, including padding.
Missing data is rejected; neither an empty list nor zero frame bytes are
inferred. The synthetic fixture explicitly initializes its trailing 28 roster
records to zero; this is not a rule for live acquisition.

Pointers are logical: match 0/1, player links 0/null or roster index+1,
cache -1/null or index. Frame return address is zero; list first/last pointers
are canonical list ordinals 1/count. Other frame bytes retain their values.
Machine heap identities are outside the contract; allocation succeeds in the
original oracle's explicit CRT heap-mode-0 domain.

Output contains exit, player word +29, preserved cache, BL, pressure-called
flag and raw helper count/sum (before caller clamps negative sums), full frame,
RNG state and eight fixed draw slots, final list count, appended count and two
fixed appended payload slots. Unused slots are zero fixture metadata and are
still compared. `pressure_called=false` distinguishes absent helper results.

RNG records carry site, depth, signed bound/result, before/after state in
**entry order**. Parent after-state includes completed recursive calls.
The native observer records actual executions; the Odin companion reconstructs
nested records by replay on a local state copy and checks the resulting state,
without consuming the main stream twice. Root site is `007111A9`, recursive
site `0090D06E`. The table must match the verified original table hash.

`events` identifies score, optional pressure, RNG records and optional player
word store. Non-RNG events derive from observed outputs and static instruction
order. `changes` records net player-word and frame-byte differences in offset
order, not an instruction-level store journal. Mode 4 exits before its later
word store and must preserve the incoming player word.

## Reproduction and evidence

Run `python3 tools/runtime_probe/check_decision_step_trace.py` after preparing
the native corpus with `tools/penalty_oracle/run_decision_step.py`.
The checker verifies source/corpus/table hashes, decodes native observations,
validates required data, runs Odin twice and compares the complete records.
[Report](../experiments/decision-step-trace-result.json): 144 records across
PC24/53/64, 0 differences; includes nonempty input lists, appended copies,
mode-4 exits and recursive RNG. Value mutations, missing data, first-difference
ordering and CLI statuses (equal 0 / different 1 / invalid 2) are checked.
This is synthetic coverage; no live equality for this boundary is claimed.
