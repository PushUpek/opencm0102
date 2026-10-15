# Tablice pozycji w kontekście meczu

Aktualizacja: pochodzenie tablic z plików PCT oraz przebudowę z siatek opisano i sprawdzono wykonaniem w [tactic-layout.md](tactic-layout.md).

Analiza statyczna 2026-10-15. EXE SHA-256 `0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86`.

Funkcja inicjalizująca 0x006B7F20 ustawia cztery wskaźniki wewnątrz obiektu meczu M:

| Pole wskaźnika | Wskazuje na | Czytnik |
| --- | --- | --- |
| M +0x8EBC | M +0x930F | 0x006C38C0, side=0 |
| M +0x8EC0 | M +0xABF2 | 0x006C38C0, side=1 |
| M +0x8EC4 | M +0x9330 | 0x006C38F0, side=0 |
| M +0x8EC8 | M +0xAC13 | 0x006C38F0, side=1 |

Nie są to cztery niezależne alokacje; wskaźniki prowadzą do wnętrza kontekstu. Odległość między odpowiadającymi obszarami obu drużyn to 0x18E3. Nie należy jeszcze traktować tego jako rozmiaru kompletnej struktury taktyki.

Czytniki pobierają slot z signed byte zawodnika +0x19 (0..10) i stronę z +0x27. Każdy slot zajmuje uint16. Funkcja 0x006C3920 czyta pierwszą tablicę, ale używa slotu z pola zawodnika +0x1A.

Funkcja 0x006EECB0 używa pierwszej i drugiej tablicy podczas obliczania kary. Pochodzenie danych z osadzonych taktyk opisano w tactic-layout.md; powiązanie z geometrią Overview opisano w ../functions/tactic-editor.md. Obserwacja pełnego GUI oraz ślad meczu pozostają otwarte. Nie nadano jeszcze tym czytnikom definitywnych nazw w Ghidrze.

Odszukiwanie kodu: skan dyskowej sekcji .text dla literałów offsetów 0x8EBC/0x8EC4 wskazał kandydatów; następnie potwierdzono funkcje i dekompilację w Ghidrze. Samo dopasowanie czterech bajtów nie było traktowane jako odwołanie do pola.

Kolejne punkty: funkcja 0x006BC030 używa obu tablic, w tym masek 0x140/0x240/0x440; 0x006C3920 ujawnia alternatywny slot. Aby ustalić znaczenie pól, trzeba prześledzić zapis obszarów +0x930F/+0x9330 i ich ładowanie z taktyki.

## Port połączenia taktyki i kary

`src/legacy/match/positions.odin` zawiera częściowy model dwóch osadzonych
taktyk, flag slotów i liczników drużyn. `position_masks` odwzorowuje trzy
czytniki; `compute_position_penalty` pobiera parę masek i flagę 0x200000
właściwego slotu, wywołuje zweryfikowany algorytm i zapisuje licznik tylko
wybranej drużyny. Nie odświeża atrybutów ani nie tworzy pełnego obiektu meczu.

Dla slotu signed char spoza 0..10 oryginalne czytniki zerują dolne słowo
wyniku. Nie gwarantują wyzerowania całego EAX; port zwraca uint16.
Czytnik alternatywny używa +0x1A niezależnie od +0x19.
Strona również jest signed char, lecz oryginalne czytniki nie sprawdzają
jej zakresu przed adresowaniem. Port jawnie odrzuca strony inne niż 0/1,
bez próby odtworzenia odczytów poza obiektem. Obliczanie kary wymaga także
poprawnego slotu — odczyt flag slotów nie ma tej samej ochrony co maski.

Funkcja 0x005B5270 czyta uint64 pod T+0x188B+slot*8. Daje to
M+0xAA6D+side*0x18E3+slot*8. Nazwa sportowa flagi 0x200000 nadal
nie jest potwierdzona; model zachowuje pełne 64 bity i sprawdza tylko
znany bit, bez nadawania mu zgadywanej etykiety.

## Porównanie wykonaniem — 2026-10-15

`python3 tools/penalty_oracle/run_match_positions.py`

[Raport](../experiments/match-positions-result.json):

- 40 par różnych lokalnych taktyk PCT, każda występuje po obu stronach.
- 15 728 640 wyników trzech oryginalnych czytników: obie strony,
  wszystkie 256×256 kombinacji bajtów slotu głównego i alternatywnego.
- 168 960 porównań połączonej kary: trzy precyzje x87, 16 profili,
  obie strony, 11 slotów, cztery kombinacje flagi i aktualizacji.
- Zero różnic; porównano karę oraz oba liczniki. Oracle sprawdza również,
  że licznik drugiej drużyny nie ulega zmianie. Wartości flag zawierają
  dodatkowe bity w obu połowach uint64, by nie zakładać pustej reszty pola.

Oryginalne funkcje wykonano w syntetycznym kontekście z prawdziwymi
maskami z PCT. Harness ustawia wskaźniki zgodnie ze statyczną mapą;
nie wykonuje całej inicjalizacji 0x006B7F20. Nie przechwytuje meczu,
nie dowodzi znaczenia +0x1A i nie obejmuje wcześniejszego odświeżania
atrybutów ani późniejszych przeliczeń. Odczyt PCT/klasyfikator i edycje
siatek mają osobne raporty; ten eksperyment używa zapisanych masek PCT.
