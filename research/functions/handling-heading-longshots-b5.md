# Kolejne pola: Handling, Heading, LongShots i +0xB5

Zweryfikowano tworzenie czterech pól w ciągłym przebiegu. Aktualny licznik
na początku PROGRESS.md i w working-attribute-inventory.json: 9/34.
EXE SHA-256 pozostaje przypięty do 0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86.

| Pole | Koniec ciągłego oryginału | Scenariusze | Porównania | Różnice |
| --- | --- | ---: | ---: | ---: |
| Handling +0xA5 | 0x006ECF3E | 98304 | 1474560 | 0 |
| Heading +0xA9 | 0x006ECFAD | 98304 | 1572864 | 0 |
| LongShots +0xB1 | 0x006ECFE2 | 98304 | 1671168 | 0 |
| +0xB5 | 0x006ED086 | 98304 | 1769472 | 0 |

Każdy przebieg zaczyna się od rzeczywistego wejścia 0x006EC010 i porównuje
wszystkie poprzednie wyniki. Nowe bajty umiejętności mają odrębne permutacje
wszystkich signed byte. Zachowano 32 profile, cztery warianty źródła,
256 packed bytes i x87 24/53/64, nearest-even. Runnery mają nazwy
run_refresh_through_handling.py, run_refresh_through_heading.py,
run_refresh_through_longshots.py i run_refresh_through_b5.py.

## Handling i LongShots

Handling bierze player+0x2A, LongShots player+0x31. Oba używają
working_attribute_float: (common+2*skill-local14)*binary64(0.1),
FST binary32, porównanie nadal niezdjętego extended i dolne ograniczenie.
Common zapisany w oryginalnym local+0x1C jako binary64 jest dokładnym int16.

## Czas życia lokalnych wartości w oracle

Handling nadpisuje stare kontekstowe float local+0x1C. Oracle nie odczytuje
na końcu nowego double jako dawnego float. saved_context_fixture.h instaluje
prywatny trampoline pod 0x006ECF0A, przed oryginalnym FSTP double.
Zachowuje EAX, kopiuje dawny float do bufora diagnostycznego object+0x1D8,
odtwarza EAX, wykonuje osiem oryginalnych bajtów FSTP/MOV i wraca do 0x006ECF12.
Oryginalne bajty są sprawdzane przed instalacją. ESP, flagi i stos x87
nie są zmieniane przez samą diagnostykę. Przy końcowym przechwyceniu stary
kontekst jest pobierany z kopii. Pozostała logika oryginału nadal wykonuje
się w kolejności; nie podmieniono wyników ani helperów.

## Heading

Player+0x2B, modyfikator to wcześniej zapisany binary64(local14*0.6).
Po bazie i ograniczeniu od dołu, dla wartości >18 i high!=0 wykonywany jest
finał 18+pow(value-18,binary64(1.2)). Wykładnik nie jest dokładnym 6/5.
working_heading.odin używa Q96 i jawnych zaokrągleń, bez hostowego log/pow.
Osobny oryginalny fragment 0x006ECF74..0x006ECFAD:
run_heading_power.py — 393216 porównań, zero różnic.
Weryfikowano końcowe binary32, nie wewnętrzne 80-bitowe transcendentalne wyniki.

## +0xB5

Player+0x32, bazowy scaled modifier binary64(local14*0.5).
Po (common+2*skill-scaled)*binary64(0.1), zapisie i ograniczeniu ujemnych
wartości następuje rzeczywisty pow z wykładnikiem pod 0x0096D6D0:
binary64 0x40019999A0000000 = 2.200000047683716 (poszerzone binary32 2.2).
Wynik jest mnożony przez binary64(0.05), dodaje się 1 i zapisuje binary32.
Dla wartości >16 i high!=0 dochodzi 16+pow(value-16,binary64(1.2)).
Te dwa kroki mają osobne zaokrąglenia i zapis pomiędzy nimi.

working_b5.odin modeluje oba kroki w Q96. Drugi dopuszcza większy zakres
wejścia niż helper Heading, bo pierwszy może dać wartości ponad 65536.
Publiczne wcześniejsze helpery nie były rozszerzane ani zmieniane.
Dla base<=2^-16 finalnym binary32 po pierwszym kroku jest 1; port zachowuje
ten wynik bez obliczania małej poprawki, której dodanie nie zmieniłoby float32.

run_b5_curve.py wykonuje cały oryginalny 0x006ED026..0x006ED086:
491520 porównań, zero różnic. Obejmuje zero, próbki subnormalne z wynikiem 1,
okolice 1 i 16, mieszaną próbkę szerokiego zakresu i okolice 65536,
obie wartości high i trzy precyzje. Korpus jest skończony.

## Granice

Przypięte raporty research/experiments/*-result.json zawierają hashe źródeł
i binarnych wyników. Plik gry nie jest modyfikowany, SHA-256 sprawdzany
przed i po. Testy dotyczą stabilnych, prawidłowych rekordów w opisanych
wcześniej domenach, bez ogólnych aliasów i przechodzenia po rodzicach.
Q96 jest przybliżeniem transcendentalnym; zgodność końcowego float32 na
skończonych korpusach nie dowodzi wszystkich wejść ani sprzętów. Nadal brak
walidacji meczu, późniejszych wspólnych korekt i pełnej funkcji.
