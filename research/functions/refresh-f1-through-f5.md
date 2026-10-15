# Refresh: remaining fields F1 through F5

Target: `cm0102.exe`, SHA256
`0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86`.
Fields are ported in instruction order. Validation endpoints and source hashes
are recorded separately in `research/experiments/refresh-through-*-result.json`.
A passing report establishes agreement for its finite fixture corpus, not all
aliases, special CRT configurations, exceptional floats or a running match.

| Field | Original endpoint | Input and behavior |
| --- | --- | --- |
| F1 | 006EDB27 | player43; ability<80 uses .75, ability80..124 uses .85, ability>=125 preserves D1 local28; own tactic factor .925; modifier*.67; threshold17 power1.2 |
| 71 | 006EDBD0 | player1B capped by signed wrapping sum player44+player3D in match modes1/8/32; binary64(2/3), widened binary32(.2); unconditional threshold12 power1.25 |
| 79 | 006EDC24 | player1D age>39 *.8, else age>37 *.9, then *.5 + widened binary32(.2), no intermediate FST |
| 75 | 006EDC39 | player1C *.5 |
| 81 | 006EDC57 | player1F *.5 + widened binary32(.2) |
| 85 | 006EDC75 | player20 *.5 + widened binary32(.2) |
| 89 | 006EDC93 | player22 *.5 + widened binary32(.2) |
| 9D | 006EDCE0 | player28 age>36 *.5, else age>34 *.75; subtract modifier*binary32(.1), no clamp |
| A1 | 006EDD00 | player29 * binary64 bits3FE2492492492492 + widened binary32(.2) |
| AD | 006EDD1E | player2E - modifier*binary32 bits3D088889, no clamp |
| C1 | 006EDE16 | player36; mode-specific caps using the same wrapping sum; scale/power as71 |
| D9 | 006EDE37 | player3D *.5 + widened binary32(.2) |
| D5 | 006EDFA3 | player3C *.65 + age offset; mode deduction; competition pointer identity and category bonus |
| E1 | 006EDFB5 | signed player3F converted to float32 |
| E5 | 006EDFFA | signed player40 capped by match mode |
| ED | 006EE00C | signed player42 converted to float32 |
| F5 | 006EE238 | player44 scaled .75 if age>=36, +field100, -modifier/(10+trunc(staff5B/2)), +local24*.5 |

F1's tactic multiplication remains extended until the later store; an extra
binary32 store would change rounding. The F1 fixtures add ability79/80/124/125.
71 and C1 use signed comparisons on an eight-bit wrapping sum. Negative
linear outputs remain negative: no clamp is added where the original has none.
C1's mode32 comparison order is preserved, including the unreachable later
sum<15 branch after the original sum<20 check.

D5 age offsets are 2.25 above38, 4.75 above35, 5.75 above33, 6.75 below20,
7.25 below24, 7.5 below30, otherwise7. Match mode1 subtracts .5, mode8
subtracts .75, mode32 subtracts .25, each with its own binary32 store.
Below age32, matching competition pointers add1.25 for signed category<5,
else1 for category<9. A nonmatching/missing competition adds nothing.
Fixtures include category4/5/8/9/12/-1 and matching/null club competition links.

F5's first direct store at006EE071 is a conditional multiplication of its old
value. Its unconditional calculation occurs later at006EE231. The earlier
country-specific F5 multiplication is overwritten at that endpoint. It is
therefore not treated as the creation formula. The finite F5 API rejects
staff5B -20/-21, whose denominator is zero; no behavior for those exceptional
cases is claimed. Nonzero local24 is bounded below by2^-64 to keep
exact i128 exponent alignment in range; the fixture includes the smaller
normal cancellation residues produced by the earlier prefix.

Reaching F5 requires executing two shared correction blocks:

- 006EE00D..006EE0AC: for first mask!=1 and the special competition, multiply
  9D/F1 by binary32(.925) and B9 by binary32(.9).
- 006EE0AD..006EE1C9: for first mask!=1 and player0F==20 with player11<10,
  player12<10, player13<15, player14<10, player15<10, multiply 9D by
  binary32(.05); F1/95/91/7D by .25; AD by binary32(.85); A9/DD/B9 by .75;
  CD/C5 by .5. Each original FSTP boundary is retained.

The F5 oracle snapshots the previous fields before ED creation using a private
trampoline at006EDFFB. It preserves flags/EAX, copies the old values, executes
the replaced eight original bytes, and resumes at006EE003. ED is read after
its original store. The earlier creation outputs are compared with that
snapshot; all eleven surviving corrected values are then compared again with
the actual endpoint values. The original correction instructions execute.
Staff-country pointers are null in this fixture; their earlier F5 multiplier
has no surviving effect on the tested endpoint. Original game files are never
patched on disk.

Later corrections from006EE239 onward, full input construction for63 derived
int16 values, and complete match integration remain separate work.

The intermediate result records introduced in this segment use `struct #packed`.
They are internal snapshots, not declarations of game memory or an external ABI.
A compiler sample showed repeated `lb_llvm_natural_alignof` recursion through
nested by-value results; packing these records removes that repeated alignment
walk. A full F5 checker build then completed in about5 seconds. All affected
field comparisons are rerun with the final record layouts and source hashes.
The F5 fixture uses32 current-player ages spanning every boundary in this
segment; selected source-player ages retain their separate original corpus.
Its wrapping-sum fixture also adds the pattern index to player3D, covering odd
and even sums. Earlier dedicated reports retain their own documented corpora.
