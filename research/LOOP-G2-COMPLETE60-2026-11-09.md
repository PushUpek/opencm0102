# G2 — pełne okno 60 obiegów Sparta–Man Utd

Potwierdzono całe zapisane okno `g2-live-20261108f`: **60/60 zwykłych
obiegów**, zegar **278→353**, **46 132 losowania pętli** i **2 losowania
wywołującego**, końcowa arena **1 MiB zgodna**, brak kontrolowanego sufiksu.
To zamyka zwykłe okno G2; **G2/T10 pozostaje otwarta** dla ciągłego meczu
od kickoffu przez przerwę do końca oraz końcowej publikacji.

## Dowody live

- [Kanoniczny replay](experiments/g2-live-20261108f-gate-check.json):
  exit0, `full_arena=true`, 120/120 próbek kolejki, 120 próbek fizycznych,
  90/90 zdarzeń akcji, 35/35 szerokości formatera z rzeczywistych metryk,
  2/2 losowania i oba końcowe pierścienie renderera zgodne.
- [Pełne rekordy zawodników](experiments/g2-live-20261108f-final60-full-player-comparison.json):
  120/120 próbek po 40×446 bajtów, zero różnic. Źródła symulatora skopiowane
  bez zmian do odrębnego checkera. [Celowa mutacja wykryta](experiments/g2-live-20261108f-final60-full-player-mutation.json), pochodny pakiet
  przywrócony; surowy ślad niezmieniony.
- Regresja wcześniejszego D: 71/71 pełnych próbek zawodników nadal zgodne;
  granica 0084B8B0 po 35 pełnych obiegach pozostaje jawna.

Nagranie F pochodzi z pierwszej połowy meczu Sparta Prague–Man Utd,
12 września 2001, od minuty24 po kontuzji Beckhama. Wejście ma 21 aktywnych
zawodników i 258 rekordów zdarzeń. Oba końce grafu odczytano dwukrotnie;
po odłączeniu przywrócono 6/6 bajtów. Nie zmieniano składu ani rekordu meczu.
Odrzucone próby C i E pozostają odrzucone; żadna nie jest wejściem replayu.

## Przeniesione ścieżki

1. Strzał fazy4 oraz daleki strzał ze skrzydła, z normalnym ryzykiem pary
   przy pustym obrońcy; zapowiedź komendy3 zachowuje argument dodatkowy7.
2. Niecelny strzał po bloku: kara i losowanie staff+5A są poza warunkiem
   centralnego obrońcy. Dodatkowe reakcje fazy5 zachowują ramkę strzelającego.
3. Końcowa ocena specjalnych poleceń przy pustym posiadaczu; dodatnia
   druga notyfikacja faulu dla flagi2 i poprawione mapowanie jej komunikatów.
4. Krajowa taktyka przy nierównej liczbie aktywnych graczy.
5. Margines przechwycenia odejmuje przeskalowane pierwsze losowanie,
   odczytane ze stosu z nadal obecnym argumentem RNG, zamiast numeru komendy.
6. Czysty chwyt przy proporcji≤51 i ocenie bramkarza≤375: rzeczywiste
   komunikaty, aktor, zajętość, statystyka i przekazanie piłki. Dalsze gałęzie
   pozostają jawnymi granicami. Poprawiono adres znacznika komentarza:
   `4*(code + side*1000) - 0x7AE2`, także w teście integracyjnym.

Kolektor zapisuje surowe nazwy trenerów i aliasy, pozwala na4096 rekordów
zdarzeń i używa osobnych plików planu każdego odczytu. F potwierdza odczyt
258 rekordów. Nie dodano wyniku natywnego helpera nazw jako wejścia portu.

## Oracle i regresja

- [Pusta piłka / końcowa ocena](experiments/action-target-final-null-result.json):
  24 576 przypadków, 70 302 RNG, 194 mutacje, powtórzenie identyczne.
- [Margines przechwycenia](experiments/shot-intercept-margin-2026-11-08.json):
  196 608 przypadków, wszystkie signed16 wyniki, PC24/53/64, zero różnic,
  identyczne powtórzenie i wykryta mutacja. Poprawny adapter prywatnego
  oracle zachowuje argument na stosie konsumowany przez oryginalne ADD ESP4.
  Nieudana pierwsza wersja adaptera nie stanowi dowodu.
- Dodano trzy kontrole core: powyższe dwa korpusy i pełne60 F z odtworzeniem wejściowego rejestru i porównaniem końcowego. Świeża kompilacja wszystkich495 kontroli oraz ponowne kompilacje dwóch poprawionych adapterów dają **495/495 core PASS**, **9/9 pakietów PASS**.
  [Regresja końcowa](experiments/regression-g2-complete60-final-core-2026-11-09.json),
  [pochodzenie kompilacji](experiments/g2-complete60-build-provenance-2026-11-09.json).
  Pierwszy przebieg493/495 zachowano: test aktora miał stary adres znacznika,
  a nowy wpis pełnego okna wskazywał pakiet rejestru bez wymaganego końca.
  Po poprawkach oba testy i cała regresja przechodzą.

## Dalsza praca

Zachować komplet w nowym archiwum. Następnie zebrać pełny mecz z aktualnym kontekstem odświeżania, nazw i rejestru.
Starszy pełny mecz kończy się w porcie na brakującym kontekście odświeżania
006EECB0; późniejszy odczyt z innego meczu nie może uzupełnić tego wejścia.
Nie sumować obiegów różnych meczów do kryterium ciągłego przebiegu.
