# Zegar pętli meczu — port statyczny (T9, częściowy)

Data: 2026-10-25. Źródło: dekompilacja `006B98C0` (Ghidra 12.2, po restarcie
dekompilatora) oraz niezależny disassembly `objdump`.

## Co przeniesiono

Fragment `006B9E72..006B9EF3`:

```
6B9E72  inc word [match+8ED2]
6B9E79  cmp word [match+8ED2],1 ; jge slow
6B9E83  cmp byte [match+1A8],0  ; je skip
6B9E91  dec byte [esp+224]       ; budget
6B9EB5  cmp dx,[match+8ED0]      ; dx = sched_byte * 11
6B9ED8  inc word [match+8ED0]; [8ED2]=0
6B9EE8  call 006BD930
6B9EF9  switch(al) 0..4
```

`src/sim/match/clock.odin` przenosi:

- inkrement `+8ED2` i warunek `>0` / `+1A8`;
- sprawdzenie `+F638 * 11 < +8ED0` → wynik 8 (komentarz `0x217B`);
- gałąź `+8EBB` → `006CE460(0x3DE)`;
- inkrement `+8ED0`, zerowanie `+8ED2`, wywołanie `006BD930`;
- zwrot `Clock_Result` z jawną granicą (`006BD930` albo `006CE460`).

Nie przeniesiono: `006BD930`, `006CE460`, pętli aktywnych zawodników,
`007103E0`, obsługi błędów i zapisów po `switch`.

## Testy

`make clock`:

- `tools/check_clock`: 6 przypadków czystej arytmetyki, 0 różnic
  (`sub=-1` → pierwszy tick `none`, 12 ticków → 11 jednostek, `sched=90`
  przy unit 990/991, `flag_8ebb`, `flag_1a8`);
- `tools/run_match_clock` na fixture: start `unit=0, sub=0, sched=0`,
  pierwszy tick daje `period`, drugi `scheduled_end` (`006B9EB5`),
  więc **przechwycona migawka nie jest normalnym zegarem meczu** — to kolejny
  dowód, że fixture decyzyjny z 90. minuty nie nadaje się do 1 minuty od
  kickoffu.

## Kompozycja z okresami

`advance_clock(clock, period, ticks)` łączy ticki zegara z portem okresów:
- 12 ticków od `sub=-1` → 11 jednostek, 11 wywołań okresu, brak przejścia;
- `unit=495` → half-time (period 990, clock 495, state 8);
- `unit=990` → full-time (period 0, state 8).

Test: `tools/check_clock_advance` — **3/3**. Zatrzymuje się na pierwszym
rzeczywistym przejściu albo `Unported`; nie wymyśla skutków.

## Ograniczenia

- Brak oracle dla tego fragmentu: testy sprawdzają arytmetykę i gałęzie
  odczytane z dekompilacji, nie pełną zgodność z oryginałem.
- `006BD930` jest na razie granicą, nie portem.
- Fixture ma `sched=0`, więc nie da się na nim przejść 11 jednostek bez
  zmiany stanu; potrzebna jest arena przed Kick Off (T8) albo syntetyczny
  stan zegara (test jednostkowy).

## Następny krok

`006BD930`: przejścia 495/990/1155/1320, przerwa, wznowienie, koniec;
potem kolejka aktywnych i `007103E0`.
