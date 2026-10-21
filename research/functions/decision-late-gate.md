# Następny blok: 007118EA..00711A87

2026-10-21: kontrakt statyczny, bez portu lub dynamicznego oracle.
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
**00600A50 i jego rzeczywisty read-set nie są jeszcze domknięte**. Przyszły
port nie może przyjmować gotowej odpowiedzi tego helpera jako wejścia.

Istniejący `006CE310` jest wywołany z mode=1. Audyt aliasów ESP daje pięć
wskaźników na wejściowe offsety ramki: `+4A,+4B,+6F,+6D,+6E`, w tej kolejności.
Do dalszej gałęzi przechodzą tylko signed AL=1 albo 2.

## Dwa wyjścia i zapisy

Zwykłe wyjście: `00711A87`, ESP niezmienione. Może ustawić byte `frame+5F=1`
i zawijanie `frame+14 += 4000`, gdy źródło jest na odpowiedniej połowie,
signed `source29 > -20`, a signed `frame10 < 0`. Pozostałe zmiany ramki to
pięć outputów kontekstu. Nie ma tu bezpośredniego zapisu do źródła lub meczu;
skutki niezamkniętej zależności `00600A50` wymagają osobnej kontroli.

Wcześniejsze wyjście: PUSH 1 w `00711A42`, JMP `007139CB`, **ESP−4**.
Występuje na bocznych kolumnach i blisko właściwego końca boiska po spełnieniu
wcześniejszych warunków. Cel przekazuje źródło do `0070EC80`, zapisuje słowo
akcji `source+198=0x10` i przechodzi do epilogu. Ta akcja jest poza zakresem;
nie wolno zastąpić wcześniejszego wyjścia zwykłym RET ani zaliczyć wykonania
akcji bez portu `0070EC80`. Analiza CFG potwierdza spójny ESP na obu wyjściach.

Nie ma x87 w samym bloku, lecz niezamknięte helpery mogą go używać.
EBX i EDI są modyfikowane przez RNG i zegar; ich dalsza żywotność wymaga
sprawdzenia przy przyszłej integracji.

## Kolejność dalszej pracy

Domknąć `00600A50 → 006D42A0` na surowych danych, potem osobny oracle bloku
z obiema granicami wyjścia, pełną ramką, stack delta i RNG. Przed integracją
wcześniejszej ścieżki ustalić pełny kontrakt `0070EC80` albo jawnie zatrzymywać
oracle przed akcją z zaznaczonym wyjściem. Dalej dopiero port i ciągły replay.

```
python3 tools/choice_audit/decision_late_gate.py
```
