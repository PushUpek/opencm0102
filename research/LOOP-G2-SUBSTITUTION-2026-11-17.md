# G2 — zmiana i wybór kapitana,2026-11-17

**G2 pozostaje otwarta.** Ten sam pełny natyw16a (761 obiegów) pozwala
portowi wykonać210 pełnych obiegów i część następnego do **006E1AA0**.
Zgodne165068 losowań, wobec165058 w poprzednim etapie. Clock zakończonych
obiegów0→292. Nowe10 losowań pochodzą z komunikatów zmiany, nie z kolejnych
zakończonych obiegów. Pełnych rekordów zawodników nadal421 bez różnic;
ostatnia próbka jest wejściem do210, przed nową zmianą. **Nie dowodzi to
jeszcze zgodności stanu po zmianie na końcu210.**

[Gate](experiments/g2-complete-20261116a-coach120-gate-check.json),
[częściowe okno](experiments/g2-complete-20261116a-coach120-partial165068-window.json),
[pełne rekordy](experiments/g2-complete-20261116a-sub120-final-20261117-full-player-comparison.json).

## Wykonany fragment

006E141A..006E16A9 używa własnego wyniku006E2000/006E2F20.
Wejście z ławki zmniejsza team+17, dodaje gracza do komórki8,6 i zapisuje
minutę wejścia (signed clock/11, cap45/90/105/120). Zejście usuwa gracza
z komórki oraz relacje krycia, ustawia slot=-4,1E=1 i minutę zejścia.
Usuwanie z komórek i list krycia podmienia ostatni element; nie przesuwa
listy i nie zeruje nieużytych wskaźników. FlagaFF omija awaryjny dobór bramkarza.

Dalszy fragment odświeża cache bramkarza, emituje1F59/1F5C/1F5A oraz
komunikaty indywidualne20D7/1F5B. Próby211D/211E zachowują kolejność
krótkiego spięcia, podpisane wartości i podział performance/30.

006E1CF0 oblicza ocenę kapitana niezależnie z aktualnych surowych
staff/info/club/link/date. Zachowuje przechowania binary64 i pośrednie
obcięcia signed16. Wybór zachowuje kolejność składu przy remisach.
00897760 zapisuje **surowy indeks wiersza** do target_id, a nie identyfikator
zawodnika odczytany z innej tabeli. Aktualizowany jest mutable refresh context.

120 zmienia jedynie numer możliwości119→120 i hash powiązania areny.
Nie dodaje wyniku wyboru, macierzy ocen ani stanu wyjściowego oryginału.
Poprzednie114..119, surowe wejścia/wyjścia/trace i archiwa pozostają niezmienione.

## Niezależne sprawdzenia oryginału

- 006CDD00/006CDD50(flagFF) wraz z rzeczywistymi00714C60/00714CA0:
 **132 przypadki,65536 bajtów areny na przypadek,0 różnic**. Obie strony,
1..11 graczy, pierwszy/środkowy/ostatni wpis, stare współrzędne ławki,
trzy relacje krycia i zamiana wpisu w liście celu. Brak stubów helperów.
[Raport](experiments/coach-sub-grid-2026-11-17.json).
- 006E1CF0 i rzeczywiste helpery link/date: **86016 przypadków,0 różnic**,
trzy precyzje x87, zachowaneCW/TOP. Porównane signed16 oceny i signed8
pomocnicze korekty. Ogólne aliasy klubów pozostają poza zakresem.
[Raport](experiments/captain-score-result.json).
- 00897760 z rzeczywistym008982B0 i zarządzanymi/no-parent ścieżkami:
 **336000 przypadków,0 różnic**. Wiersz, status i target po zapisie,
obejmuje brak slotu i alternatywny wiersz menedżera.
[Raport](experiments/source-setter-result.json).

Każdy nowy oracle: identyczne powtórzenie i3 wykryte mutacje wyniku.
To kontrolowane dowody komponentów; nie stanowią ukończenia pełnego meczu.
4 nowe wpisy regresji PASS;9 pakietów make check PASS.

## Następny krok

006E1AA0 zbiera aktualnych aktywnych graczy. Przy11 wywołuje **006E0230**,
które wybiera formację, następnie kopiuje6371-bajtową taktykę i wykonuje
006DDAB0. Dopiero później006E1AA0 ponownie wywołuje006E2000 z polityką8800
oraz006EECB0 dla przestawionych graczy. Nie wolno porównywać pierwszego
wyboru miejsc bezpośrednio z końcowym natywnym ustawieniem po obu etapach.

Bank formacji jest pobierany przez00896570 z manager+5F9/+5F1 i licznikami
+5FD/+5F5. Potrzebne są rzeczywiste surowe rekordy i ich pochodzenie;
nie wolno zastąpić banku taktyką skopiowaną z końca meczu. Zapisany refresh
bundle ma22 przypadki aktywnych graczy; przed006EECB0 nowego rezerwowego
trzeba rozszerzyć adapter wyłącznie z jego istniejących surowych danych.

Pozostaje przejście całego210, dalsze obiegi do własnego HT/FT i porównanie
rzeczywistej końcowej areny. Poprzednie ligowy122, okno60 i B/D/F pozostają
osobnymi dowodami; nie przenosimy ich stanu do tego meczu.
