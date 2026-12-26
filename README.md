# Sportowa Babcia
## Część I – Warzywniak po zmroku

Pierwsza grywalna scena w Godot 4.7.2 to **rozgrzewka Gieni na ul. Sportowej**. Omiń skrzynki, wejdź na chodnik i przed warzywniakiem skręć w prawo. Przejdź przez bramę, dotknij żółtego okręgu i wróć do okręgu na starcie. Stoper rusza przy pierwszym ruchu i zatrzymuje się po trzecim powrocie.

![Gienia biegnie między skrzynkami w stronę warzywniaka](docs/tor.webp)

### Trening za bramą

**T** lub **Back** na padzie przenosi Gienię do manekina z głową buraka. W treningu można obejść cel i sprawdzić odległość. Naciśnij ponownie, żeby wrócić na tor z zachowaniem miejsca, kierunku patrzenia, czasu i postępu.

### Postępy i pozostałe prace

| Etap | Stan |
|---|---|
| S01 · Ruch i kamera | Działają chód, bieg, sprint, kamera z wykrywaniem przeszkód, pauza i restart. Test automatyczny ukończył trzy przejścia w obie strony. Uruchomiono wersje na Linuksa i do przeglądarki. |
| S01 · Do sprawdzenia | Ręczne przejście toru na klawiaturze z myszą i na fizycznym padzie. Eksport Windows czeka na próbę na tym systemie. |
| S02 · Trening 1/4 | Manekin i przełączanie trybu działają. Kolejny krok to pierwsze uderzenie torebką. |
| S03–S08 | Pojedynki i walka grupowa, otwarcie sklepu, sprzedaż, zapis i pierwsza misja z bossem. |
| S09–S12 | Docelowe modele, oświetlenie, menu, ustawienia, dźwięk i odbiór na Windows oraz Linuksie. |

[Plan prototypu, kryteria odbioru i dziennik prób](PLAN.md)

### Co dalej po pierwszej misji?

W [planie kampanii S13–S24](docs/KAMPANIA.md) dwaj kierowcy przywożą Gieni tę samą fakturę. Trop prowadzi na bazar, do ogródków działkowych i na imprezę DJ-a Sebixa. Rabat udzielony za dnia może otworzyć nocą drogę za plecami patrolu. Te trzy sprawy są na etapie projektowania.

### Uruchomienie

Otwórz [game/project.godot](game/project.godot) w **Godot 4.7.2 Standard** i naciśnij **F5**. Możesz też uruchomić grę z głównego katalogu repozytorium.

```sh
godot --path game
```

W przeglądarce kliknij w grę, aby przejąć kursor. Gdy przeglądarka blokuje przechwytywanie myszy, użyj strzałek. Do wersji Web potrzebujesz WebGL 2 i klawiatury lub pada.

| Czynność | Klawiatura i mysz | Pad w układzie Xbox |
|---|---|---|
| Bieg względem kamery | W, A, S, D | Lewa gałka |
| Obrót i pochylenie kamery | Mysz lub strzałki | Prawa gałka |
| Chód | Przytrzymaj spację | LB lub lekkie wychylenie lewej gałki |
| Sprint | Przytrzymaj Shift | RT |
| Pauza i wznowienie | Esc, kliknięcie wznawia | Start |
| Tor / trening | T | Back |
| Od początku | R | Y |

### Testy

W katalogu repozytorium uruchom testy. Poprawny wynik to komunikaty `OK` i kod wyjścia 0.

```sh
godot --headless --path game --fixed-fps 60 --script res://tests/locomotion_test.gd
godot --headless --path game --fixed-fps 60 --script res://tests/course_test.gd
godot --headless --path game --fixed-fps 60 --script res://tests/training_test.gd
```

Pierwszy test sprawdza prędkości, skos, analog, zwrot, hamowanie, stopień, blokadę pod niskim sufitem i kolizję ze skrzynką. Drugi ładuje scenę gry i wysyła zdarzenia wejściowe. Pokonuje trasę trzy razy w obie strony, bada przestrzeń przed kamerą, cofanie pod ścianę, pauzę i symulowane osie pada. Trzeci test sprawdza zamrożenie czasu, pauzę i powrót z treningu w trakcie drugiego okrążenia. Próby działają bez renderowania obrazu.

**Próba ręczna** wymaga osobnego przejścia na klawiaturze z myszą i na fizycznym padzie. Wykonaj trzy nawroty, w tym jeden sprintem i jeden po drugiej stronie skrzynek. Cofnij się pod ścianę i obróć kamerę w obie strony przy framudze. Obserwuj, czy widok nie przenika przez przeszkodę i wraca za plecy. Przy bardzo małej odległości od ściany model chwilowo znika, żeby nie zasłaniać widoku.

### Eksport

Zainstaluj oficjalne szablony eksportu **4.7.2.stable**. Utwórz katalogi `build/linux`, `build/windows` i `build/web`. Z głównego katalogu repozytorium uruchom wybrane polecenia.

```sh
godot --headless --path game --import
godot --headless --path game --export-release "Linux"
godot --headless --path game --export-release "Windows Desktop"
godot --headless --path game --export-release "Web"
python3 -m http.server 3000 --bind 127.0.0.1 --directory build/web
```

Po ostatnim poleceniu otwórz [localhost na porcie 3000](http://127.0.0.1:3000). Wersja Web korzysta z jednego wątku. Wersje dla Linuksa i Windows zawierają dane gry w pliku wykonywalnym x86-64.

### Zasoby

Model roboczy, ruch kończyn, tor, zabudowa, oznaczenia i interfejs powstały na potrzeby projektu w GDScript. Zrzut ekranu pochodzi z gry. Projekt używa domyślnego fontu silnika. Przy dystrybucji dołącz [licencję Godot i informacje o komponentach](https://godotengine.org/license/).

[Projekt misji](docs/GDD.md) · [Oryginalny opis](docs/BRIEF.md) · [Wyniki prób i kolejne zadania](PLAN.md)
