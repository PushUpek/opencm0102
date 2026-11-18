# G2 — publikacja ocen menedżera i drużyny, 2026-11-18

**G2 pozostaje otwarta.** Zatwierdzona pętla17a nadal obejmuje787 pełnych
kroków i610760 losowań. Nowe funkcje są osobnymi komponentami; nie dodają
końcowego powrotu ani dowodu końcowej areny.

`src/sim/records/late_team_publication.odin` odtwarza006D3610 oraz006D3DE0.
Pierwsza funkcja publikuje trzy oceny menedżera do team+0/2/4 w kolejności
info+A/8/C. Druga zapisuje ocenę klubu do odpowiedniego match+1D6/1D8.
Brak menedżera lub jego rekordu informacji zachowuje poprzednie trzy pola;
nie blokuje osobnej aktualizacji oceny klubu. Funkcje nie losują.

Wejścia zawierają surowe oceny, kraje, siłę klubów i rozgrywek, fixture40,
identyfikator/etap spotkania, sumę i liczbę historii oraz obecność rekordów.
Nie zawierają natywnego wyniku pomocnika. Adapter pętli musi wybrać parę
surowych agregatów historii zgodnie z trybem wywołania. Modele zachowują
osobne zapisy binary32 i precyzję działań PC24/53/64; współczynnik zmiany
menedżera to dokładny binary32 0x3FA66666, a nie stała binary64 1.3.

Obsługiwane są zwykłe kluby, etap<8, ocena[-1,12], średnia historii[1,10]
lub oryginalny fallback6.8. Agregaty mogą być zerowe albo dodatnie normalne
binary64. Wartości subnormalne są jawnie odrzucane. Ograniczenie średniej
do co najmniej1 zapewnia normalny binary32 kwadrat ujemnej różnicy także
w PC64. Reprezentacje i specjalne etapy pozostają nieobsługiwane.

## Dowód komponentu

`experiments/late-team-publication-2026-11-18.json`:

- 196608 par wywołań rzeczywistego006D3610 i006D3DE0, zero różnic;
- trzy precyzje x87, zachowane CW/TOP i niezmieniony stan RNG;
- identyczna powtórka oraz pięć wykrytych mutacji pól wyjściowych;
- cztery odrzucone warianty: etap8, reprezentacja, subnormalna historia,NaN;
- obie strony, NULL menedżera/informacji, kraje, oceny, fixture40, fixture-2,
 flagi trybu/podłogi, ujemne oceny i oceny>10 oraz sąsiedzi binary32 wokół6.8.

Oracle relokuje wyłącznie zweryfikowane operandy w prywatnej kopii obrazu.
Oryginalny plik EXE nie jest modyfikowany. Wynik testu nie jest dowodem
wykonania tych funkcji przez własną pętlę meczu.

## Dodatkowa granica modelu zawodników

Dekoder `sb_f64` nie obsługuje wejść subnormalnych. Model zawodników teraz
odrzuca je przed losowaniem, zamiast interpretować jako normalne liczby.
`late-player-publication-normal-history-2026-11-18.json` utrwala bieżące
źródła:196608 przypadków/0 różnic, identyczna powtórka,CW/TOP,9 mutacji
oraz6 odrzuconych wariantów. Historyczny raport136 i archiwum29 zachowano.

Regresja bieżących źródeł: **557 PASS /7 KNOWN-RED /0 FAIL**,9 pakietów
Odin PASS. Raporty `g2-publication137-core-regressions-2026-11-18.json` oraz
`g2-publication137-packages-2026-11-18.json` utrwalają źródła i wyniki.
Archiwum30 zachowuje poprzednie29 archiwów i osobne dowody komponentów;
nowy pomiar meczu jest odrębnym, jeszcze niezaakceptowanym przebiegiem.

## Pozostałe kroki

1. Dokończyć nowe pełne nagranie z publikacją na zatrzymanym wejściu/wyjściu.
2. Zbudować adapter surowych rekordów oraz własne006D1CC0 i00896290.
3. Podłączyć modele zawodników/menedżerów/klubów do ostatniego kroku.
4. Porównać końcowy powrót, pełne rekordy, kolejkę, RNG i końcową arenę.

Nowe dane nie mogą uzupełniać brakujących zmiennych starego17a. B67DC8
oraz listę z match+478E trzeba traktować jako wejścia nowego nagrania.
Liczba137 określa rewizję prac, nie nową capability ani zaakceptowany FT.
