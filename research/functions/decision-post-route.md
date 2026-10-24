# Routing po006CFE10 i częściowe powroty callera

Porty:`geometry.action_post_route`, `geometry.decision_execution_post_route`,
`numeric.action_post_energy`. Poprzedni etap:
[wykonane normalne zdarzenia](decision-registered-loop.md).

## Routing i zmiany stanu

Po prawdziwym powrocie006CFE10 oryginał testuje zwycięzcę. Gdy istnieje,
porównuje signed winner.score z signed low16 BP. Mniejszy wynik powoduje
RNG5 przy0070EDB7. Wynik niezerowy zeruje lokal+14 i kieruje do
0070F7B8:zapis signed komendy w target+198,inkrementacja byte target+4,
a następnie helper roli006C38C0. Inne przypadki przygotowują rzeczywiste
argumenty helpera kierunku006CFC60,który dalej wywołuje006E9820.
Oba helpery są tutaj stopami przed wywołaniem.

Brak zwycięzcy przechodzi do0070FFF6. Oryginał sprawdza signed współrzędne
źródła,a poza odpowiednim prostokątem losuje z signed word source+31.
Przy wyniku<-10 aktualizuje+1A2 i przygotowuje komentarz211D.
Nie zastępujemy takiego wynikuRNG0 ani nie omijamy ujemnego bound.

Pozostałe przypadki dochodzą do007100D3. Zapisywane są match+8EAB,
inkrementacja własnego bajtu+8D46/47 oraz odjęcie10 od dodatniego signed
bajtu drugiej strony. Source+19C dostaje wrapping16-bit dodawanie różnicy
BP i frame+20,a dopiero potem signed clamp[-200,200]. To inne liczniki
niż signed counter+F639 aktualizowany w helperze zdarzenia.

TrybFF lub source.word198=16 pomija późniejszy komentarz i osiąga oryginalny
RET4 przy00710267. Powrót kieruje do dispatcherowego MOV word16 przy007139D2.
Obserwator odtwarza niezmienione9 bajtów tego MOV w trampolinie,a kończy
fragment na007139DB. W pozostałych osiągniętych ścieżkach argument niezerowy
prowadzi do komentarza2133. Komentarze006D6F70 nie są wykonywane;
ich wpływ na RNG i stan pozostaje otwarty. Argument0 ma wcześniejszą
jawną granicę0071019A przed dalszym routingiem roli.

Wynik API rozdziela `called`,helper `boundary`,`post.returned` oraz
`source198_stored`. Końcowe widoki zawodników odczytuje się przez
`decision_execution_post_route_player`;poprzedni etap pozostaje przed
routingiem. Raw match+8EAB i commentary-context z+8F7A są osobnymi wejściami.
Wszystkie wcześniejsze wybory,ryzyka,registry i RNG są liczone w porcie.

## Argumenty i granice oracle

Granice:0070EE2E(kierunek),0070F7D4(rola),007100CE i0071024E(komentarze).
Native zapisuje przygotowane argumenty oraz ECX,po czym kontrolowanie
odwija harness. Nie uruchamia pominiętego helpera i nie wraca z fikcyjnym
wynikiem do dalszej logiki. Taki bounded unwind pomija dispatcherowy MOV16.
Wyłącznie rzeczywisty powrót znanej ścieżki callera wykonuje zapis.

Adresy trzech lokalnych outputów helpera kierunku są normalizowane do
frame offsets28/24/1C. Dla argumentów mających zdefiniowany tylko niski bajt
porównanie używa maski255;nie fabrykujemy nieinicjalizowanych starszych bitów.
Pełne przygotowane słowa są zachowane w korpusie dla dalszej analizy helpera.
Lokal+14 jest sprawdzany po jego zapisie;na innych ścieżkach jego nieznana
wartość nie jest kontraktem. Pozostałe znane pola,pełny BP,counters,players,
ordered RNG i stack delta rzeczywistego RET4 są sprawdzane.

```
python3 tools/penalty_oracle/audit_decision_post_route.py
python3 tools/penalty_oracle/run_decision_execution_post_route.py
python3 tools/penalty_oracle/run_decision_execution_post_route.py --replay-existing
python3 tools/penalty_oracle/run_action_post_energy.py
```

## Wyniki

Ciągły oracle422/0,43419 RNG,298 wykrytych mutacji.
126 wejść do post-call route:57 granic kierunku,3 granice roli,
15 granic komentarza211D,18 komentarza2133 i33 rzeczywiste powroty ze store16.
Osiągnięto3 dodatkowe RNG5 i66 losowań signed source+31.
51 wspólnych ogonów:24 wyniki+19C=200 i27 wyników-200.
Dziedziczone12 normalnych zdarzeń:6 przyjętych,6 odrzuconych;registry i jej
pośrednie checkpointy pozostają zgodne. Baseline,obserwatory,powtórzenie
akwizycji i perturbacje scratch są zgodne.

Wejścia obejmują zróżnicowane bajty liczników,signed source+31=-32768,
zmienione początkowe+13A/+19C w jednym wzorcu oraz dodatkowy początkowy seed
CRT dla dwóch jego wariantów. Są to wejścia przed dispatcherem,bez podawania
odpowiedzi RNG lub locals z pomiaru. Nieparzyste wzorce zaczynają z word198=16,
co umożliwia rzeczywiste powroty bez nierozpoznanego komentarza. Wszystkie33
zapisy są w tej próbce idempotentne;nie dowodzimy nowym korpusem zmiany
word198 z innej wartości. Audyt bajtowy potwierdza bezwarunkowy literal16.

Osobny original fragment0071004F..007100AB:12288/0,wszystkie256 signed
staff bytes,16 pól,PC24/53/64,3 mutacje. Mnożnik to oryginalne f32
0x3F866666;retained PC product porównuje się z f32 floor(25-staff5D)*2,
a potem z limitem100. Pierwszy FST do+1A2 nie zastępuje zachowanego produktu
w x87. Kontrakt inputów:signed zero albo skończona magnituda2^-16..5000.
Zachowanie na NaN/subnormal nie jest dołączone do domeny.

Regresje:poprzedni registered-loop422,risk-loop24576,loop-events12288,
low-event24576;0 rozbieżności. Cztery pakiety Odin sprawdzone bez ostrzeżeń.
[Wynik](../experiments/decision-execution-post-route-result.json),
[pozyskanie](../experiments/decision-execution-post-route-acquisition.json),
[audyt](decision-post-route-static.json),
[numeric](../experiments/action-post-energy-result.json),
[seria](../experiments/decision-post-route-series-result.json).

## Otwarty zakres

Closure006CFC60→006E9820,wykonanie006C38C0 w nowym callerze i komentarze
006D6F70 pozostają niepołączone. Nowe losowaniaRNG5 dają w korpusie wyłącznie
wynik niezerowy;brak nowej ciągłej próbki z RNG5=0. Inny tryb,argument0,
aliasy oraz szersze warianty flag wymagają dalszej celowanej walidacji.
Cleanup listy i właściwy epilog dispatchera00713CC5.. nie są wykonywane;
powrót całego dispatchera,mecz bez GUI i live nadal otwarte.
