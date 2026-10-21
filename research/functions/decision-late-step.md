# Ciągły dispatcher 007110BB..00711A87

2026-10-21. EXE SHA-256
`0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86`.

`geometry.decision_late_step` uruchamia cały wcześniejszy pipeline i
[blok końcowej bramki](decision-late-gate.md). Jedno wejście PRNG przechodzi
kolejno przez presję, wybór kandydata, taktykę, ocenę strzału, margines,
korekty dystansu i nowy blok. Żadna przechwycona ramka pośrednia, ocena,
odpowiedź helpera ani pośredni stan PRNG nie jest wejściem portu.

## Granica i rejestry

Zwykłe wyjście jest przed `00711A87`, ESP+0. Wcześniejsze jest przed
`007139CB`, ESP−4, z argumentem 1. Wykonanie `0070EC80`, zapis akcji
`source+198=0x10` i dalsza kontynuacja nie należą do tej granicy.

Poprzedni port eksportował BL, a nie cały EBX. Audyt 121 instrukcji nowego
bloku śledzi pochodzenie bajtów rejestrów w CFG: od wejścia potrzebne są
ESI (źródło) i ESP (ramka). Wartości EAX/ECX/EDX/EDI, wejściowe flagi ani
wyższe bajty EBX nie sterują adresami, argumentami lub rozgałęzieniami tego
bloku. DI jest zapisane przed odczytem jako signed word; pełne EDI jest
później nadpisane przed porównaniem. EBP przechodzi jako zachowana tożsamość
cache i nie jest konsumowane w nowym bloku.
[Audyt i założenia ABI](../experiments/decision-late-join-audit.json).

Zintegrowany wynik ma jawne `ebx_known_mask`:

- `0x000000FF`, jeśli nowy blok pominięto przed losowaniem zegara;
- `0xFFFFFFFF`, gdy wykonano `00711921`, nadpisujące cały EBX.

Konsument może użyć tylko bitów `late.ebx & ebx_known_mask`. Nie rozszerzamy
kontraktu poprzedniego portu przez domyślne zerowanie nieznanych bitów.
Odin przekazuje wyliczone wcześniej BL; pełny nowy wynik EBX jest obliczany
samodzielnie po losowaniu. Pełne scratch EAX/ECX/EDX/EDI i EFLAGS nie są
wynikiem API. Przed następną kontynuacją potrzebny będzie kolejny audyt ich
żywotności.

## Oryginał i porównanie

**576 przypadków PC24/53/64, 18 118 zdarzeń RNG, zero różnic.** Pierwsze
432 przypadki rozwijają dotychczasową serię; dodatkowe 144 to celowane
surowe wejścia obu stron, kalendarza i obu wyjść. Zmiany przygotowuje się
przed `007110BB`, bez nadpisywania ramki lub odpowiedzi na granicy bloków.

Pokrycie nowego bloku:

- 214 losowań `00711921`, po 153 z `007119B5` i `007119BE` (520 nowych RNG);
- 132 rzeczywiste wywołania `006D42A0`: strona 0 — 57, strona 1 — 75;
- 123 wywołania bramki z niepustym rekordem rozgrywek, w tym 30 konfiguracji
  z blokadą dword kalendarza; oryginalne helpery wykonują kontrole;
- 72 wywołania `006CE310(mode=1)` i 18 aktywnych korekt `+4000`;
- 525 zwykłych wyjść i 51 wcześniejszych (24 dla strony 0, 27 dla strony 1).

Zachowane pokrycie poprzednich fragmentów: 78 strzałów, 24 dopisane rekordy,
oba miejsca wyboru kandydata, 108 losowań marginesu i wszystkie trzy miejsca
RNG korekt dystansu. Łączny strumień zawiera także 192 wywołania rekurencyjne
PRNG z wcześniejszych fragmentów.

Każde wejście oryginału ma trzy przebiegi:

1. Bazowy oryginał z granicami zatrzymania.
2. Oryginał z obserwacją RNG, helperów i wcześniejszych punktów kontrolnych.
   Pełne arena/ramka, śledzone rejestry, PRNG i payloady list są identyczne.
3. Obserwowany oryginał z zastąpieniem EAX/ECX/EDX/EDI stałymi i zmianą
   wyższych bitów EBX na wejściu `007118EA`. Stan istotny dla kontraktu,
   zdarzenia RNG, helpery i wyjścia pozostają zgodne z bazą. Rzeczywiste ESP
   przed pierwszą instrukcją nowego bloku i na wyjściu potwierdza 0 albo −4
   we wszystkich 576 przypadkach, przed usunięciem argumentu przez bridge.

Cały korpus uruchomiono ponownie — identyczny wynik binarny. Odin porównuje
pełną ramkę, 40 rekordów zawodników, cache bramkarzy, zmianę meczu, listę,
BL/EBP, znane bity EBX, granicę stosu i wszystkie uporządkowane zdarzenia RNG
(site/depth/candidate/bound/result/stan przed i po). Bazowy i obserwowany
oryginał porównują całą arenę 1 MiB; zachowane są CW/TOP x87 i znacznik
diagnostyki. Nie dopuszczono nowych zapisów do areny poza wcześniej
zidentyfikowanymi skutkami prefixu.

[Manifest akwizycji](../experiments/decision-late-step-acquisition.json),
[pełny raport walidacji](../experiments/decision-late-step-result.json),
[format binarny DCP2](../structures/decision-late-step-oracle-v2.md).

## Mutacje, brak danych i regresje

Wykryto wszystkie **35 klas mutacji**, obejmujące obie krawędzie, ESP,
argument, maskę/znane bity EBX, ślad RNG, liczniki helperów, ramkę, payloady,
cache i zapisy zawodników z wcześniejszych fragmentów. Usunięcie wymaganego
wskaźnika kalendarza, rekordu źródła albo ostatniego bajtu śladu jest błędem.
Kontrola dodatnia: zmiana niewymaganych wyższych bitów EBX przy masce 0xFF
pozostaje akceptowana; ta sama zmiana przy pełnej masce jest wykrywana.

Aktualny checker przeszedł regresję zapisanych oryginalnych korpusów:
432 przypadki do `007118EA` / 4656 RNG oraz 432 do `00711761` / 4155 RNG,
oba bez różnic. To ponowny replay wcześniejszych akwizycji, nie nowe pomiary
oryginału na tych granicach.

```
python3 tools/penalty_oracle/run_decision_late_step.py
# Ponowna walidacja zapisanej akwizycji bez ponownego uruchamiania Wine:
python3 tools/penalty_oracle/check_decision_late_step.py
```

Kod: `src/sim/geometry/decision_late_step.odin`. Driver tworzy prywatną,
kontrolowaną przez jednoznaczne podmiany kopię istniejącego oracle w build/;
źródło wcześniejszych natywnych trybów pozostaje bez zmian. Wersjonowane są
źródła, manifest i hashe; duże korpusy binarne pozostają w ignorowanym build/.

Domena pozostaje jawnie ograniczona przez kontrakty poprzednich fragmentów,
poprawny graf rekordów/tabel, boisko i nearest-even PC24/53/64. Reguły
normalizacji i część stałych modułu pochodzą z istniejącego adaptera fixture.
Ten wynik zamyka ciągłą integrację najbliższej serii, nie cały dispatcher/M4,
live nowej granicy ani zgodność pełnego meczu.
