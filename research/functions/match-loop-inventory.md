# Inwentarz callees pętli `006B98C0`

Data: 2026-10-26. Źródło: Ghidra MCP (`get_functions`), rozmiary z EXE.

| adres | nazwa | rozmiar | status |
|---|---|---|---|
| `005A8F60` | `FUN_005a8f60` | 1 | granica błędu |
| `0090D130` | `FUN_0090d130` | 6 | granica błędu |
| `005B57C0` | `FUN_005b57c0` | 15 | partial (w 006BCE20/006F4600) |
| `00945934` | `FUN_00945934` | 17 | granica błędu |
| `00717410` | `FUN_00717410` | 22 | partial (wrapper role_query) |
| `00945640` | `__ftol` | 39 | port (numeric) |
| `00714D00` | `FUN_00714d00` | 46 | port |
| `006BBA10` | `FUN_006bba10` | 61 | port |
| `00944C9F` | `FUN_00944c9f` | 82 | granica błędu |
| `005CC7D0` | `FUN_005cc7d0` | 87 | granica błędu |
| `006BD6B0` | `FUN_006bd6b0` | 165 | port |
| `006BD760` | `FUN_006bd760` | 221 | port |
| `0090CFC0` | `FUN_0090cfc0` | 221 | port |
| `007164B0` | `FUN_007164b0` | 224 | port |
| `006F55C0` | `FUN_006f55c0` | 255 | port |
| `006F4920` | `FUN_006f4920` | 264 | port |
| `005FD480` | `FUN_005fd480` | 267 | brak |
| `006CD660` | `FUN_006cd660` | 267 | port |
| `006D0F80` | `FUN_006d0f80` | 280 | port |
| `006BBE40` | `FUN_006bbe40` | 287 | port |
| `006D4A20` | `FUN_006d4a20` | 322 | port |
| `00944CFF` | `FUN_00944cff` | 327 | granica błędu |
| `007160F0` | `FUN_007160f0` | 373 | port |
| `006CE110` | `cm_keeper_lookup` | 500 | port |
| `00600A50` | `cm_club_notify_dispatch` | 568 | brak |
| `00896FE0` | `FUN_00896fe0` | 609 | brak |
| `006F46B0` | `FUN_006f46b0` | 620 | port |
| `00896290` | `FUN_00896290` | 735 | brak |
| `006F0630` | `FUN_006f0630` | 819 | port |
| `006D0B60` | `FUN_006d0b60` | 1050 | brak |
| `006CF750` | `FUN_006cf750` | 1289 | port |
| `006D1210` | `FUN_006d1210` | 1290 | brak |
| `006CE460` | `FUN_006ce460` | 1373 | port |
| `007103E0` | `FUN_007103e0` | 1547 | port |
| `005E8290` | `FUN_005e8290` | 1550 | granica błędu |
| `006C3AA0` | `FUN_006c3aa0` | 1666 | port |
| `006BE710` | `FUN_006be710` | 1928 | brak |
| `006C30E0` | `FUN_006c30e0` | 2011 | port |
| `006BD930` | `FUN_006bd930` | 2025 | port |
| `006D6F70` | `cm_commentary_queue` | 2293 | port (kolejka jako żądanie) |
| `006D1CC0` | `FUN_006d1cc0` | 2534 | brak |
| `006F4AA0` | `FUN_006f4aa0` | 2836 | partial (prefiks) |
| `006CEB90` | `FUN_006ceb90` | 2899 | brak |
| `006BAC40` | `FUN_006bac40` | 2939 | brak |
| `006BC030` | `FUN_006bc030` | 2966 | brak |
| `00713FC0` | `FUN_00713fc0` | 3226 | brak |
| `006C54A0` | `FUN_006c54a0` | 5402 | brak |
| `006C9CD0` | `FUN_006c9cd0` | 6002 | brak |
| `006BEEB0` | `FUN_006beeb0` | 6105 | brak |
| `006F6C00` | `FUN_006f6c00` | 12706 | brak |

**Ported: 25/50 (50%)**, partial: 3, granice błędów: 7, brak: 16.

Próg T9 (≥60%) nadal nieosiągnięty. Wcześniejsze „19/51” liczyło też funkcje spoza listy callees; ta tabela jest źródłem prawdy.
