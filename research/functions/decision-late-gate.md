# Następny blok: 007118EA..00711A87

2026-10-21: kontrakt statyczny oraz samodzielny port i dynamiczny oracle
w opisanej poniżej domenie. Późniejsza integracja ciągła ma osobny
[kontrakt](decision-late-step.md); live pozostaje otwarte.
EXE SHA-256 `0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86`.
121 instrukcji / 413 bajtów, wszystkie bajty i cele skoków sprawdzone.
[Audyt](../experiments/decision-late-gate-audit.json).

## Wejścia i przebieg

ESI: źródło z poprawnym meczem `+19E`, signed pozycjami `+102/+103`, stroną
`+27`, niezerowym bajtem `+106`, signed słowem `+29` i rekordem `+69`.
Ramka: bajt trybu `+68`, signed ocena dword `+30`, tryb zewnętrzny `+2BC`,
oceny `+10/+14`. Mecz: signed word zegara `+8ED0`, signed stan `+8EA9`,
fixture `+4792` oraz surowe wejścia obu helperów poniżej.

Bramka wymaga `frame68 == 0`, signed `frame30 < 3000`, `frame2BC != 4`.
Losuje bound 20 z `00711921` i porównuje `trunc(i16(clock)/11) > draw+70`.
Magiczny iloczyn 0x2E8BA2E9, przesunięcia i korekta znaku zweryfikowane dla
wszystkich 65 536 wartości signed word, bez różnic względem dzielenia przez 11.
To dowód tej arytmetyki, nie dynamiczny oracle całego bloku.

Potem wyklucza pole karne ataku źródła, wymaga `source106 != 0` (także bajty
128/255 są niezerowe) i signed stanu `<3`. Dwa RNG w kolejności:
`007119B5` z bound signed `record+5C`, następnie `007119BE` z bound 10.
Pierwszy draw musi być signed mniejszy od drugiego. Oba argumenty pozostają
na stosie do wspólnego ADD ESP,8; nie wolno zgubić kolejności RNG.

Następnie `006D42A0(match,side)` musi zwrócić niezerowe AL. Helper ma
52 instrukcje / 129 zgodnych bajtów i trzy powroty RET4. Czyta:
fixture `+3A/+40`, wskaźnik `+1C` albo `+20` oraz wywołuje
`00600A50(selected,0,byte40,0,0)`. Przy niezerowym wyniku wymaga bitu 0x4000
w `match+9766+side*18E3`; przy zerowym wyniku wymaga byte 3 albo 4 w
`match+1AB+side`. Typ fixture 1 lub 9 od razu zwraca false.
Zależność ma już [oracle i port na surowych danych](decision-eligibility.md)
dla dokładnych argumentów tego callera. Nowe kontrole obejmują dwordy
kalendarza `+9ACE/+9A01`; wynik helpera nie jest wejściem portu.

Istniejący `006CE310` jest wywołany z mode=1. Audyt aliasów ESP daje pięć
wskaźników na wejściowe offsety ramki: `+4A,+4B,+6F,+6D,+6E`, w tej kolejności.
Do dalszej gałęzi przechodzą tylko signed AL=1 albo 2.

## Dwa wyjścia i zapisy

Zwykłe wyjście: `00711A87`, ESP niezmienione. Może ustawić byte `frame+5F=1`
i zawijanie `frame+14 += 4000`, gdy źródło jest na odpowiedniej połowie,
signed `source29 > -20`, a signed `frame10 < 0`. Pozostałe zmiany ramki to
pięć outputów kontekstu. Nie ma tu bezpośredniego zapisu do źródła lub meczu;
pełny graf helpera jest sprawdzony osobnym korpusem, a arena nowego bloku
pozostaje bez zmian w opisanych 24 576 przypadkach.

Wcześniejsze wyjście: PUSH 1 w `00711A42`, JMP `007139CB`, **ESP−4**.
Występuje na bocznych kolumnach i blisko właściwego końca boiska po spełnieniu
wcześniejszych warunków. Cel przekazuje źródło do `0070EC80`, zapisuje słowo
akcji `source+198=0x10` i przechodzi do epilogu. Ta akcja jest poza zakresem;
nie wolno zastąpić wcześniejszego wyjścia zwykłym RET ani zaliczyć wykonania
akcji bez portu `0070EC80`. Analiza CFG potwierdza spójny ESP na obu wyjściach.

