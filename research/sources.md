# Źródła i weryfikacja

Data odczytu: 2026-10-14. Badany EXE: SHA-256 `0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86`.

## Side Arrows — MadScientist

Link właściwego wpisu technicznego: https://champman0102.co.uk/viewtopic.php?p=62832#p62832 (2022-07-02). Kolejny wpis o strzałkach: https://champman0102.co.uk/viewtopic.php?p=62870#p62870.

Odczytano w przeglądarce, po rozwinięciu technicznego spoilera. Narzędzie WWW zwracało błędy, ale przeglądarka pozwoliła przeczytać treść. Początkowy link p=62437 prowadzi do wcześniejszego pytania w tym samym wątku; właściwe ustalenia znajdują się w p=62832.

Twierdzenia autora i stan weryfikacji:

| Twierdzenie źródła | Wynik w naszym EXE |
| --- | --- |
| 0x006EC010 ustawia wartość wszechstronności w obiekcie meczowym +237 | statycznie potwierdzone przypisanie do +0xED przy 0x006EE007; znaczenie nazwy pochodzi ze źródła |
| pole +55 przechowuje karę | caller 0x006EECB0 zeruje i sumuje pole +0x37, potem skaluje je; spójne z opisem |
| skala zależy od 1.079 oraz 0.0395 | oba double potwierdzone przy 0x0096D730 i 0x0096D738; instrukcje 0x006EF5AF–0x006EF5D4 zgadzają się |
| kara wpływa na atrybuty taktyczne | w dalszym kodzie są odczyty +0x37; komplet atrybutów i ich nazwy jeszcze niepotwierdzone |
| strzałka ma słabszy wpływ niż pozycja bazowa | odtworzono naliczanie obu masek i porównano 18874368 przypadków; zwykłe współczynniki −1.5/−0.75, więc uniwersalna proporcja 1:4 nie jest potwierdzona; mapowanie masek na UI nadal do sprawdzenia |

Opis i dowody: `functions/positional-penalty.md`, `experiments/positional-penalty-static.json`.

## agevak/CM0102 — nazwy rekordów i InMatchAttributesRaw

Punkt wejścia: https://champman0102.co.uk/viewtopic.php?start=25&t=6425 — wpis agevak z 2025-07-06 o patchu InMatchAttributesRaw. Odczyt: 2026-10-15.

Repozytorium: https://github.com/agevak/CM0102, odczytany commit `4e18ac82878b9d2b3c03cddf53c9e9f6b888e605`.

- [Structures.cs](https://github.com/agevak/CM0102/blob/4e18ac82878b9d2b3c03cddf53c9e9f6b888e605/CM0102Core/Save/Model/Structures.cs), blob `fbd35bf2f207570c093904405245e8c81454744b`: nazwy i offsety rekordu player. Rozmiar 70 bajtów zgadza się z naszym czytnikiem. Same nazwy zachowują oznaczenie źródła społeczności.
- [InMatchAttributesRaw.src](https://github.com/agevak/CM0102/blob/4e18ac82878b9d2b3c03cddf53c9e9f6b888e605/Patches/InMatchAttributes/InMatchAttributesRaw.src), blob `d20a22e5c228c7f14e9ed1b5d48ca073d13ef033`: porównano stare bajty bez stosowania patcha. 20 bloków zgodnych, 2 poza mapą oryginału, 4 odmienne. Szczegóły w `experiments/community-byte-check.json`.
- [Tactic.cs](https://github.com/agevak/CM0102/blob/4e18ac82878b9d2b3c03cddf53c9e9f6b888e605/CM0102Core/Save/Model/Tactic.cs), blob `07f1eaa8e9b9f143e98ad7cdacba5d9b6406b0bc`: wskazówka do formatu taktyk i offsetu 0x188B; jeszcze bez potwierdzenia w naszym kodzie taktyki.

API repozytorium nie deklaruje licencji (license=null). Wykorzystano informacje do weryfikacji offsetów i etykiet, bez importowania implementacji do projektu.

## Pozostałe źródła do zbadania

- https://champman0102.co.uk/viewtopic.php?start=750&t=1540 — Offsets, jeszcze bez porównania konkretnego wpisu.
- https://champman0102.co.uk/viewtopic.php?t=10790 — silnik meczowy, jeszcze bez porównania konkretnego wpisu.
- https://champman0102.co.uk/viewtopic.php?t=3473 — zapisy/pamięć, do odczytu.
- https://champman0102.co.uk/viewtopic.php?start=50&t=3323 — zakres silnika, nadal hipoteza.
