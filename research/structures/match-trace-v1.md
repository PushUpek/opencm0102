# match-trace-v1

Format śladu pojedynczego meczu, używany przez `tools/run_match_slice`,
`tools/trace/compare_trace.py` i przyszły live recorder. Plik to JSONL:
pierwsza linia = nagłówek, kolejne = zdarzenia.

## Nagłówek

```json
{"format":"cm-match-trace-v1","exe_sha256":"0c78…","scenario_sha256":"…","seed":0,
 "initial_rng":{"crt":1797945669,"index":7776,"bias":27434},
 "start_clock":0,"start_period":1,"source":"port"}
```

Pola wymagane: `format`, `exe_sha256`, `scenario_sha256`, `initial_rng`,
`start_clock`, `start_period`, `source` (`port` albo `live`). `seed` jest
opcjonalny, ale musi być zgodny przy porównaniu.

## Wiersz

```json
{"seq":0,"unit":0,"minute":0,"period":1,"kind":"decision","actor":7,
 "action":{"exit_id":1,"winner":22,"score":184},
 "event":null,"rng":{"crt":1797945669,"index":7776,"bias":27434},
 "delta":{"clock":0,"score_home":0,"score_away":0,"possession":"0x20004c2e"},
 "unported":null}
```

- `seq` — kolejny numer wiersza, od 0.
- `unit` — jednostka zegara (`+8ED0`), 11 na minutę.
- `minute` — `unit / 11`, tylko do czytelności; porównanie używa `unit`.
- `period` — `+8ED4` (1/2, w przyszłości 3/4).
- `kind` — `init`, `clock`, `decision`, `action`, `event`, `period`, `end`,
  `boundary`.
- `actor` — indeks zawodnika 0..39 albo `null`.
- `action` — `{exit_id,winner,score}` albo `null`; tylko wartości z kontraktu,
  nie nazwy wymyślone przez port.
- `event` — `{code,side}` albo `null`.
- `rng` — stan po zdarzeniu; `crt/index/bias`.
- `delta` — tylko zmienione pola, z białej listy: `clock`, `period`,
  `score_home`, `score_away`, `possession`, `frame` (hash 768-bajtowej ramki),
  `list_count`.
- `unported` — `{address,reason}` albo `null`. Wiersz z `unported` oznacza
  **koniec** śladu portu; comparator w trybie `--until-first-unported`
  porównuje tylko wiersze przed nim.

## Zasady

1. Brak pola w `delta` znaczy „bez zmiany”; brak pola wymaganego w wierszu
   jest błędem formatu, nie zerem.
2. `scenario_sha256` to hash pliku fixture, nie hash EXE.
3. Wiersze portu i live mają ten sam format; `source` rozróżnia pochodzenie.
4. Pierwsza różnica jest raportowana jako `(seq, unit, kind, field)`, nie jako
   „wynik się różni”.
5. Ślad portu kończy się na pierwszej nieportowanej gałęzi. Nie wolno dopisywać
   wierszy po `unported`.

## Przykład minimalny

```jsonl
{"format":"cm-match-trace-v1","exe_sha256":"0c78e7da…","scenario_sha256":"abc…","seed":0,"initial_rng":{"crt":1,"index":2,"bias":3},"start_clock":0,"start_period":1,"source":"port"}
{"seq":0,"unit":0,"minute":0,"period":1,"kind":"init","actor":null,"action":null,"event":null,"rng":{"crt":1,"index":2,"bias":3},"delta":{},"unported":null}
{"seq":1,"unit":1,"minute":0,"period":1,"kind":"decision","actor":7,"action":{"exit_id":1,"winner":22,"score":184},"event":null,"rng":{"crt":9,"index":2,"bias":3},"delta":{"clock":1,"possession":"0x20004c2e"},"unported":null}
{"seq":2,"unit":1,"minute":0,"period":1,"kind":"boundary","actor":null,"action":null,"event":null,"rng":{"crt":9,"index":2,"bias":3},"delta":{},"unported":{"address":"006cfe10","reason":"action execution not ported"}}
```
