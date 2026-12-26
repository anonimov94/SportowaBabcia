# Sportowa Babcia — plan kolejnych sesji

**Część I – Warzywniak po zmroku** · [Projekt gry](docs/GDD.md) · [Oryginalny opis](docs/BRIEF.md)

## Punkt wznowienia

**Następna jest S01.** Pracujemy w repozytorium [anonimov94/SportowaBabcia](https://github.com/anonimov94/SportowaBabcia) na gałęzi `main`. Gra nie ma jeszcze kodu. Pierwsze zadanie to utworzenie projektu Godot w `game/` i uruchomienie sceny 3D, po której można samodzielnie przejść z kamerą za plecami Gieni.

**Pierwszy cel produkcyjny** to przejść „Awanturę o pietruszkę” od otwarcia warzywniaka do pokonania bossa i powrotu do sklepu. Prototyp obejmie jedno osiedle Żelazogrodu. Po drodze powstaną trzy wersje, które można samodzielnie ocenić.

| Kiedy | W co można zagrać |
|---|---|
| Po S01 | Przejście toru, bieg i manewrowanie kamerą między skrzynkami. |
| Po S04 | Walka torebką i laską przeciw trzem różnym przeciwnikom. |
| Po S08 | Pełna misja z dzienną sprzedażą, nocnym starciem, bossem i wznowieniem po porażce. |

S09–S12 doprowadzą tę wersję do odbioru. **Numery określają kolejność prac.** Jeśli zadanie wymaga kolejnej sesji, wracamy do brakującej próby. Kiedy przeszkoda dotyczy tylko jednego urządzenia lub zasobu, zapisujemy zaległy test i realizujemy pozostałe prace.

## Najbliższe cztery sesje

### S01 · Ruch i kamera TPP

1. Założyć projekt Godot 4.7.2 z GDScript. Ustawić akcje klawiatury, myszy i pada. Zapisać w projekcie sposób uruchomienia gry oraz testów.
2. Zbudować prosty tor z chodnikiem, schodkiem, zakrętem przy ścianie, drzwiami i skrzynkami. Użyć tymczasowej bryły o wymiarach bohaterki.
3. Dodać chód, bieg, sprint, hamowanie, obrót względem kamery i kamerę z wykrywaniem przeszkód. Sprawdzić ruch ukośny, zmianę kierunku i cofanie pod ścianę.

**Próba odbiorowa.** Trzy razy z rzędu przejść trasę w obie strony bez utknięcia, przejścia przez przeszkodę ani pokazania wnętrza ściany. Sprawdzić, czy ruch po skosie nie zwiększa prędkości. Wyniki dla klawiatury z myszą i fizycznego pada zapisać osobno.

### S02 · Pierwsze uderzenia

Przygotować szkielet Gieni, animacje ruchu i ataku, mocowania torebki i laski oraz manekin treningowy. Wprowadzić lekki i ciężki atak, krótką kombinację i zmianę broni.

**Próba odbiorowa.** Wykonać po 10 pojedynczych uderzeń każdą bronią. Jeden zamach zadaje obrażenia tylko raz na cel, wyłącznie podczas kontaktu. Z odległości poza zasięgiem torebki można dosięgnąć manekina laską. Sprawdzić też pudło i przejście z biegu do ciosu.

### S03 · Pierwszy pojedynek

Dodać napastnika, zapowiedź jego ataku, blok, unik, parowanie z kontrą, zdrowie, wytrzymałość, ich wskaźniki i ponowienie walki.

**Próba odbiorowa.** Ten sam cios sprawdzić bez obrony, z blokiem, z unikiem i z kontrą wykonaną we właściwym momencie. Porównać zmiany obu wskaźników ze stanem postaci. Wyczerpać wytrzymałość, poczekać na regenerację, przegrać, ponowić i wygrać bez restartu programu.

### S04 · Walka grupowa

Rozwinąć trzy zachowania opisane w [GDD](docs/GDD.md). Dodać nawigację wokół skrzynek, zmianę celu, oskrzydlanie, odwrót i reakcje na trafienia.

**Próba odbiorowa.** Rozegrać trzy starcia z całą trójką. Sprawdzić obejście przeszkody, atak z boku podczas nacisku drugiego wroga, blok lub wycofanie oraz zmianę celu po powaleniu. Skorygować nieczytelne animacje i opóźnienia sterowania przed budową dzielnicy.

## Od osiedla do gotowego prototypu

| Sesja | Rezultat | Warunek przejścia dalej |
|---|---|---|
| S05 | Osiedle z warzywniakiem, ukrytą salą treningową, podwórkiem, garażami i parkingiem | Przejść ze sklepu do piwnicy, poćwiczyć na manekinie, wrócić i wyjść tyłem na parking. Wrócić do sklepu bez utknięcia i utraty sterowania. |
| S06 | Dzienna sprzedaż, wskazówka klienta, zmrok i zapis | Sprzedać pietruszkę. Sprawdzić stan skrzynki i utarg. Zamknąć grę i wczytać zapis. Towar, pieniądze, informacja o trasie i pora dnia muszą się zgadzać. |
| S07 | „Awantura o pietruszkę” od wizyty gangu do parkingu | Odmówić haraczu, zamknąć sklep, zmienić strój w piwnicy i wyjść tyłem. Sprawdzić zwykłą trasę i skrót od klienta. Wczytanie po zmianie stroju nie powtarza wymuszenia. |
| S08 | Boss, powrót i rozliczenie misji | Na parkingu uniknąć szarży Janusza Betona, wykorzystać odsłonięcie i wygrać. Sprawdzić też porażkę i wznowienie. Powrót do sklepu kończy zadanie, a ponowne wczytanie nie powiela nagrody. |
| S09 | Docelowa Gienia, animacje, szyldy i nocne oświetlenie | Nagrać lub obejrzeć w grze chód, sprint, przebranie, obie bronie, unik i powalenie. Sprawdzić sylwetkę według logo, kontakt stóp z podłożem, uchwyt broni i czytelność ataku na mokrym asfalcie. |
| S10 | Menu z logo, pauza, ustawienia i poziomy trudności | Uruchomić nową grę i kontynuację. Zmienić grafikę, czułość i trudność. Po restarcie sprawdzić zachowanie wartości i ich faktyczny wpływ. Sprawdzić czytelność menu i wskaźników w 16:9 oraz 21:9. |
| S11 | Dźwięki i oryginalna muzyka | Odsłuchać przejścia sklep → ulica → walka → boss → sklep. Sprawdzić różne odgłosy obu broni, osobne wyciszanie muzyki i efektów oraz wykaz źródeł i licencji. |
| S12 | Odbiór wersji dla systemów Linux i Windows | Uruchomić oba eksporty na odpowiednich systemach. Na każdym przejść misję od nowej gry oraz z zapisu po porażce. Powtórzyć walkę i obsługę menu na padzie oraz klawiaturze z myszą. Sprawdzić poniższą listę i zapisać wyniki wydajności. |

## Odbiór prototypu

Numeracja odpowiada rozdziałowi 13 [opisu](docs/BRIEF.md). Zaznaczenie wymaga udanej próby w grze i wpisu w dzienniku. Po wykryciu regresji ponownie otwieramy odpowiedni punkt.

- [ ] 01. Menu główne z dostarczonym logotypem — S10
- [ ] 02. Model i animacje Sportowej Babci — S02, S09
- [ ] 03. Jedna grywalna dzielnica — S05, S09
- [ ] 04. Dostępne wnętrze warzywniaka — S05
- [ ] 05. Tajna piwnica z działającym treningiem — S05
- [ ] 06. Sterowanie postacią i kamerą — S01
- [ ] 07. Walka torebką i laską — S02–S04
- [ ] 08. Trzy typy przeciwników — S04
- [ ] 09. Walka z bossem — S08
- [ ] 10. Ukończona misja „Awantura o pietruszkę” — S06–S08
- [ ] 11. Wskaźniki zdrowia i wytrzymałości — S03
- [ ] 12. Efekty dźwiękowe i oryginalna muzyka — S11
- [ ] 13. Działające ustawienia — S10–S11
- [ ] 14. Zapis i odczyt po zamknięciu programu — S06–S08

**Wydajność i stabilność.** Od S04 powtarzać tę samą minutową próbę walki z trzema wrogami. Od S09 mierzyć też nocny parking. Zapisywać sprzęt, system, wersję gry, rozdzielczość, ustawienia, średnie FPS i 95. percentyl czasu klatki. Cel to 60 FPS na opisanym sprzęcie docelowym, czyli ok. 16,7 ms na klatkę. Przy odbiorze wykonać dodatkowo 30 minut gry z kilkoma powrotami do menu, zapisami i ponowieniami. Każda awaria, utrata postępu lub blokada misji wymaga poprawki i powtórzenia próby.

## Dziennik sesji

**S00 · Planowanie.** Sprawdzono pliki robocze, opis i wersje narzędzi poleceniami `godot --version` i `blender --version`. Dostępne są Godot 4.7.2 i Blender 4.3.2 na Linux x86-64. Brak wcześniejszego projektu i repozytorium Git. Nie uruchamiano gry. Wynik odbioru wynosi **0/14**.

**Do sprawdzenia w odpowiednich sesjach.** W rozmowie widać logo, w plikach roboczych jest tylko załącznik tekstowy. Przed S10 sprawdzić dostęp do oryginalnej grafiki. W obecnym środowisku nie wykryto pada, urządzenia GPU w `/dev/dri` ani szablonów eksportu. Testy sprzętowe i uruchomienie na Windows pozostają otwarte. Pierwszy krok S01 to utworzenie `game/project.godot` i sceny toru.

**S00 · Repozytorium.** Przygotowano pierwszy zestaw dokumentów na gałęzi `main` w pustym repozytorium. Sprawdzono cztery pliki, odnośniki między nimi oraz kompletność 12 etapów i 14 kryteriów. Po pobraniu dokumenty można wyświetlić poleceniem `git ls-files`. Odbiór gry pozostaje na poziomie **0/14**. Następny krok to utworzenie `game/project.godot`.

Kolejne wpisy dopisujemy w formacie **sesja · zmiany · jak uruchomić i odtworzyć próbę · wynik · problemy · następny krok**. Przy każdej zmianie etapu aktualizujemy też punkt wznowienia na górze.
