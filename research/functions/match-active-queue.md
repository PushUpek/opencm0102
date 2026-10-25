# Kolejka aktywnych zawodników 006B98C0 (T9, struktura)

Data: 2026-10-25. Źródło: dekompilacja `006B98C0` (pętla przy `+0x8F7E`).

## Układ

- licznik: `match+0x8EB8`, **signed byte**, maksimum `0x16` (22);
- wpisy: `match+0x8F7E + i*4` — wskaźniki do obiektów zawodnika po 446 B;
- walidacja: wskaźnik ≥ baza fixture, offset `0x4796 + index*446`,
  `index < 40`; count 0..22;
- `queue_append` odmawia przy 22.

Port: `src/sim/match/active_queue.odin`. To **tylko kontener** — ciało
`007103E0`, dopisywanie po `status 0x104/0x76` i skutki `006C3AA0`/
`006C30E0`/keeper lookup pozostają poza nim.

Test: `tools/check_active_queue` — **7/7** (odczyt 2 wpisów, count -1/23,
wskaźnik poza bazą, nieprzylegający offset, append do 22, append od 0).

## Granice

- Brak oracle; testy syntetyczne na arenie 1 MiB.
- Kolejka w oryginale może urosnąć w trakcie iteracji (`status 0x104/0x76`
  i `local_20c < 0x16`); port tego nie modeluje.
- Następne: pętla iteracji + `007103E0` i warunki dopisania.
