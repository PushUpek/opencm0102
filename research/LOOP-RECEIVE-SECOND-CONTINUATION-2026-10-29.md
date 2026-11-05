# Dwanaście pełnych obiegów po kolejnym odbiorze — 2026-10-29

Połączono drugie wywołanie kierunku, osiągnięte wygrane przejęcie w fazie4,
nową gałąź celu akcji92 oraz późniejsze swobodne przejęcie. Wynik:
**12 pełnych /13 podjętych /55 żądanych** wywołań roota w jednym procesie
oryginału i jednym stanie portu. Arena1 MiB i **10043 uporządkowane RNG bez
różnic**. Trzynasty obieg pozostaje częściowy. **Punkty3–4 i G2/G3 są otwarte.**

## Drugie wywołanie006CFC60

Rzeczywisty call z006F7AC7 ma siedem argumentów: źródło20005744 (slot9),
wybrany20006FA8 (slot23), komendę21, signed argument-1 i trzy adresy wyjść.
Uczestnicy są odwróceni względem pierwszego adaptera kierunku. Wyjścia
pozostają w tej samej ramce callera:28/14/18. Porównano argumenty, względne
adresy komórek i początkowe bajty wyjść1/2, które pierwszy helper zainicjalizował
zerami. Początkowego wyjścia0 nie obserwowano: poprzednia ścieżka bez zdarzenia
nie gwarantuje jego zapisu. Nie podstawiono zawartości stosu do obliczeń.

Podłączono istniejący kompletny moduł kierunku z właściwą kolejnością graczy,
metadanymi drugiego uczestnika, sędzią, taktykami i kontekstem człowieka/klubu.
Osiągnięty wynik AL=0, wyjścia1/2=0, cała arena i **6621 RNG** są zgodne.
Wynik nie jest danym wejściowym adaptera; helper wykonuje rzeczywiste dwa RNG.

## Przejęcie przez pierwszego uczestnika i akcja strony0

Po powrocie istniejące warunki kierują do006F979B z wybranym przeciwnikiem
oraz zapisaną fazą4. Przeniesienie posiadania, koszty, stan, liczniki i wybór
komentarza obliczono z surowych danych obu uczestników. Osiągnięty komentarz
**1F5D** jest zgodny przed006F9934 po6623 RNG. Wykonuje go istniejący moduł
kolejki/replay. Dalszy suffix przenosi stan na7B, aktualizuje statystyki obu
graczy, wykonuje właściwe testy odległości/kąta i wraca do007103E0. Alternatywy
zdarzeń i niepołączonych wywołań dyscyplinarnych zachowują granice.

Dalszy dispatcher wywołuje006FA490 z007137AC, parametrami(4,0) i graczem9
strony0 na(5,10), z kątem212 oraz niezerowym atrybutem10B. To inna gałąź niż
wcześniejszy adapter strony1. Dla osiągniętych flag12=1 i14=0 oryginał ma dwa
RNG(2) pionowego jitteru i jeden RNG(2) poziomego przesunięcia. Kotwica x=1
jest stała; kotwica y zaczyna się od10 i jest korygowana według pozycji gracza.
Podział midpoint zachowuje signed truncation oryginału.

Cel to **(2,10)**, komenda92, moved=1, wybrany=NULL. Siedem rzeczywistych
argumentów akceptacji z006FAB59 porównano po6692 RNG. Podłączono istniejące
bloki akceptacji i dalszej akcji92. Dziewiąty, dziesiąty i jedenasty obieg
kończą się bez resetu.

## Swobodne przejęcie i komentarz216E

Dwunasty obieg osiąga006F979B ze źródłem2000520A (slot6), NULL przeciwnika,
fazą2 i rzeczywistą flagą frame40=1. Flaga pochodzi z gałęzi006F7003: odbiór
wystartował w fazie4, test czystego toru ustawił komendę12 i zmienił fazę na2.
Port śledzi tę decyzję osobno, zerując ją przy każdym nowym odbiorze; nie
utożsamia jej z wcześniejszą zwykłą gałęzią fazy2. Zainicjalizowaną flagę
niezależnie porównano w diagnostyce.

