# Pełny419840 po utracie bufora

Stan:2026-10-24. EXE SHA-256
`0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86`.

## Nowa partycja: odzyskanie

`parent_event_native_recovery.c` wykonuje cały419840, jego prefiks z x87/RNG,
zmiany relacji, datę i listę, następnie419AD0 i dwie wysyłki7863F0→785D40.
Alokacje listy i kolejki wykonuje oryginalny CRT; odmowa na wybranej próbie
HeapAlloc/HeapReAlloc jest kontrolowanym wejściem na granicy OS.

Pierwsza wysyłka wybiera odbiorców0..7, druga8..15. Pierwsza traci wskaźnik
kolejki na alokacji1..8. Druga tworzy nowe partycje i wykonuje oryginalny
realloc(NULL)→malloc. Początkowa pojemność0/100/200/800/1600slotów;
nowe bajtyA5 są jawnym wejściem eksperymentu. Metadane wcześniej utworzonych
partycji pozostają, ale ich starych wiadomości nie ma w nowym buforze.

Stary bufor pozostaje żywy. Oracle zapamiętuje go po pierwszej wysyłce,
sprawdza jego cały hash i HeapValidate po wykonaniu drugiej, a zwalnia go
wyłącznie podczas własnego cleanup. Sprawdzenie nie przypisuje tego zwolnienia
oryginałowi. Dwa wykonania każdego fixture (obserwowany/nieobserwowany prefiks)
porównują stan i wpływ obserwacji. Właściwe korpusy powtarza runner.

960fixture są zgodne z `parent_event_grown(...,allow_recovery=true)`.
Porównanie obejmuje pełne wiadomości, metadane/hashe/sloty, licznik, dziennik
alokacji, rzeczywisty tekst diagnostyki, listę/datę/relacje, RNG i x87.

## Istniejąca partycja: wyjątek

`parent_event_native_fault.c` także zaczyna od pełnego419840. Pierwszych ośmiu
odbiorców pasuje do obu krajów (primary/secondary); po utracie bufora kolejna
wysyłka wybiera istniejącą partycję. Następuje rzeczywisty odczyt przez bazę0
pod785F43. SprawdzamyC0000005, adres instrukcji i efekty przed wyjątkiem.

Domena tej próby ma początkowo0/100slotów. Adres odczytu pozostaje poniżej
64KiB. To istotny warunek: przy większej początkowej pojemności zerowa baza
plus przesunięcie może trafić w zmapowaną pamięć. W próbnej konfiguracji800
slotów taki odczyt nie spowodował oczekiwanego wyjątku; nie generalizujemy
wyniku do wszystkich mapowań. Rozszerzony model rodzica odrzuca taki zakres,
zamiast deklarować uniwersalny crash.

VEH przechwytuje wyłącznie wskazany wyjątek drugiej wysyłki w prywatnym oracle.
Przekazuje sterowanie do cleanup, odtwarza zapisany stos i SEH eksperymentu.
Nie jest to normalny powrót oryginalnej funkcji; pełny caller nie kończy się
sukcesem. Kod nie wywołuje tej awarii w uruchomionej grze.

960fixture porównuje częściowy stan i dokładny adres błędnego odczytu.
`Parent_Event_Grown_Result` udostępnia `access_fault`, `fault_offset`,
`fault_call` oraz liczbę odzyskanych buforów. Domyślne API pozostaje bez zgody
na odzyskiwanie; nowy zakres włącza jawny argument `allow_recovery=true`.

## Odtworzenie i granice

`python3 tools/penalty_oracle/run_parent_event_native_recovery.py`

Dwa korpusy po960, powtórzenia bajtowo identyczne,281wykrytych mutacji,
7świeżych regresji i poprawny records check. Raport:
`research/experiments/parent-event-native-recovery-result.json`.

To dwa warianty kanonicznego rodzica z osobnymi rekordamiaux/name i jednym
wywołaniem. Pozostają dowolne aliasy, powtarzane wywołania rodzica oraz skutki
zerowej bazy przy adresach zależnych od mapowania. Nie zamyka to całego etapu5.
