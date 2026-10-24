# Flagi celu006C949B..006C955D i samodzielne sterowanie

Stan:2026-10-24. Port obejmuje pełny blok flag, kończy się przed dalszą
punktacją i wyborem zwycięzcy. Nie zamyka stage-5 ani pełnego006CFE10.

## Kontrakt i walidacja offline

Niezerowe cover zapisuje1 do wyjściowego bajtu. Przy cover0 kod uwzględnia
stronę, signed Y kandydata/bramkarza (domyślnie12/-1), warunkowy RNG(10),
bezpośrednie słowo roli i RNG(2), ahead oraz oryginalne70DF20/70DEF0.
Bajt pozostaje niezmieniony, jeśli nie nastąpi zapis1. Stan PRNG i kolejność
obu miejsc losowania są częścią porównania. Bias musi mieścić się w0..32767.

`action-target-flags-result.json`:49152/0,PC24/53/64,14925 RNG,
104 mutacje. Powtórzenie, baseline/obserwator, arena,CW i TOP zgodne.
`decision-execution-flags-result.json`:52/0,15 ocen,6 wejść do bloku flag,
4764 RNG,66 mutacji i52 perturbacje scratch. Te6 wejść ma cover2,
więc warunkowe RNG bloku flag pokrywa osobny korpus, nie ta integracja.

## Live i sterowanie

Sterowanie istniejącym `game_input.exe` potwierdzono obrazem okna:
Man Utd–Charlton, pauza67→wznowienie76→pauza78. PID/HWND i tytuł są
sprawdzane przed SendInput; obrazy obejmują wyłącznie okno gry.

Pierwsza próba flag:25/0,12 RNG,PC53,cover0. Proces zakończył się przy90min,
kolektor zgłosił error8 i restored0. Wynik jest wyłącznie diagnostyczny,
nie jest zaakceptowaną próbą live. Przyczyna zakończenia nieustalona;
stary kolektor nie zapisywał kodu wyjścia ani przekazywanych wyjątków.
Dodano tę diagnostykę. Self-test po zmianie:32/0,35 RNG,7/7 przywróconych
instrukcji,odłączenie,error0 i poprawne dalsze zakończenie procesu fixture.
`audit_target_flags_live.py` domyślnie odrzuca niepoprawny cleanup;
`--diagnostic` zapisuje osobny raport z accepted_live=false.

Zabezpieczono test.sav i ponownie uruchomiono niezmieniony EXE wcm-analysis.
Zapis pochodzi z14lipca2001, wcześniejszy mecz nie był zapisany. Samodzielnie
wczytano karierę i przewinięto do sparinguFC Bayern–Man Utd26lipca.
Oryginalny zapis nie jest nadpisywany. Dalszy wynik ponownej próby znajduje
się w `target-flags-live-result.json`:32/0,10 RNG,49 mutacji,7/7
przywróconych instrukcji,odłączenie,error0.Gra działa,na18min pauza
z powodu kontuzji Keane’a.TylkoPC53,cover0 i wynikflag0;inne gałęzie
live nadal otwarte.Poprawny pomiar nie ustala przyczyny poprzedniego
zamknięcia i nie dowodzi naprawienia tego problemu.

## Język, kolejka i aktywna81

`flags-followup-result.json`:144/0,60 mutacji,3 profileFR/IT. Bajty metadanych
FF/FF (jawne -1/255) pomijają gramatykę i kopiują surową nazwę, bez spacji
wstawianej przez neutralne100/100. Pozostałe metadane i resolver encji otwarte.
Próba metadanych0..3 nie dała poprawnego korpusu w odrębnym adapterze;
nie poszerzono na tej podstawie kontraktu portu.

Kolejka przyjmuje osobny pełny obraz na każdą próbę alokacji w pojedynczym
wywołaniu, także nieudaną. Bez tej listy zachowuje poprzednie API.
Oryginalny CRT z adapterem świeżych bajtów:128×24=3072/0,119 mutacji,
8 ziaren,dwie fale utraty/odzyskania,zmienność po kroku i numerze alokacji.
Regresje poprzednich filli/obrazów i tłumaczeń zgodne. To nie pełne pule Odin
ani dowolne aliasy; zawartość Windows HeapAlloc nie jest przyjmowana za stałą.

Po restarcie bieżący manager potwierdzono przez0062E700 w tym samym procesie,
następnie odczytano516 aktywnych rekordów/15893staff,pool2800:typ81=0.
Obserwator odzyskiwania przywrócił4/4 instrukcje i odłączył się zerror0.
To nie jest pomiar zdarzenia81.

## Odtworzenie

```sh
python3 tools/penalty_oracle/run_action_target_flags.py
python3 tools/penalty_oracle/run_decision_execution_flags.py
python3 tools/penalty_oracle/run_flags_followup.py
python3 tools/runtime_probe/run_target_flags_self_test.py
```

Native oracle i self-test wymagają dostępu do testowej butelki CrossOver.
Przed live zweryfikować aktualnyPID/TID/HWND; adresów poprzedniego procesu
nie używać ponownie. Surowe korpusy i zrzuty znajdują się wbuild/.
