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

Funkcja 0x006EECB0 używa pierwszej i drugiej tablicy podczas obliczania kary. Pochodzenie danych, znaczenie bitów i mapowanie pierwszej/drugiej tablicy na pozycję bazową/strzałkę pozostają do rozstrzygnięcia. Nie nadano jeszcze tym czytnikom definitywnych nazw w Ghidrze.

Odszukiwanie kodu: skan dyskowej sekcji .text dla literałów offsetów 0x8EBC/0x8EC4 wskazał kandydatów; następnie potwierdzono funkcje i dekompilację w Ghidrze. Samo dopasowanie czterech bajtów nie było traktowane jako odwołanie do pola.

Kolejne punkty: funkcja 0x006BC030 używa obu tablic, w tym masek 0x140/0x240/0x440; 0x006C3920 ujawnia alternatywny slot. Aby ustalić znaczenie pól, trzeba prześledzić zapis obszarów +0x930F/+0x9330 i ich ładowanie z taktyki.
