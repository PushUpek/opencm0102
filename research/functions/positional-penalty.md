# Kara pozycyjna — kandydat do pilotażu

Aktualizacja 2026-10-15: pilotaż rozszerzono na połączone naliczanie kary, opisane w [positional-penalty-combined.md](positional-penalty-combined.md). Poniższe sekcje zachowują opis pierwszego fragmentu skalowania.

EXE SHA-256 `0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86`.
Źródło: MadScientist, Side Arrows, wpis 62832; szczegóły w `../sources.md`.

## Co potwierdzono statycznie

Funkcja 0x006EC010 zapisuje float do pola obiektu +0xED przy 0x006EE007. Jest to rozszerzony znakowo bajt z rekordu wskazanego przez EDI, offset +0x42. Interpretacja jako wszechstronność pochodzi z forum i jest spójna z dalszym zastosowaniem.

Jej caller 0x006EECB0 oblicza pole signed int16 +0x37. Fragment 0x006EF5AF–0x006EF5D4:

1. Wczytuje float +0xED na stos x87.
2. Mnoży przez double 0.0395 (0x0096D738).
3. Odejmuje wynik od double 1.079 (0x0096D730).
4. Mnoży przez signed int16 +0x37.
5. Wywołuje konwersję 0x00945640 i zapisuje dolne 16 bitów wyniku do +0x37.

Konwersja 0x00945640 zapisuje control word x87, ustawia zaokrąglanie w stronę zera, wykonuje FISTP do signed int64 i przywraca control word. To nie jest zaokrąglanie do najbliższej liczby.

Opis matematyczny dla zwykłych wartości:

```
kara = int16(trunc((1.079 - float(wszechstronnosc) * 0.0395) * kara))
```

Dokładna implementacja musi zachować precyzję pośrednią x87 i semantykę konwersji, zwłaszcza na granicach całkowitych. Nie uznajemy prostej wersji f64 w Odin za zgodną bez porównania.

## Pilotaż skalowania — 2026-10-15

Wykonano oryginalne instrukcje skalowania i helper konwersji w programie Windows/x86 przez CrossOver. Entry point gry nie jest wywoływany. Obraz EXE jest mapowany do prywatnej pamięci; zmieniają się dwa absolutne adresy stałych i instrukcja powrotu po fragmencie. Plik gry pozostaje niezmieniony.

Port `src/sim/penalty/penalty.odin` odtwarza trzy operacje x87 przy pomocy dokładnych liczb całkowitych i jawnego zaokrąglania. Obsługuje całkowitą wszechstronność 1..20, wszystkie wartości int16 i precyzję 24/53/64 bitów z zaokrąglaniem nearest-even. Konwersja końcowa obcina w stronę zera i zapisuje dolne 16 bitów, tak jak kod x86.

| Precyzja x87 | Liczba porównań | Różnice Odin–x86 |
| --- | ---: | ---: |
| 24 bity, CW 0x007F | 1310720 | 0 |
| 53 bity, CW 0x027F | 1310720 | 0 |
| 64 bity, CW 0x037F | 1310720 | 0 |

Zwykła formuła f64 odpowiada testowanemu trybowi 53-bitowemu; ma 1396 rozbieżności względem 24 bitów i 67085 względem 64 bitów w tym samym zbiorze. Przykład w 64 bitach: kara -32768, wszechstronność 2 → oryginalne instrukcje -32767, proste f64 -32768. Faktyczny control word podczas meczu nadal nie został przechwycony.

Raport, sumy kontrolne i polecenia: `../experiments/penalty-pilot-result.json`, `../../tools/penalty_oracle/README.md`. Binarny wynik testu jest lokalny i ignorowany w Git. To zgodność izolowanego fragmentu wykonywanego w CrossOver w opisanej domenie, nie wynik pełnego meczu.

## Dlaczego jeszcze nie port całej funkcji

0x006EECB0 ma 1699 instrukcji i wiele zależności od stanu meczu. Dekompilator gubi część wyrażeń x87, pokazując same wywołania `__ftol()`. Wymagana jest praca z asemblerem, a nie kopiowanie pseudokodu. Sygnatury Ghidry również nie są jeszcze wiarygodne.

Kandydatem do pierwszego eksperymentu jest sam fragment skalowania: dwie wartości wejściowe i wynik int16, bez PRNG. Pełną karę można odtwarzać po zweryfikowaniu tego fragmentu.

## Następny eksperyment w działającej grze

- przechwycić wejścia +0x37 i +0xED przy 0x006EF5AF;
- porównać wynik po 0x006EF5D4;
- przypadki: kara zero/ujemna, wszechstronność 1/10/20, okolice granic obcięcia;
- zapisać control word x87 oraz wejściowe bity float;
- użyć przechwyconych danych do rozszerzenia testów portu poza izolowany eksperyment.

Status: skalowanie zgodne z wykonaniem izolowanych instrukcji oryginału; brak śladu pełnej gry.

## Odczyt masek pozycji — dalsza analiza statyczna

0x006C38C0 i 0x006C38F0 przyjmują kontekst meczu w ECX i wskaźnik obiektu zawodnika na stosie. Czytają signed byte numeru zawodnika +0x19; akceptują 0..10. Signed byte +0x27 wybiera stronę (należy jeszcze potwierdzić domenę 0/1 u wywołujących).

- 0x006C38C0 czyta uint16 spod `*(match + 0x8EBC + side*4) + slot*2`.
- 0x006C38F0 czyta uint16 spod `*(match + 0x8EC4 + side*4) + slot*2`.
- Dla indeksu poza 0..10 zerowane są dolne 16 bitów wyniku; górne pozostają zależne od wejściowego EAX. Nie wolno bez weryfikacji sygnatury przyjąć, że cała wartość uint32 jest wtedy zerem.

Caller 0x006EECB0 porównuje obie maski i testuje bity 0x1..0x1000. Pierwsza tabela jest kandydatem na pozycję bazową, druga na pozycję strzałki; znaczenie wymaga potwierdzenia u zapisujących te tabele. Ten krok nie jest jeszcze portem ich pełnej logiki.

## Losowość — dodatkowy punkt zaczepienia

0x0090CFC0 używa tablicy, kursora 0x00DE1F60, końca 0x00DE2798 i dodatku 0x00DE1F5C. Dla zera zwraca zero bez przesuwania kursora; dla zakresu -65535…65535 używa signed IDIV. Duże zakresy mają ścieżkę x87 i rekurencję, której dekompilacja nie pokazuje kompletnie.

0x0090D0A0 inicjalizuje generator; seed=0 pobiera wartość przez 0x00946EBB. Używa też 0x00946A04: stan uint32 pod 0x00AD6C30 jest mnożony przez 0x343FD, zwiększany o 0x269EC3 (modulo 2^32), a wynik to bity 16…30. Nie jest to całość generatora używanego przez grę. Mapowanie tablicy, seedowania i liczby losowań pozostaje otwarte.
