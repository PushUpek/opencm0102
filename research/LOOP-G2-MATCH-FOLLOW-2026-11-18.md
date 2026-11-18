# G2 — kontynuacja nowego meczu, 2026-11-18

**G2 pozostaje otwarta.** Capability137 rozszerza zgodny fragment nowego
`g2-publication-20261118a` ze152 do570 pełnych kroków, clock0→783.
Własny port przechodzi HT w kroku366: status4, clock495, period990.
Starszy17a nadal ma osobne787 kroków. Nie sumujemy różnych spotkań.

## Przyjęte wejście i zakres

Wejście137 różni się od136 wyłącznie numerem capability. Graf rekordów,
kalendarz, kierunek, formacje i historia pochodzą z tego samego zatrzymanego
wejścia nowego meczu. `prepare_match_follow_context.py` sprawdza SHA grafu
136 i zapisuje SHA nowej areny. Nie dostarcza wyników pomocników, wybranych
zawodników, losowań ani końcowej publikacji. Prototyp PUB2 pozostaje w
`build/g2-publication139-development/port/` i nie jest częścią kodu przyjętego.
Oryginał EXE i archiwum31 z pełnym surowym nagraniem pozostają niezmienione.

Nowe ścieżki są włączone dopiero od137; historyczne136 zachowuje swój zakres.
Renderer rozpoznaje także małe `<rf>`, zgodnie z osobną gałęzią oryginału.

## Kontynuacje z oryginału

- Komentarze czytają współrzędne piłki8EA7/8EA8. Kontekst aktora dla2153
  pochodzi z bieżących rekordów graczy, staff, daty, znaczników i surowego
  rejestru historii STR2. Istniejący model219F/21A0 sam wybiera wyjaśnienie.
- 006FAC41 zapisuje rzeczywisty slot fazy8, po czym wraca do dispatchera;
  wariant piłki poza boiskiem pozostaje jawną granicą006FAC77.
- 006CF1FA..20C omija ranking bliskiego centralnego wolnego dla szerokich
  pozycji. Nie wczytujemy wybranego wykonawcy z natywu.
- 006F1C06..54 publikuje21DF/21E0 z obliczonym wykonawcą zaawansowanego
  wolnego; nieznane flagi kierunku zachowują granicę.
- 006C6114..6258 obsługuje styl4 po przerwie: opcje8000/20000 zależą
  od signed coach+E>18, podania800, mentalność4000, ruch400000.
- 007094BC..9504 wybiera210F/1FE4 według rzeczywistej flagi bramkarza.
  007095D0..5EA przy niekarnym i wspieranym argumencie wywołania daje
  bramkarzowi120; poprzedni adapter błędnie dodawał strzelcowi200.
- 006FD7AF..818 wykonuje draw4 tylko poza kolumną4 i wybiera210D/2119
  dla wybicia za linię końcową.
- 006CB173..18E wywołuje0070D430 dla samotnego odbiorcy z komendą1.
  Próg score+17, test łapania, upuszczenie, rozrzut, kara250 i ewentualna
  zmiana atrybutu zachowują oryginalną kolejność RNG. Nieobsługiwane
  kontynuacje `action_result` zachowują swoje granice.
- 007140EB zapisuje198=100 po kierunku oczekującego odbiorcy. Inne
  miejsca już miały ten zapis; brakowało go w tej gałęzi głównej pętli.

## Walidacja i następna różnica

Okno570 jest wycięte na rzeczywistym powrocie569, z końcowym stanem RNG
z surowego nagrania i bez sztucznej areny końcowej. Porównanie wymaga:

- 446585 uporządkowanych wejść RNG i zgodnego końcowego stanu;
- 570 pełnych powrotów, w tym samodzielnie odtworzonego HT;
- 1140 zgodnych próbek kolejki, fizyki oraz wszystkich40×446B zawodników;
- exit0. `full_arena=false`: to nie jest dowód zgodności całej areny.

Raporty `g2-publication-20261118a-coach137-prefix570-window.json` oraz
`g2-publication-20261118a-follow137-prefix570-full-player-comparison.json`
przypinają źródła i wejścia. Nowy wpis core ma osobny ID; stary136/152
oraz17a/787 pozostają w regresji.

Pełny follow pozostaje diagnostyką. Po ENTRY570, na RETURN570,
clock783→784, pojawia się pierwsza różnica energii4D zawodnika18.
W kopii roboczej także zawodnik27 ma inną energię. RNG i kolejka są do
tego miejsca zgodne, lecz nie wolno zaliczyć kroku570 ani FT. Następne
zadanie: zlokalizować kolejność/argumenty aktualizacji energii w tym kroku,
potem kontynuować do rzeczywistej publikacji006D1CC0.

## Osobna kopia robocza po oknie570

Przed utrwaleniem tego wyniku kopia robocza odtworzyła cały nowy mecz:
739 powrotów,575609 RNG,1478 pełnych próbek graczy i kolejki, własne HT/FT
oraz publikację. Pełny stan meczu64KiB jest zgodny po jawnej normalizacji
wskaźników; identyczność normalizacji potwierdzono na wejściu. W arenie1MiB
pozostało7 różniących się bajtów syntetycznej diagnostyki FF818..FF823.
Raport `g2-publication139-private-ft-candidate-2026-11-18.json` przypina
osobne źródła. Ten prototyp nie jest capability137 ani odbiorem G2.
Przyczyną różnicy energii570 był dystans: oryginał czyta pozycję po reakcjach,
które mogą ponownie przesunąć gracza; dotychczasowy adapter używał celu
sprzed tych reakcji. Dalej dodano skargę po zmianie i poprawiono typowanie
club+69 jako wskaźnika stadionu, aby zachować porównanie z fixture+18.

Regresja przyjętej137:559 PASS/7 KNOWN-RED/0 FAIL;9 pakietów PASS.