Osiągnięta gałąź wykonuje przejęcie i komentarz **216E** z006F9AED. Po nim
oryginał skacze bezpośrednio do006F9C70, **pomijając zwykłą korektę player+19C**.
Pierwsza próba nowego adaptera miała tu wspólną korektę: próg RNG wynosił-200
zamiast0. Warunek poprawiono według rzeczywistego skoku. Końcowy przebieg
potwierdza całą arenę i RNG również po tym miejscu. Istniejące dalsze moduły
kończą dwunasty obieg.

## Dowody

| Punkt | Granica | RNG | Pełne/podjęte |
|---|---|---|---|
| ABI drugiego helpera |006F7AC7|6619|8/9|
| Powrót drugiego helpera |006F7ACC|6621|8/9|
| Wygrane przejęcie i1F5D |006F9934|6623|8/9|
| Suffix i kolejna selekcja akcji |006FA490|6689|8/9|
| Cel strony0 i argumenty akceptacji92 |006FAB59|6692|8/9|
| Jedenaście pełnych obiegów |006F979B|8950|11/12|
| Swobodne przejęcie i216E |006F9AED|8950|11/12|
| Dwanaście pełnych obiegów |006FA490|10043|12/13|

Wszystkie osiem punktów powtórzono na końcowych źródłach. Dla każdego:
oryginał powtarzalny, wykonanie bez obserwatorów identyczne, arena i kolejność
RNG zgodne. Każdy korpus wykonuje własny cały budżet od wspólnego wejścia;
nie sumowano resetowanych fragmentów jako pojedynczej pętli.
[Raport integracji](experiments/receive-second-continuation-integration-20261029.json)
zawiera obserwacje, hashe i ograniczenia.

Świeży wspólny checker: **223/223 PASS**, także na wszystkich wcześniej
zarejestrowanych scenariuszach
([regresja](experiments/regression-receive-second-loop-batch-2026-10-29.json)).
Testy przekłamań: **48/48,52/52,49/49,41/41,49/49,46/46,51/51,43/43 PASS**,
po jednym nieaktywnym odziedziczonym zakresie raportowanym osobno. Obejmują
ABI, surowe metadane drugiego uczestnika, porównanie komentarza, atrybut10B
strony0 oraz wyłączenie nowej domeny przejęcia.

Archiwum pętli:1185 surowych plików /150 etykiet; rejestr audytu366 kontroli.
[Czyste odtworzenie siedmiu archiwów](experiments/loop-receive-second-clean-restore-20261029.json)
potwierdziło **1694 surowe pliki i839 pochodnych replay bez różnic**,
z zachowaniem różniącego się lokalnego pliku.

## Następna granica i ograniczenia

Nowe006FA490 dotyczy **callera00711F33**, gracza20006DEA (slot22), strony1,
pozycji **(5,9)**, kąta **210**, fazy4 i argumentów(4,0). To nie nowo połączony
caller007137AC strony0 ani starszy caller00711F33 z fazy innej niż4 i y>9.
Następna praca: odtworzyć tę konkretną gałąź selekcji celu, porównać jej
argumenty akceptacji i połączyć dalszy trzynasty obieg.

Bez nowych odczytów live i zmian wejścia
`loop-restart-live-20261028c-calendar-later-20261029-club-later-story-later`.
Held root i późniejsze odczyty kalendarza, klubów i ID pozostają jawnym
wariantem kontrolowanym, nie jednoczesnym capture. EXE, zapis gry i tablica
RNG są niezmienione. Dwanaście prywatnych wywołań nie jest odbiorem G2/G3,
pełnym meczem ani walidacją wszystkich alternatyw nowych adapterów.
