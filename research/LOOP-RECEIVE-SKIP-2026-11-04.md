# Przyjęcie piłki po pominięciu pierwszego kierunku — 2026-11-04

Kontynuacja [wznowienia i zagnieżdżonego ruchu](LOOP-RESTART7-MID-2026-11-04.md).
**28 pełnych /29 podjętych /55 żądanych** wywołań roota bez resetu. Pełna arena
1 MiB i **22181 uporządkowanych wywołań RNG bez różnic** na00713AD2.
Dwudziesty dziewiąty obieg pozostaje częściowy. **Punkty3–4 i G2/G3 otwarte.**

## Osiągnięta gałąź przyjęcia

Niezerowy pierwszy RNG5 z006F732D zeruje frame54 i prowadzi do006F7A8F.
Pierwsze porównanie było ściśle przegrane, więc test006F7A99 pomija drugie
losowanie5 i przechodzi do drugiego wywołania kierunku na006F7AC7.
Zamiast wykonywać pierwszy helper, nowy adapter wchodzi w istniejący
loop_receive_second_direction.

Osobno porównano aktualną kolejność argumentów: **20005744,200076A0, komenda21,
czwarty argument-1, flaga18=0**. To wartości i stan źródłowy, bez dostarczania
wyniku pomocniczego. Wyjście14 resetuje sam helper; frame18 jest inicjalizowane
zerem w oryginalnym prefiksie006F6C00. Nietknięty incoming output28 nie jest
obserwowany na zweryfikowanym powrocieAL=0.

Punkty kontrolne006F7AC7/006F7ACC są ograniczone do nowej gałęzi. Wcześniejsze
wywołania tego samego helpera nadal przechodzą; porównanie nie zatrzymuje się
na starym callerze w9. obiegu. Oryginalny marker jest ustawiany przy rzeczywistym
skoku006F7342. Na006F7ACC **AL=0, output14=0 i flaga18=0**, arena oraz21996
RNG są zgodne. Dalszy powrót wykorzystuje wspólne moduły przyjęcia.

## Naprawa brakującego końca odzyskania piłki

Po podłączeniu przyjęcia arena i stan generatora zgadzały się, lecz dokładna
sekwencja RNG ujawniła pominięte wywołanie z bound0 na **006F9D18**.
Oryginał po powrocie z007103E0 wraca do wspólnego006F9CD0. Adapter odzyskania
oddawał wewnętrzny position_chain do wrappera roota albo kończył funkcję
bez wspólnego końca, zamiast wznowić właściwego callera.

Zastosowano lokalne dokończenie zagnieżdżonego ruchu i wspólny
loop_receive_recovery_tail dla odzyskania bez przeciwnika i zwycięstwa źródła.
Zachowano test pola bramkowego i wywołanie RNG z aktualnym signed player+31.
Na osiągniętej ścieżce wynosi ono0. Wywołanie nie zmienia stanu generatora,
jednak pozostaje elementem oryginalnego kontraktu i porównywanej sekwencji.
Nie usunięto go z oczekiwanego trace ani nie osłabiono porównania.
Osobna próba przekłamania zmienia oczekiwany bound tego konkretnego wywołania.

## Komentarz1F44 i bonus

Dalsza pętla dochodzi do00713AC8 z flagą1A7. Port oblicza aktualne argumenty
komentarza1F44, wykonuje istniejący moduł kolejki i zwiększa player+35 o25.
Na **00713AD2** porównano zegar, aktualnego zawodnika i wynikowy WORD35.
Guard oryginału jest uzbrajany przez faktyczne wykonanie komentarza; wcześniejsze
przejścia00713AD2 bez komentarza nie zatrzymują porównania.

Arena i **22181 RNG** są zgodne. Kontynuacja po00713AD2, w tym dalsza decyzja
ruchu i wybór przeciwnika, pozostaje kolejnym punktem do połączenia.

| Wariant | Pełne/podjęte | RNG | Granica |
|---|---|---|---|
| receive-skip-entry |28/29|21992|006F7AC7|
| receive-skip-return |28/29|21996|006F7ACC|
| receive-skip-complete |28/29|22179|00713AC8|
| receiver-notice-complete |28/29|22181|00713AD2|

## Weryfikacja

Cztery scenariusze na końcowych źródłach mają identyczne powtórzenia oryginału
i potwierdzoną neutralność obserwatora. Świeży checker: **266/266 regresji
pętli PASS**. Próby przekłamań: **87/85/92/88 wykryte**; deskryptory nieaktywne
**2/2/2/2** wydzielone. Nowe próby cofają domeny kolejnych adapterów oraz
sprawdzają zachowanie wywołania RNG0. Nadal porównuje się wszystkie bajty
areny i każdy zapis uporządkowanej sekwencji RNG, także wywołania bez przesunięcia
stanu.

Archiwum: **1529 plików /193 etykiet**, rejestr409 kontroli.
Czyste odtworzenie siedmiu archiwów: **2038 surowych /1011 pochodnych**,
zgodne SHA256; ochrona różniącego się pliku lokalnego PASS.

[Integracja](experiments/receive-skip-integration-20261104.json),
[regresja](experiments/regression-receive-skip-loop-batch-2026-11-04.json),
[odtworzenie](experiments/loop-receive-skip-clean-restore-20261104.json).

Nadal jest to prywatne wykonanie oryginału z jawnego wariantu złożonego:
wcześniejsze wejście roota plus osobne odczyty kalendarza, klubów i story.
Bez nowych pomiarów live. Wejście, game/runtime EXE, test.sav i tablica RNG
zachowują SHA256.28 rootów nie dowodzi20 akcji tej samej klasy dlaG3;
G2 wymaga55 pełnych jednostek.
