# Sportowa Babcia — plan kolejnych sesji

**Część I – Warzywniak po zmroku** · [Projekt gry](docs/GDD.md) · [Oryginalny opis](docs/BRIEF.md)

## Punkt wznowienia

**Pierwsza misja, drugi dzień, sobota na bazarze z trzema drogami i cały Album Gieni są grywalne.** Uruchom `godot --path game` i wybierz „Nowa gra”. Kto ma już dwa klucze, otwiera album z podsumowania przyciskiem „Otwórz album Gieni”. Sterowanie i testy opisuje [README](README.md). Wynik odbioru to **12/14**.

**Bazar** zaczyna się po kwicie przyciskiem „Następny dzień”. Rano zamówienie pana Czesława, wieczorem brama, luka za patrolem albo tory, potem walka z siostrami. Miejsce jest w `game/world/market.gd` (plac w `bazaar.gd`), przebieg w `game/main/market.gd`, pociąg i skrzynka w `train.gd` i `crate.gd`.

**Album** to cztery poziomy: wyścig 1971, działki, kolejka 1981 i dyskoteka. Do tego dochodzą respekt z rangami, zarobki, chodzik z arsenałem i cztery nowe bronie. Zasady i liczby są w [planie kampanii](docs/KAMPANIA.md), teksty w `game/main/story.gd`, a każdy poziom ma parę plików: miejsce w `game/world/` i przebieg w `game/main/`.