Nie ma x87 w samym bloku, lecz niezamknięte helpery mogą go używać.
EBX i EDI są modyfikowane przez RNG i zegar. Port eksportuje pełny EBX;
pozostałe rejestry scratch nie są eksportowane. Późniejszy audyt integracji
potwierdził brak ich istotnych wejściowych zależności oraz jawną maskę EBX.
Poprzednia granica eksportuje jedynie BL, więc nie wolno uznać wyższych bitów
EBX za odtworzone przez samo sklejenie interfejsów.

## Kolejność dalszej pracy

Helper, osobny oracle bloku i późniejszy ciągły oracle od `007110BB` są
gotowe w opisanych domenach. Wcześniejsza ścieżka nadal zatrzymuje się przed
`007139CB` z PUSH 1; wykonanie `0070EC80` wymaga osobnego kontraktu i portu.
Następne są rozszerzenie tracera oraz aktywne live.

```
python3 tools/choice_audit/decision_late_gate.py
```


## Port i oracle — 2026-10-21

`geometry.decision_late_gate` oblicza cały blok na surowym źródle, zegarze,
rekordzie, stanie meczu i ramce. Wywołuje samodzielne
`records.decision_fixture_gate` i `geometry.score_context(mode=1)`;
wyniki oryginalnych helperów nie są wejściem portu. Pięć wyjść kontekstu
jest zapisywanych pod `+4A/+4B/+6F/+6D/+6E`.

**24 576 przypadków PC24/53/64, 25 017 rzeczywistych RNG, zero różnic.**
Wszystkie trzy miejsca RNG wykonane: `00711921` 17 529 razy, `007119B5`
i `007119BE` po 3744. Bounds: 1134 ujemne, 504 zerowe, 23 379 dodatnich.
Nie ma rekurencji RNG: osiągane bounds to signed byte, 10 lub 20.

Pasywne liczniki potwierdziły 2799 wywołań pełnego `006D42A0` i 912
wywołań `006CE310`; port sprawdza także, czy oba helpery faktycznie wykonano. Zwykłe wyjście: 24 525 przypadków. Wcześniejsze wyjście:
51 przypadków z argumentem 1 i ESP−4. Aktywna korekta oceny o 4000:
18 przypadków, porównana modulo 2³² wraz z byte `frame+5F`.

Oryginał bazowy i obserwowany dają identyczne ramki, rejestry śledzone przez
bridge, PRNG i wyjścia. Powtórzenie całego korpusu jest identyczne; wszystkie
17 klas mutacji wykryte, także adres wyjścia, stos, argument, EBX, wyjścia
kontekstu, liczniki helperów i site/bound/result/stany RNG. Sprawdzono brak
zmian pełnej areny 1 MiB, zachowanie CW/TOP x87 i znacznika diagnostyki.
[Raport](../experiments/decision-late-gate-result.json).

```
python3 tools/penalty_oracle/run_decision_late_gate.py
```

Kod portu: `src/sim/geometry/decision_late_gate.odin`.
Port eksportuje pełną ramkę, EBX, końcowy PRNG, uporządkowane losowania
oraz kontrakt obu wyjść. Korpus ma poprawne współrzędne boiska i strony 0/1,
ważne wymagane wskaźniki, prosty bezpośredni klub/rozgrywki i kalendarz.
Szersze grafy rodziców/właścicieli obejmuje osobny korpus helpera.
Diagnostyka UI, rejestry scratch, wykonanie akcji za granicą wyjścia,
ciągły dispatcher i live nie są zaliczone tym wynikiem.

Regresja na zapisanych korpusach: wcześniejszy external lookup 12 288
przypadków / 36 864 wyniki i korekty dystansu 12 288 przypadków / 6120 RNG,
oba bez różnic po dodaniu nowych plików do pakietów Odin.


Późniejsza [ciągła integracja od 007110BB](decision-late-step.md) ma 576
zgodnych przypadków i oba wyjścia. Wyjaśnia maskę EBX oraz rzeczywisty pomiar
ESP; nie jest rozszerzeniem pokrycia live.
