# Dlaczego porównanie pełnego meczu pozostaje otwarte

Przegląd 2026-10-24, w ramach zleconego punktu5.

Warunek odbioru w PLAN.md i STAGE-5-TODO.md/M10 to co najmniej dwa pełne
mecze porównane na poziomie uporządkowanych zdarzeń, zmian stanu i PRNG.
Wymaga to jednego uruchamialnego silnika obejmującego inicjalizację, kolejne
kroki i końcowe skutki. Obecne korpusy testują ograniczone funkcje i ścieżki.

Przykłady granic widocznych bezpośrednio w implementacji:

- `src/sim/geometry/decision_execution_prefix.odin` jawnie kończy akcję
  wewnątrz0070ED1F. Dalsza część akcji i source+198=10 pozostają poza tą granicą.
- `src/sim/geometry/decision_normal_continuation.odin` implementuje osobny
  odcinek00711A87..00711B1A. Sam ten fragment nie stanowi pełnego dispatchera.
- `research/functions/decision-distance-live-20261021.md` opisuje32 wywołania
  i853 RNG, a także brak aktywnych nowych korekt w tym pomiarze. To nie jest
  ślad pełnego spotkania.
- M1–M10 wSTAGE-5-TODO.md nadal zawierają otwarte warunki dotyczące tworzenia
  stanu, pętli, wykonania akcji, przepisów, zakończenia i pełnej integracji.

Następny odbiór dla tej osi pracy: rozszerzać ciągły port wykonania akcji
od obecnej granicy, wraz z odczytami/zapisami i PRNG, a potem rejestrować oraz
odtwarzać ten sam odcinek live. Dopiero integracja całego przebiegu pozwoli
wykonać punkt5 jako test końcowy. Liczba fixture wiadomości i alokatora tego
warunku nie zastępuje.