**Gotowy plik dla Windows i wersja w przeglądarce** powstają poleceniami z rozdziału „Eksport” w [README](README.md) i przechodzą wszystko, od nowej gry do ostatniej karty. **Publiczny adres:** [anonimov94.github.io/SportowaBabcia](https://anonimov94.github.io/SportowaBabcia/). Jest tam wersja sprzed S15, bez bazaru i albumu. Stronę odświeża `tools/publish_web.py`, po zgodzie autora. Szablony 4.7.2 są zainstalowane na komputerze użytkownika.

**Następny krok: S17 z [planu kampanii](docs/KAMPANIA.md), finał bazaru w budce kasjerki.** Zacznij od testu, w którym Gienia po zdobyciu dwóch kluczy podchodzi do budki, wymienia kopię faktury na oryginał, a po dwukrotnym wczytaniu rano ma jedno rozliczenie i jeden kwit. Gotowe polecenie do wklejenia na początku sesji jest w [docs/PROMPT.md](docs/PROMPT.md).

**Otwarte sprawy.** Potrzebne są opinia autora o bazarze, walce z siostrami i czterech poziomach albumu, fizyczny pad (06) i odsłuch (12). Z S12 pozostał eksport dla Linuksa na prawdziwym Linuksie i półgodzinna gra człowieka.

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

## Po odbiorze prototypu

[Plan kampanii S13–S37](docs/KAMPANIA.md) zawiera propozycje kolejnych grywalnych etapów i prób. Nie zmienia kryteriów odbioru pierwszej misji.

| Sesje | Cel |
|---|---|
| S13–S14 | Gotowe: chwyt, rzut i wpływ dziennej sprzedaży na wieczorne wyposażenie na znanym parkingu. |
| S15–S17 | „Dwie w cenie jednej” na bazarze. Walka z Siostrami Promocja i trzy drogi na plac są gotowe, następny jest finał w budce kasjerki. |
| A1–A5 | Gotowe: Album Gieni. Respekt, chodzik z arsenałem, wyścig 1971, działki, kolejka 1981 i dyskoteka. |
| S18–S20 | Druga droga przez działki: dostawa słoików i skrót przez furtkę. Starcie z królem jest gotowe. |
| S21–S24 | Zaplecze imprezy: magazyn, deszcz i nagranie. Walka z DJ-em Sebixem jest gotowa. |
| S25–S37 | Stare miasto, sanatorium, dworzec i przetwórnia. Osobisty wątek Gieni, Zenona i Barona oraz pomoc sąsiadów w finale. |

## Odbiór prototypu

Numeracja odpowiada rozdziałowi 13 [opisu](docs/BRIEF.md). Zaznaczenie wymaga udanej próby w grze i wpisu w dzienniku. Po wykryciu regresji ponownie otwieramy odpowiedni punkt.

- [x] 01. Menu główne z dostarczonym logotypem — S10
- [x] 02. Model i animacje Sportowej Babci — S02, S09
- [x] 03. Jedna grywalna dzielnica — S05. Sklep, piwnica, podwórko, garaże i parking przechodzone w teście misji. Oprawa nocna powstała w S09.
- [x] 04. Dostępne wnętrze warzywniaka — S05
- [x] 05. Tajna piwnica z działającym treningiem — S05
- [ ] 06. Sterowanie postacią i kamerą — S01. Automatyczna trasa 3/3 i walka z symulowanego pada. Autor ocenił grę dobrze. Pozostał fizyczny pad.
- [x] 07. Walka torebką i laską — S02–S04. Testy przechodzą, autor zagrał oba dni i ocenił: „Gra się dobrze”.
- [x] 08. Trzy typy przeciwników — S04
- [x] 09. Walka z bossem — S08
- [x] 10. Ukończona misja „Awantura o pietruszkę” — S06–S08
- [x] 11. Wskaźniki zdrowia i wytrzymałości — S03
- [ ] 12. Efekty dźwiękowe i oryginalna muzyka — S11. Nagrania są w grze, pozostał odsłuch.
- [x] 13. Działające ustawienia — S10–S11
- [x] 14. Zapis i odczyt po zamknięciu programu — S06–S08

**Wydajność i stabilność.** Od S04 powtarzać tę samą minutową próbę walki z trzema wrogami. Od S09 mierzyć też nocny parking. Zapisywać sprzęt, system, wersję gry, rozdzielczość, ustawienia, średnie FPS i 95. percentyl czasu klatki. Cel to 60 FPS na opisanym sprzęcie docelowym, czyli ok. 16,7 ms na klatkę. Przy odbiorze wykonać dodatkowo 30 minut gry z kilkoma powrotami do menu, zapisami i ponowieniami. Każda awaria, utrata postępu lub blokada misji wymaga poprawki i powtórzenia próby.

## Dziennik sesji

**S00 · Planowanie.** Sprawdzono pliki robocze, opis i wersje narzędzi poleceniami `godot --version` i `blender --version`. Dostępne są Godot 4.7.2 i Blender 4.3.2 na Linux x86-64. Brak wcześniejszego projektu i repozytorium Git. Nie uruchamiano gry. Wynik odbioru wynosi **0/14**.

**Do sprawdzenia w odpowiednich sesjach.** W rozmowie widać logo, w plikach roboczych jest tylko załącznik tekstowy. Przed S10 sprawdzić dostęp do oryginalnej grafiki. W obecnym środowisku nie wykryto pada, urządzenia GPU w `/dev/dri` ani szablonów eksportu. Testy sprzętowe i uruchomienie na Windows pozostają otwarte. Pierwszy krok S01 to utworzenie `game/project.godot` i sceny toru.

**S00 · Repozytorium.** Przygotowano pierwszy zestaw dokumentów na gałęzi `main` w pustym repozytorium. Sprawdzono cztery pliki, odnośniki między nimi oraz kompletność 12 etapów i 14 kryteriów. Po pobraniu dokumenty można wyświetlić poleceniem `git ls-files`. Odbiór gry pozostaje na poziomie **0/14**. Następny krok to utworzenie `game/project.godot`.

**S01 · Ruch i kamera TPP.** Powstał projekt Godot 4.7.2 w `game/`. Na torze są chodnik, schodek 18 cm, skrzynki, zakręt i otwarte drzwi bramy. Robocza Gienia ma animację proceduralną. Kamera sprawdza miejsce za plecami za pomocą przesuwanej kuli. Po trzecim powrocie do żółtego okręgu zatrzymuje się stoper. Sterowanie, trasa i eksporty są opisane w [README](README.md).

- **Logika.** Z katalogu repozytorium uruchom `godot --headless --path game --fixed-fps 60 --script res://tests/locomotion_test.gd`. Wynik OK. Bieg prosto i po skosie osiągnął 3,6 m/s, chód 1,7 m/s, sprint 6 m/s. Przeszły też zwrot, hamowanie, stopień w obie strony i blokady przy skrzynce i pod niskim sufitem.
- **Klawiatura i mysz.** Polecenie `godot --headless --path game --fixed-fps 60 --script res://tests/course_test.gd` zakończyło się wynikiem 3/3. Test wysyłał zdarzenia klawiszy i ruch myszy. W drugim przebiegu użył sprintu, w trzecim obszedł skrzynki z lewej. Przez 3027 klatek fizyki sprawdzał drogę między postacią a kamerą oraz wolne miejsce przy obiektywie. Sprawdził też cofanie pod ścianę, powrót kamery, limity pochylenia i pauzę.
- **Pad.** Symulowane osie lewej i prawej gałki oraz RT przeszły test ruchu, obrotu i sprintu. Brak fizycznego kontrolera. Do oceny pozostają m.in. martwe strefy i wygoda sterowania.
- **Obraz i uruchomienie.** Powtórzono test sceny w X11 i obejrzano klatki z trasy w 1280 × 720, w tym przejście przez bramę i widok przy ścianie. Uruchomiono eksport Linux x86-64 w 1050 × 450 oraz Web w Chromium. Sprawdzono reakcję na ruch, kamerę, pauzę i restart. Usunięto nieczytelne znaki strzałek w podpowiedzi Web. Przy ścianie kamera może na chwilę ukryć model. Renderowanie programowe jest wolne, szczególnie w WebGL. Nie zmierzono wydajności na sprzęcie docelowym. Eksport Windows x86-64 powstał bez błędów, lecz nie był uruchamiany na Windows. Brak dźwięku na tym etapie.
- **Odbiór i następny krok.** Punkt 06 pozostaje otwarty. Model zastępczy nie spełnia punktu 02. Wynik **0/14**. Następny krok S02 to pierwsze uderzenie torebką w manekina z kontrolą pojedynczego trafienia.

**Planowanie po S01 · Kampania.** Rozpisano w [planie kampanii](docs/KAMPANIA.md) etapy S13–S24, trzy nowe sprawy i cztery dalsze tropy. To propozycje do realizacji po odbiorze prototypu. Sprawdzono numerację etapów, odnośniki i oba testy z sekcji „Testy” w [README](README.md). Wyniki dla dotychczasowej gry to poprawny test ruchu i trasa 3/3. Bez zmian w kodzie i bez nowych prób sprzętowych. Odbiór pozostaje na poziomie **0/14**. Następna praca to S02, czyli pierwsze trafienie torebką w manekina.

**S02–S08, S10, S11 · Cała pierwsza misja.** Praca na Windows 11 z Godot 4.7.2, Ryzen 7 5800X3D i RTX 5060 Ti. Powstały walka, trzej przeciwnicy, Janusz Beton, sklep, piwnica, nocne podwórko z parkingiem, rozmowy, zapis, menu, ustawienia i dźwięk. Tor z S01 jest dostępny z menu. Chód przeniesiono ze spacji na **C**, bo spacja to teraz unik.

- **Logika.** Wszystkie testy z tabeli w [README](README.md) zakończyły się kodem 0. Każdy cios trafia cel raz na zamach, po 10 prób każdą bronią. Ten sam cios sprawdzono bez obrony, z blokiem, unikiem i kontrą.
- **Walka automatu.** Testy grupy i bossa przeszły dla ziaren 73, 1, 2, 3 i 4. W 15 pojedynkach z bossem automat wygrał 14, w 19–31 s, i kończył ze zdrowiem 8–72. Poziom trudności dla człowieka nie był oceniany.
- **Misja.** `mission_test` przeszedł od menu do rozliczenia przez bramę (88 s) i przez garaże (85 s). Obejmuje odczyty w trakcie, porażkę z ponowieniem i jednorazową nagrodę. Zdrowie Gieni jest w nim uzupełniane, więc uczciwe zwycięstwa sprawdzają tylko testy grupy i bossa.
- **Zapis i ustawienia.** `restart_test` w dwóch osobnych procesach potwierdził towar, pieniądze, wskazówkę, porę dnia oraz działanie trudności, grafiki, czułości i wyciszenia muzyki.
- **Obraz.** Obejrzano zrzuty wszystkich scen w 1280 × 720 i większości w 2560 × 1080. Poprawiono kamerę w sklepie, nakładanie się rozmowy na wskaźniki i szyld wiszący bez tablicy.
- **Płynność.** Nocna walka z trzema wrogami, 2560 × 1061, grafika wysoka, bez synchronizacji pionowej, 20 s: średnio 655 FPS, 95. percentyl 1,92 ms, jedna klatka 203 ms. W powtórce (1920 × 1061, 9 s) najdłuższa klatka trwała 6,9 ms. To szybki komputer, a pełna minuta próby i słabszy sprzęt czekają na pomiar.
- **Muzyka po uwadze użytkownika.** Pierwsza wersja była za głośna i się nie spodobała. Pomiar potwierdził, że grała prawie tak głośno jak ciosy. Napisano nowe, spokojne utwory i ściszono je o ok. 18 dB. Test pilnuje, żeby domyślnie były co najmniej 15 dB cichsze od ciosu. Nowej wersji nikt jeszcze nie odsłuchał.
- **Nie sprawdzono.** Ręcznego przejścia misji, fizycznego pada, odsłuchu, eksportów po dodaniu misji i 30 minut ciągłej gry. Przy zamykaniu testów silnik zgłasza pojedyncze niezwolnione obiekty, głównie od grającego dźwięku.
- **Odbiór i następny krok.** Wynik **9/14**. Następny krok to ręczne przejście misji na klawiaturze z myszą.

**Pierwsze przejście bez automatu.** Grę uruchomiono w oknie poleceniem `godot --path game --maximized`. Zapis `user://zapis.json` pokazuje ukończoną misję na trudności „Osiedlowa”: 148 s gry, 72 celne ciosy, 0 kontr, 3 upadki, droga bez wskazówki od klientki. W kasie są 103 zł, więc nagroda wpłynęła raz. Program zamknął się kodem 0, bez błędów w dzienniku. Nie zapisano, czy użyto klawiatury, czy pada. Bez opinii gracza punkty 06, 07 i 12 pozostają otwarte, a wynik to **9/14**. Kod gry się nie zmienił. Następny krok to uwagi gracza i sprawdzenie, czy okno kontry (0,2 s) jest dość długie i czytelne.

**S10 · Logotyp w menu.** Użytkownik dostarczył plik WebP 1752 × 897 z przezroczystym tłem. Leży bez zmian w `game/ui/logo.webp` i zastąpił tytuł z liter w menu oraz otwiera README. Próba: `godot --headless --path game --script res://tests/menu_test.gd`. Test najpierw nie przeszedł bez logo, a po zmianie potwierdził, że logo zachowuje proporcje, mieści się w oknie i nie zasłania przycisków w 1280 × 720, 2560 × 1080, 1024 × 768 i 1050 × 450. Obejrzano menu w 16:9 i 21:9. Pozostałe testy z README przeszły. Punkt 01 jest zaliczony, wynik to **10/14**. Logotyp jest też wzorem dla modelu w S09: chusta w kwiaty, okulary „kocie oczy”, rozpięta bluza na białej koszulce i trampki w paski. Następny krok to kontra i uwagi gracza o walce.

**S04 · Czytelna kontra.** W pierwszym przejściu nie udała się żadna kontra. Test udający człowieka pokazał powód: wykrzyknik zapalał się 0,34–0,95 s przed ciosem, a parowanie działało tylko w ostatnich 0,2 s. Przy refleksie 0,18 i 0,25 s nie dało się skontrować Napastnika, Ochroniarza ani Janusza, bo garda szła w górę za wcześnie.

- **Zmiany.** Błysk pięści i krótki dzwonek 0,4 s przed trafieniem. Okno kontry 0,36 / 0,28 / 0,2 s zależnie od trudności. Garda przerywa własny zamach i odwraca Gienię do atakującego. Napis „Za wcześnie”, strzałki do ciosów spoza kadru i podpowiedź, kiedy oddać. W piwnicy manekin oddaje ciosy, dopóki Gienia nie zaliczy trzech kontr. Druga pięść Napastnika i cios Biegacza trwają 0,42 s, wcześniej 0,34 i 0,36 s.
- **Próba.** `godot --headless --path game --fixed-fps 60 --script res://tests/counter_test.gd`. Kontra udaje się 72/72 razy przy refleksie 0,16, 0,25 i 0,36 s, a klepanie gardy na ślepo paruje najwyżej 40% ciosów. Dopisek `-- 73 threat` sprawdza reakcję na sam wykrzyknik.
- **Boss.** Pięć ziaren po trzy pojedynki. Automat z kontrami wygrał 15/15 w 14–26 s ze zdrowiem 76–100. Automat z samą gardą wygrał 12/15. Wcześniej wygrywał 14/15, bo spóźniona garda czasem parowała przypadkiem.
- **Testy.** Błąd skryptu w zagnieżdżonej próbie kończył się kodem 0. Teraz każdy błąd skryptu oblewa test. Wszystkie testy z README przeszły. Obejrzano zrzuty zapowiedzi, błysku, kontry i treningu w 1280 × 720.
- **Nie sprawdzono.** Wyczucia kontry przez człowieka, głośności dzwonka na słuch i fizycznego pada. Wynik pozostaje **10/14**. Następny krok to model Gieni.

**S09 · Gienia według logo i nocny parking.** Model powstał od nowa w kodzie, bez cudzych plików.

- **Postacie.** Gienia ma chustę w kwiaty z powiewającymi końcami, kocie okulary z błyskawicą, rozpiętą bluzę na białej koszulce, podwinięte rękawy, trampki i torebkę z ramką. Każdy z ludzi Kartelu dostał własną twarz i nakrycie głowy. Cios wychodzi z wykroku, a stopy zostają na ziemi. W menu Gienia stoi w pozie z logo.
- **Noc.** Neony z ramką i poświatą, burak Kartelu nad wyjazdem, stożki światła pod latarniami, gwiazdy oraz odbicia w kałużach i na asfalcie. Jeden szyld lekko przygasa, najwyżej trzy razy na sekundę.
- **Próba.** `figure_test.gd` i `night_test.gd`, polecenia w README. Test nocy znalazł obiekty z 9–11 lampami, a silnik rysuje najwyżej osiem, więc część światła przepadała. Podzielono je na mniejsze siatki. Celowe zepsucie migania i odbić oblewa test.
- **Obejrzano.** Chód, sprint, oba stroje, obie bronie, unik i powalenie w podglądzie postaci (`figures.gd`). Walkę, błysk pięści, kontrę, szarżę, sklep i piwnicę na zrzutach z gry w 1280 × 720, podwórko i bossa także w 2560 × 1080.
- **Płynność.** Nocna walka z trzema wrogami, Windows 11, Ryzen 7 5800X3D, RTX 5060 Ti, grafika wysoka: średnio 574 FPS i 2,09 ms w 95. percentylu w 2560 × 1061. Przed zmianą światła było 635 FPS.
- **Testy.** Wszystkie testy z README przeszły. Punkt 02 jest zaliczony, wynik to **11/14**.
- **Nie sprawdzono.** Opinii gracza o wyglądzie, słabszego sprzętu i fizycznego pada. Następny krok to eksport dla Windows.

**S12 · Automatyczna próba stabilności.** `soak_test.gd` gra pół godziny czasu gry: całe misje obiema drogami, losowe klawisze w każdym z siedmiu etapów oraz powroty do menu i kontynuacje.

- **Próba.** `godot --headless --path game --fixed-fps 60 --script res://tests/soak_test.gd -- 73 30`. Ziarna 73 i 5 przeszły. Liczba obiektów i pamięć nie rosną, a celowo dodany wyciek oblewa test.
- **Otwarte.** To nie zastępuje 30 minut gry z człowiekiem ani prób z gotowego pliku. Wynik **11/14**.

**S13 · Chwyt i rzut.** Po kontrze klawisz E (na padzie A) podnosi odsłoniętego wroga. Po 0,6 s Gienia rzuca nim tam, dokąd gracz ją obrócił, z lekką pomocą w stronę kompana lub kartonów. Na parkingu stoją cztery sterty pustych kartonów. Podpowiedź „Rzuć: E” świeci tylko wtedy, gdy chwyt jest możliwy.

- **Próba.** `godot --headless --path game --fixed-fps 60 --script res://tests/throw_test.gd`. Pięć rzutów przy ścianie: obrażenia dokładnie raz. Pięć chwytów przerwanych ciosem drugiego wroga: zero obrażeń od rzutu, obie postacie wracają do walki. Do tego trzy bójki z trzema wrogami i 40 rzutów z losowych miejsc na prawdziwym parkingu. Sześć ziaren, łącznie 240 rzutów, nikt nie utknął.
- **Czy test umie zawieść.** Oblewają go trzy podłożone błędy: chwyt, który nie puszcza, podwójne obrażenia i lądowanie w ścianie.
- **Obejrzano.** Podpowiedź, uniesienie, lot, rozsypane kartony i wstawanie na zrzutach z gry w 1280 × 720. Trzymany wróg wisiał za wysoko nad dłońmi, więc go obniżono.
- **Płynność.** Nocna walka w 1280 × 720 na RTX 5060 Ti: średnio ok. 540 FPS, 95. percentyl 2,25 ms. Przed dodaniem kartonów było 579 FPS.
- **Testy.** Wszystkie testy z README przeszły, razem z próbą stabilności.
- **Nie sprawdzono.** Wyczucia rzutu przez człowieka, odgłosu kartonów na słuch i fizycznego pada. Wynik pozostaje **11/14**. Następny krok to S14.

**S14 · Zamówienie, cena i pierwsze ulepszenie.** Po podsumowaniu pierwszej sprawy przycisk „Następny dzień” zaczyna próbny wieczór „Dwie w cenie jednej”.

- **Zmiany.** Szewc Mietek z własnym modelem, wybór ceny, worki ziemniaków, zeszyt pod ladą z ofertą i zwrotem, próbna krata w piwnicy. Nocą patrol z latarką, który słucha i patrzy, krąg zasięgu kroków, krata przy śmietnikach z zaułkiem i kwit na budce. Po jego zdjęciu gra wraca do sklepu z podsumowaniem.
- **Próba.** `godot --headless --path game --fixed-fps 60 --script res://tests/evening_test.gd`. Trzy warianty z zapisu z pustą kasą kończą sprzedaż z 20, 20 i 30 zł, zawsze o jedną partię mniej i tak samo po restarcie. Z filcem cichy chód mija patrol bez alarmu, a sprint go wywołuje. Bez filcu patrol słyszy kroki na tej samej trasie. Okucie otwiera kratę. Bez ulepszenia zostaje brama. Pięć ziaren przeszło.
- **Czy test umie zawieść.** Oblewają go dwa podłożone błędy: patrol głuchy na zwykłe kroki i zakup bez zapisu.
- **Zapis.** Stary zapis bez nowych pól wczytuje się z czterema partiami ziemniaków, sprawdza to `state_test`.
- **Obejrzano.** Sklep, rozmowę, zeszyt, próbną kratę, patrol, zaułek i budkę w 1280 × 720, wieczór i zeszyt także w 2560 × 1080. Poprawiono czapkę szewca, zbyt bladą smugę latarki, ciemną kratę i szyldy widoczne od tyłu w odbiciu lustrzanym.
- **Płynność.** Pomiar dotyczy nocnej walki z pierwszej sprawy na RTX 5060 Ti: średnio 532 FPS w 2560 × 1061, 95. percentyl 2,27 ms.
- **Testy.** Wszystkie testy z README przeszły, razem z półgodzinną próbą stabilności na dwóch ziarnach, która obejmuje nowe etapy.
- **Nie sprawdzono.** Czy patrol i ceny są ciekawe dla gracza, fizycznego pada i odsłuchu. Wynik odbioru pierwszej misji pozostaje **11/14**. Następny krok to eksport dla Windows.

**S12 · Gotowy plik dla Windows.** `build/windows/SportowaBabcia.exe`, 113 MB, bez instalacji i bez Godota.

- **Zmiany.** Ikona z logo (`game/ui/ikona.png`), nazwa gry we właściwościach pliku i `tools/play_export.py`, który przechodzi grę w gotowym pliku. Szablony eksportu pobrano z wydania Godot 4.7.2 na GitHubie, suma SHA-512 zgodna z oficjalną listą.
- **Próba.** `python tools/play_export.py build/windows/SportowaBabcia.exe`. Pierwszy dzień obiema drogami kończy się z 103 zł. Po zamknięciu programu drugi proces wczytuje ten zapis i kończy drugi dzień z 123 zł bez alarmu. Trzy warianty wieczoru przechodzą także w tym pliku. Windows 11, RTX 5060 Ti, okno 1280 × 720.
- **Jak działa.** Wersja wydana nie przyjmuje skryptów z wiersza poleceń i nie zawiera testów. Narzędzie kopiuje plik do katalogu tymczasowego i dokłada obok `override.cfg` z automatem. Plik gry pozostaje bez zmian, a zapisy gracza są nietknięte.
- **Czy próba umie zawieść.** Osobno zbudowana gra z patrolem, który słyszy filc, została odrzucona.
- **Problemy.** Pierwsza próba drugiego dnia zamknęła program błędem pamięci. Powodem był automat, który pytał o mapę postaci spoza świata gry. Porównanie z poprawką i bez niej to potwierdziło, gra nie wymagała zmian. Podsumowanie drugiego wieczoru liczy ciosy i upadki z obu dni łącznie, warto je rozdzielić przy S15.
- **Czysty start.** Sam plik bez dodatków i bez zapisu uruchamia się i zamyka z kodem 0.
- **Testy.** Wszystkie krótkie testy z README przeszły po zmianie ustawień projektu. Półgodzinnej próby nie powtarzano, bo kod gry się nie zmienił.
- **Nie sprawdzono.** Innego komputera, dźwięku w gotowym pliku, fizycznego pada, eksportów Linux i Web. Plik nie ma podpisu cyfrowego, więc Windows może ostrzec przy pierwszym uruchomieniu na innym komputerze. Wynik pozostaje **11/14**. Następny krok to S15.

**Planowanie po S14 · Broń, umiejętności i reszta kampanii.** Na prośbę użytkownika pomysły powstały w rozmowie z ChatGPT, w sześciu rundach pytań i krytyki.

- **Zmiany.** W [planie kampanii](docs/KAMPANIA.md) są teraz: liczby i szkic bazaru, atak po ataku duet sióstr, sześć broni, cztery umiejętności na wspólny Rozmach, osobisty wątek „Ostatni wspólny garnek”, etapy S25–S37 i lista odrzuconych pomysłów.
- **Poprawiono względem rozmowy.** Imiona kolidujące z Haliną i Mietkiem, kwoty dopasowane do kasy z gry, patrol pilnujący przejścia zamiast ściany, dowód na Komornika dostępny dla każdego gracza i dopasowanie broni do bossów, których gracz spotyka dopiero po jej zdobyciu.
- **Zmiana kolejności.** Walka z siostrami wchodzi w S15, trzy drogi w S16. Walka z duetem jest większą niewiadomą, a drogi powtarzają sprawdzony parking.
- **Próba.** To sam plan, kod gry się nie zmienił. Sprawdzono numerację etapów, odnośniki, szerokość szkicu i zapowiedzi ataków dłuższe niż 0,4 s z `tell.gd`.
- **Nie sprawdzono.** Żadnego z tych pomysłów w grze. Następny krok to S15.

**S12 · Wersja w przeglądarce.** Cała gra działa w Chrome, z zapisem po ponownym otwarciu.

- **Zmiany.** Własna strona startowa po polsku z paskiem pobierania (`game/web/strona.html`). Utrata myszy w przeglądarce włącza pauzę, a gdy przeglądarka nie odda myszy, gra prosi o kliknięcie. W pliku dla Windows gra działa jak dotąd.
- **Pierwsze uruchomienie.** Skrócone z 18 do 7 s, następne trwają 2 s. Silnik przygotowywał każdy materiał także dla reflektorów, lamp powierzchniowych i map światła, których gra nie używa. Strona wycina je przełącznikami silnika. **Kto doda `SpotLight3D`, `AreaLight3D` albo `LightmapGI`, musi usunąć odpowiedni przełącznik ze strony.** Automat pilnuje tego w każdym miejscu, w którym robi zrzut.
- **Próba.** `python tools/play_web.py ŚCIEŻKA_DO_GODOTA KATALOG`. Pierwszy dzień obiema drogami kończy się z 103 zł. Chrome zamknięty i otwarty ponownie wczytuje zapis i kończy drugi dzień z 123 zł bez alarmu. Trzy warianty wieczoru i próba myszy przechodzą. Windows 11, RTX 5060 Ti, 1280 × 720.
- **Czy próba umie zawieść.** Próba myszy oblała przed poprawką, bo gra po Esc biegła dalej bez pauzy. Oblewa ją też reflektor podłożony w sklepie.
- **Obejrzano.** Stronę startową, menu, sklep, piwnicę, parking, patrol z kręgiem kroków, pauzę i podpowiedź o kliknięciu.
- **Plik dla Windows.** Zbudowany ponownie po zmianie kodu. `play_export.py` przeszedł oba dni i trzy warianty. Przeszły też wszystkie testy z README razem z półgodzinną próbą stabilności.
- **Nie sprawdzono.** Firefoksa, Safari, słabszego komputera, dźwięku na słuch i fizycznego pada w przeglądarce. Po wejściu do sklepu obraz staje na ok. 1,3 s. Wynik pozostaje **11/14**. Następny krok to opinia autora po zagraniu, a potem S15.

**S12 · Publiczna strona z grą.** Za zgodą autora gra jest dostępna dla każdego pod adresem [anonimov94.github.io/SportowaBabcia](https://anonimov94.github.io/SportowaBabcia/).

- **Zmiany.** `tools/publish_web.py` buduje stronę, dokłada licencje silnika (`licencje.txt`, odnośnik na stronie startowej) i wysyła ją na gałąź `gh-pages`. Gałąź ma zawsze jeden commit, bo każda wersja waży ponad 40 MB. GitHub Pages pobiera pliki z tej gałęzi, `main` się nie zmienił.
- **Próba.** Publiczne pliki mają te same sumy SHA-256 co zbudowane lokalnie. Chrome z pustym profilem pokazał menu po 9,7 s, razem z pobraniem. Nowa gra, obrót kamery myszą, ruch i pauza po oddaniu myszy działają, konsola bez błędów. Po zamknięciu i ponownym otwarciu przeglądarki menu pojawia się po 2,5 s, a na górze jest „Kontynuuj”.
- **Prywatność.** W plikach nie ma testów, ścieżek z komputera ani adresu e-mail.
- **Nie sprawdzono.** Całych dwóch dni pod publicznym adresem, przeszła je ta sama wersja gry uruchomiona lokalnie. Otwarte są też Firefox, Safari i słabszy komputer. Wynik pozostaje **11/14**. Następny krok to opinia autora po zagraniu, a potem S15.

**Opinia autora po zagraniu.** „Gra się dobrze”, bez uwag szczegółowych. Zapis na jego komputerze pokazuje oba dni ukończone ręcznie: ok. 7 min gry, 120 celnych ciosów, 2 kontry, 3 upadki, rabat dla szewca i jeden alarm u patrolu. Punkt 07 jest zaliczony, wynik to **12/14**. Autor wybrał, żeby bazar zacząć od walki z siostrami, a dotychczasowej walki nie zmieniać.

**S15 · Siostry Promocja.** Z podsumowania drugiego dnia przycisk „Następny wieczór” prowadzi na plac bazaru w prostych bryłach. Po rozmowie zaczyna się walka z Danką i Baśką, a wygrana daje dwa klucze, zapis i podsumowanie.

- **Zmiany.** Obie siostry z własnymi modelami i pięcioma ciosami, wspólny dzwonek i atak z dwóch stron (`sister.gd`, `duet.gd`), stojak z koszykami, markiza na korbę, dwa paski zdrowia, strzałka do dzwoniącej Baśki i wpis w zeszycie. Liczby ciosów są z planu kampanii.
- **Próba.** `godot --headless --path game --fixed-fps 60 --script res://tests/duet_test.gd` i to samo z `bazaar_test.gd`. Automat z refleksem 0,25 s wygrywa od Danki, od Baśki, z koszykami i samą gardą, zwykle w 15–35 s. Przerwanie dzwonka udaje mu się w 4–6 próbach na 6. Danka traci na koszykach ok. 6 s, w planie było 5 s. Ostatnia siostra nie dzwoni przez 25 s walki.
- **Poziomy trudności.** Sama garda, po cztery walki: na najłatwiejszym zostaje 78–94 zdrowia, na średnim 27–53, na najtrudniejszym 0–28.
- **Dawna walka bez zmian.** Testy `boss`, `enemies`, `counter`, `defense`, `throw`, `training` i `strike` dały na tej gałęzi i na czystej kopii `main` identyczne dzienniki.
- **Zapis gracza.** Kopia prawdziwego zapisu autora po drugim dniu wczytuje się, prowadzi na bazar i dochodzi do dwóch kluczy z tą samą kasą.
- **Czy test umie zawieść.** Oblewa go dziewięć podłożonych błędów, m.in. trafienie, które nie odwołuje ataku, ostatnia siostra z dzwonkiem, za krótka zapowiedź, koszyki bez blokady i klucze bez zapisu.
- **Gotowe wersje.** Plik dla Windows i Chrome przechodzą oba dni, bazar z jedną porażką i trzy warianty sprzedaży, każdy etap w osobnym procesie.
- **Obejrzano.** Rozmowę, wszystkie zapowiedzi, dzwonek, koszyki, markizę i podsumowanie w 1280 × 720. Kręgi dzwonka wisiały wysoko nad głową, więc je obniżono. Poprawiono też nieczytelny szyld budki i koszyki.
- **Płynność.** Walka z siostrami w 2560 × 1061 na RTX 5060 Ti: średnio 721 FPS, 95. percentyl 1,70 ms. Nocny parking w tym samym pomiarze: 541 FPS i 2,20 ms.
- **Problemy.** Ostatni cios nie trafiał do zapisu, więc po restarcie podsumowanie pokazywało o jeden mniej. Poprawione, pilnuje tego test. Skrócona do 12 minut próba stabilności raz zgłosiła wzrost zasobów. Dziesięć wejść i wyjść z bazaru w pięciu wariantach nie zostawia niczego, a pełne pół godziny przeszło na ziarnach 73 i 8. Podsumowanie nadal liczy ciosy i upadki ze wszystkich dni łącznie, rozdzieli je S17.
- **Testy.** Wszystkie testy z README przeszły.
- **Nie sprawdzono.** Czy walka z siostrami jest ciekawa i czytelna dla człowieka, dźwięków na słuch, fizycznego pada i słabszego komputera. Plac to szare bryły, dekoracje przyjdą po trzech drogach. Przy korbie markizy lada zasłania dół postaci.
- **Odbiór i następny krok.** Wynik **12/14**. Następny krok to S16, trzy drogi na plac.

**A1–A5 · Album Gieni.** Autor poprosił o kolejne poziomy z pieniędzmi i respektem na osiedlu, o chodzik jako składzik na broń i o to, żeby Gienia opowiedziała przez misje swoje życie. Po bazarze otwiera się album z czterema kartami.

- **Zmiany.** Respekt, pięć rang, utarg, przysługi przy ladzie i chodzik na zawołanie (`state.gd`, `walker.gd`). Trzepaczka, wałek, parasolka, siatka z ziemniakami i cios z rozbiegu. Cztery miejsca, w tym stadion z 1971 i kolejka z 1981 roku, z młodą Gienią. Nowi przeciwnicy: cwaniak, spryciarz i pan kierownik z kolejki, Zygmunt III Wąż i DJ Sebix. Opowieści z ruchem kamery, utwór na dyskotekę i siedem efektów z `make_audio.py`.
- **Próba.** Polecenia i dopiski z tabeli w [README](README.md): `respect`, `arsenal`, `race`, `plots`, `queue`, `disco`, `album` i `fair`. Komplet testów projektu: 70 z 70 prób przeszło.
- **Uczciwe walki.** Automat z refleksem 0,25 s, torebką i laską, bez leczenia wygrał po trzy próby w każdym miejscu. Stracone zdrowie: działki 0, król 9–18, podwórko 11–41, Sebix 9–21. Janusz mierzony tak samo zabiera 0–24. Pierwsza wersja obu bossów była za łatwa: automat walczący bez obrony tracił z nimi mniej zdrowia niż z Januszem, więc mają go teraz więcej, a wołanie wody i suwak przerywa już tylko mocny cios albo kontra.
- **Dawna walka bez zmian.** Testy `boss`, `enemies`, `counter`, `defense`, `throw`, `training` i `strike` dały dzienniki identyczne jak na `main`.
- **Losowy gracz.** `soak_test` wchodzi też do wszystkich nowych miejsc, z losową bronią i chodzikiem. Pierwsze pół godziny złapało element podwórka, który zostawał w pamięci po każdej wizycie. Po poprawce trzy ziarna (73, 8, 5) po pół godziny przeszły bez wycieków i blokad, a `night_test` pilnuje sprzątania po każdym miejscu.
- **Czy test umie zawieść.** Testy nowych poziomów oblewa 18 podłożonych błędów, m.in. cios Sebixa poza rytmem, pasy bez związku z liczbą kolumn, przysługa wypłacana drugi raz po wczytaniu, parasolka, która nie chroni przed wodą, i start biegu przed gwizdkiem.
- **Gotowe wersje.** Plik dla Windows i Chrome przechodzą całość od nowej gry do ciszy nocnej, każdy etap w osobnym procesie, z porażką na bazarze i u króla.
- **Obejrzano.** Wszystkie opowieści, walki i podsumowania w 960 × 540 i 1280 × 720. Poprawiono m.in. żółtą trawę na stadionie, prześwietlone działki, szyld króla bez tablicy, napis „Klatka B” schowany za balkonem, kadr z kierowniczką zasłonięty przez Gienię, start kamery za tablicą działek i komunikat nachodzący na wskaźnik rytmu. `shots.gd -- KATALOG views` fotografuje całą drogę kamery w każdej opowieści.
- **Płynność.** Dyskoteka w 2560 × 1061 na RTX 5060 Ti: średnio 727 FPS, 95. percentyl 1,63 ms. Nocny parking w tym samym pomiarze: 582 FPS i 2,06 ms.
- **Zapis gracza.** Kopia prawdziwego zapisu autora po drugim dniu dostaje 40 punktów respektu za ukończone sprawy i dochodzi przez bazar do ostatniej karty.
- **Problemy.** Chodzik potrafił pełznąć, bo celował w punkt za sobą. Strumień wody trafiał w parasolkę w każdej klatce i od razu zabierał całą kondycję. Kolumny nie miały danych, których walka oczekuje od każdego celu, i zgłaszały błędy. Wszystko poprawione, pilnują tego testy.
- **Nie sprawdzono.** Czy poziomy są zabawne i czy trudność pasuje człowiekowi, nowych dźwięków na słuch, fizycznego pada i słabszego komputera. Podsumowania nadal liczą ciosy ze wszystkich dni łącznie.
- **Odbiór i następny krok.** Wynik **12/14**. Następny krok to S16, trzy drogi na plac bazaru.

**S16 · Trzy drogi na bazar.** Po kwicie przychodzi sobota. Rano pan Czesław zamawia włoszczyznę, a wieczorem Gienia dostaje się na plac przez bramę, za plecami patrolu albo torami.

- **Zmiany.** Etapy `saturday` i `market` w zapisie, zamówienie rozliczane raz (28 zł i karta albo 35 zł i skrzynka), nowe miejsce z patrolem, ochroną, kratą i nocnym pociągiem, kolorowe stragany w miejsce szarych brył, postać pana Czesława oraz dwa dźwięki. Od luki siostry stoją plecami i tracą chwilę, od torów Gienia staje przy koszykach. Po porażce z siostrami wraca się na plac od tej samej strony.
- **Próba.** `godot --headless --path game --fixed-fps 60 --script res://tests/market_test.gd`, osiem części z tabeli w [README](README.md). `bazaar_test` i `album_test` idą teraz całą drogą od podsumowania przez sobotę do kluczy.
- **Wynik.** Komplet testów projektu: 80 z 80 uruchomień przeszło. Testy `boss`, `enemies`, `counter`, `defense`, `throw`, `training` i `strike` dały dzienniki identyczne jak na `main`.
- **Uczciwa walka przy bramie.** Automat z torebką, laską i pustą kasą wygrał 6 z 6 prób i stracił 0–8 zdrowia. To mało, więc brama może być dla człowieka za łatwa.
- **Losowy gracz.** Trzy ziarna (73, 8, 5) po pół godziny, z nowymi etapami `saturday` i `market`, bez blokad i wycieków.
- **Gotowe wersje.** Plik dla Windows i wersja w Chrome przechodzą całość, od nowej gry do ostatniej karty albumu, oraz osobno alarm, patrol i skrzynkę. Po próbie w Chrome zmieniło się już tylko jedno słowo w rozmowie z panem Czesławem.
- **Czy test umie zawieść.** Testy łapią 13 podłożonych błędów, m.in. patrol słyszący przez stragany, skrzynkę działającą w ruchu, pociąg potrącający kilka razy i drugą wypłatę za to samo zamówienie. Dwa z nich na początku przeszły niezauważone, dopisano brakujące sprawdzenia.
- **Płynność.** W 1280 × 720 na RTX 5060 Ti: walka przy bramie średnio 475 FPS i 95. percentyl 2,53 ms, walka z siostrami 707 FPS i 1,73 ms.
- **Zapis gracza.** Kopia prawdziwego zapisu autora po drugim dniu przechodzi przez sobotę i bazar do ostatniej karty.
- **Problemy.** Trzy błędy znalezione i poprawione, każdy ma test:
  - Szybkie naciśnięcie „Następny dzień”, gdy podsumowanie jeszcze się rozjaśniało, na chwilę oddawało sterowanie w starym sklepie, który zaraz znikał. Automat w gotowym pliku wywracał się na tym z błędem pamięci. Nowe przejście kończy teraz poprzednie.
  - Po alarmie przy torach ochrona szukała drogi przez zatrzaśnięte drzwi i nie dochodziła.
  - Pierwszy cios w siostry przed rozmową nie zaczynał pojedynku.
- **Automat gotowych wersji.** Nowa część `drogi` też się wywracała, bo nie otwierała gry przed pierwszą próbą. To był błąd narzędzia, poprawiony w `play_export.py`.
- **Obejrzano.** Opowieść, wszystkie trzy drogi, pociąg, alarm i wejścia na plac w 960 × 540. Poprawiono kamerę przy wejściach od luki i od torów, szyld przyczepy i liczbę lamp na obiektach.
- **Nie sprawdzono.** Czy bazar jest ciekawy i czytelny dla człowieka, dźwięku pociągu na słuch, fizycznego pada i słabszego komputera. Zdjęcie skrzynki z bliska pokazuje głównie wieko. Podsumowanie nadal liczy ciosy i upadki ze wszystkich dni łącznie, rozdzieli je S17.
- **Odbiór i następny krok.** Wynik **12/14**. Następny krok to S17, finał bazaru.

Kolejne wpisy dopisujemy w formacie **sesja · zmiany · jak uruchomić i odtworzyć próbę · wynik · problemy · następny krok**. Przy każdej zmianie etapu aktualizujemy też punkt wznowienia na górze.
