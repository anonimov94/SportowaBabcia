# Sportowa Babcia

<img src="game/ui/logo.webp" alt="Logo Sportowa Babcia: Gienia w czerwonym dresie z laską i torebką" width="620">

## Część I – Warzywniak po zmroku

**[Zagraj w przeglądarce](https://anonimov94.github.io/SportowaBabcia/)** na komputerze z klawiaturą i myszą. Nic nie trzeba instalować.

Cała pierwsza misja, **„Awantura o pietruszkę”**, jest grywalna w Godot 4.7.2. Rano sprzedajesz pietruszkę i odmawiasz haraczu. W piwnicy wkładasz czerwony dres, a po zmroku idziesz na parking rozmówić się z ludźmi Kartelu i Januszem Betonem. Przejście trwa kilka minut.

Po podsumowaniu wybierz **Następny dzień**. Zaczyna się wtedy próbny wieczór drugiej sprawy, **„Dwie w cenie jednej”**. Szewc odbiera ziemniaki, a od ceny zależy, jak Gienia dostanie się do budki na parkingu.

Po odzyskaniu kwitu **Następny dzień** to sobota. Rano pan Czesław zamawia włoszczyznę na rosół, a wieczorem Gienia idzie na bazar pod wiaduktem. Na plac prowadzą **trzy drogi**: brama z ochroną, luka za plecami patrolu i krata przy torach. Tam czekają Siostry Promocja, Danka Rabat i Baśka Gratis, z dwoma kluczami do budki kasjerki.

Z dwoma kluczami w kieszeni Gienia siada nad **albumem** i opowiada swoje życie. Każda karta to osobny poziom, z zapłatą i respektem na osiedlu:

| Karta | Co robisz |
|---|---|
| **1971 · Numer 73** | Bieg przez płotki i rów z wodą na stadionie Kolejarza. Dowiesz się, skąd wziął się numer i kto zabrał pralkę. |
| **Dzisiaj · Słoiki zwrotne** | Działki Jutrzenka, inkasenci wody i Zygmunt III Wąż, król w koronie z papryki. |
| **1981 · Pan tu nie stał!** | Zimowa kolejka po papier toaletowy. Nikt nie wejdzie bokiem. |
| **Dzisiaj · Cisza nocna** | Trzy kolumny do uciszenia i DJ Sebix, który bije w rytmie. |

Publiczna strona ma jeszcze wersję sprzed bazaru i albumu.

![Osiemnastoletnia Gienia skacze przez płotki na stadionie w 1971 roku](docs/album-1971.webp)

![Gienia pod strumieniem zraszacza naprzeciw króla działkowców w koronie z papryki](docs/album-dzialki.webp)

![Kolejka pod Społem zimą 1981 roku, w witrynach stoi ocet](docs/album-1981.webp)

![Dyskoteka na podwórku, pasy pod nogami ostrzegają przed basem](docs/album-dyskoteka.webp)

![Bazar pod wiaduktem nocą, kolorowe stragany i lampki, w głębi kasa i brama główna](docs/targ-straganow.webp)

![Gienia idzie na bramę główną, pilnuje jej dwóch ochroniarzy](docs/targ.webp)

![Baśka dzwoni i wzywa siostrę, wokół niej rozchodzą się żółte kręgi](docs/bazar.webp)

![Gienia uderza torebką ochroniarza na nocnym parkingu](docs/parking.webp)

![Gienia trzyma ochroniarza nad głową, obok stoją puste kartony](docs/rzut.webp)

![Gienia skrada się za patrolem, krąg pokazuje zasięg kroków](docs/patrol.webp)

![Pani Halina opowiada przy ladzie o nocnej dostawie](docs/sklep.webp)

### Uruchomienie

Otwórz [game/project.godot](game/project.godot) w **Godot 4.7.2 Standard** i naciśnij **F5**. Możesz też uruchomić grę z głównego katalogu repozytorium.

```sh
godot --path game
```

W menu wybierz **Nowa gra**. Gra zapisuje się sama po każdym etapie, a **Kontynuuj** wraca do ostatniego zapisu. **Rozgrzewka na torze** to wcześniejsza trasa z S01 i trening przy manekinie.

| Czynność | Klawiatura i mysz | Pad w układzie Xbox |
|---|---|---|
| Ruch względem kamery | W, A, S, D | Lewa gałka |
| Kamera | Mysz lub strzałki | Prawa gałka |
| Sprint / cichy chód | Shift / C | RT / LB |
| Lekki cios, do trzech w serii | Lewy przycisk myszy | X |
| Ciężki cios, przełamuje gardę | F | RB |
| Blok, a przy błysku pięści kontra | Prawy przycisk myszy | LT |
| Chwyt i rzut, zaraz po kontrze | E | A |
| Unik | Spacja | B |
| Broń z drugiej ręki | Q | Krzyżak w prawo |
| Zawołanie chodzika, od albumu | G | Krzyżak w górę |
| Pilnowanie celu | Tab lub środkowy przycisk | R3 |
| Użycie i rozmowa | E | A |
| Pauza | Esc | Start |
| Tor: trening / od początku | T / R | Back / Y |
| Tor: menu główne | Esc, potem M | Start, potem Back |

Na chodzie z klawiaturą zmienił się klawisz: wcześniej była to spacja, teraz jest **C**.

**Podpowiedzi.** Pomarańczowy wykrzyknik znaczy, że wróg bierze zamach. Gdy błyśnie pięść i zabrzmi krótki dzwonek, podnieś gardę, a potem oddaj z podwójną siłą albo naciśnij **E** i rzuć napastnikiem. Klawiszami ruchu wybierasz kierunek. Najbardziej boli rzut w kartony, a rzut w kompana przewraca obu. Póki Gienia trzyma wroga, drugi może przerwać chwyt ciosem. Janusza nie da się podnieść. Czerwonego wykrzyknika nie da się zablokować. Strzałka przy krawędzi pokazuje cios spoza kadru. Kontrę możesz poćwiczyć w piwnicy na manekinie. Zapytaj panią Halinę o nocną dostawę, a poznasz drugie wejście na parking. Gdy Janusz opuści bark, zejdź mu z drogi tak, żeby uderzył w coś twardego.

**Drugi wieczór.** Są trzy drogi do kwitu na budce:

| Umowa rano | Gotówka na start 0 zł | Co daje nocą |
|---|---:|---|
| Rabat dla szewca | 20 zł | Filc pod trampkami. Cichym chodem (**C**) przejdziesz za plecami patrolu. Sprint nadal słychać. |
| Pełna cena i okucie laski z zeszytu | 20 zł | Laska podważa kratę przy śmietnikach. Zaułek omija patrol. |
| Pełna cena bez zakupu | 30 zł | Zostaje walka przy bramie. |

Krąg wokół Gieni pokazuje, jak daleko słychać kroki, a smuga latarki, co widzi strażnik. Znak zapytania nad głową rośnie, zanim podniesie alarm. Okucie można oddać do zamknięcia sklepu, a sprzęt wypróbować w piwnicy.

**Trzy drogi na plac bazaru.** Każdą można przejść bez wracania do sklepu.

| Droga | Czego potrzeba | Na co uważać |
|---|---|---|
| Brama główna | Niczego | Dwaj ochroniarze mają klucz, a trzeci z latarką dołączy do walki. |
| Luka między straganami | Dobrej chwili, pomaga filc albo skrzynka | Patrol widzi i słyszy. Stragany tłumią kroki. |
| Tory | Karty pana Czesława albo okucia laski | Co kilkanaście sekund jedzie pociąg. Dzwonek ostrzega, a hałas zagłusza kroki. |

- **Pan Czesław.** Oddasz mu 2 zł za zawyżoną wagę: 28 zł i karta kolejowa. Sprzedasz większą siatkę: 35 zł i skrzynka po pomarańczach.
- **Skrzynka.** Stań i trzymaj **C**. Latarka zobaczy tylko skrzynkę. W ruchu nie działa.
- **Alarm.** Luka i furtka się zatrzaskują. Pokonaj ochronę, a brama się otworzy.
- **Skąd przychodzisz, tak zaczynasz.** Od luki Gienia zachodzi siostry od tyłu i zyskuje chwilę. Od torów staje przy stojaku z koszykami.

**Siostry Promocja.** Danka bije mocno z przodu, Baśka zachodzi z boku.

- **Dzwonek.** Gdy Baśka podnosi dzwonek, traf ją, zanim skończy. Inaczej siostry uderzą razem i trzeba dwóch gard, jedna po drugiej.
- **Stojak z koszykami.** Naciśnij **E**. Rząd koszyków zatrzyma Dankę na ok. 6 s, a Baśka szybko go przeskoczy. Stojak starcza na dwa razy.
- **Korba markizy.** Naciśnij **E** i postój chwilę. Opadające płótno zasłania Gienię na 6 s i na moment zatrzymuje siostrę, która pod nim stoi. Cios przerywa kręcenie.
- **Ostatnia siostra** już nie dzwoni, ale walczy ostrzej. Danka mocniej odpycha, a Baśka po chybionym ciosie się potyka.

**Album Gieni.**

- **Pieniądze i respekt.** Za każdą kartę dostajesz jedno i drugie. Kto przejdzie ją bez upadku, dostaje 5 punktów więcej. Przy ladzie wybierasz: przysługa dla sąsiadów (+10 respektu) albo gotówka (+20 zł).
- **Rangi.** Od 20 punktów rośnie poranny utarg. Od 60 sąsiadka rzuca słoik rosołu, gdy jest źle. Od 120 chodzik wraca prawie dwa razy szybciej, a od 180 są dwa słoiki na poziom.
- **Chodzik z arsenałem.** Stoi w sklepie i jeździ na interwencje. Zawołaj go (**G**), a przyjedzie i po drodze rozepchnie lekkich. Przy nim (**E**) gra staje i wybierasz broń. Nową kupisz w sklepie.

| Broń | Skąd | Zasada |
|---|---|---|
| Trzepaczka | 45 zł | Cztery szybkie, szerokie ciosy. Trafienie oddaje kondycję. |
| Wałek do ciasta | 35 zł | Oszałamia, a trzeci cios przełamuje gardę. Trzeba podejść blisko. |
| Parasolka | 60 zł | Blok prawie nie męczy, zatrzymuje też wodę i bas. Bije wolno. |
| Siatka z ziemniakami | karta 1981 | Przewraca lekkich każdym ciosem. Męczy. |

- **Płotki.** Biegnij (**Shift**) i skacz (**Spacja**) tuż przed płotkiem. Czysty skok dodaje rozpędu. Zostaje po tym ruch „Pośpiech na autobus”: lekki cios w sprincie.
- **Zraszacze.** Dysza najpierw się obraca, potem leje. Zejdź z jej drogi albo sam ją kopnij (**E**) w stronę króla. Na mokrym się ślizga.
- **Kolejka.** Cwaniacy idą prosto do drzwi. Trafiony zaczyna się kłócić i na chwilę o nich zapomina.
- **Dyskoteka.** Pas, który miga, zaraz zagrzmi. Każda uciszona kolumna to jeden pas mniej. Cios w rytmie boli o połowę bardziej. Gdy Sebix podnosi suwak, przerwij mu mocnym ciosem albo biegnij na ciemny pas.

Każdą kartę da się przejść torebką i laską, z pustą kasą.

W **Ustawieniach** są głośność muzyki i efektów, czułość kamery, trudność, grafika i pełny ekran. Muzyka jest domyślnie cicha, a suwak w lewo wyłącza ją całkiem.

### Postępy i pozostałe prace

| Etap | Stan |
|---|---|
| S01 · Ruch i kamera | Działa. Trasa w teście ukończona 3/3. |
| S02–S04 · Walka | Torebka i laska, seria, ciężki cios, blok, unik, trzy typy przeciwników i kontra po błysku pięści, z treningiem w piwnicy. |
| S05–S08 · Misja | Sklep, piwnica, podwórko, parking, dwie drogi, boss, zapis i jednorazowa nagroda. |
| S09 · Docelowa oprawa | Gienia według logo, nowe twarze Kartelu, ciosy z wykroku, neony, latarnie i odbicia w kałużach. |
| S10 · Menu i ustawienia | Działają. W menu jest dostarczony logotyp. |
| S11 · Dźwięk | Są efekty i cztery utwory. Nikt nie ocenił ich jeszcze ze słuchu po ostatnich zmianach. |
| S12 · Odbiór | Automatyczne pół godziny gry przeszło bez blokad i wycieków. Plik dla Windows i wersja w przeglądarce przechodzą wszystko, od nowej gry do ostatniej karty albumu. Otwarte: fizyczny pad, odsłuch i eksport Linux. |
| S13 · Chwyt i rzut | Działa po kontrze. Kartony na parkingu się rozsypują. |
| S14 · Zamówienie i ulepszenie | Drugi dzień z zeszytem, ceną, dwoma ulepszeniami, patrolem i kratą. |
| S15 · Siostry Promocja | Walka z dwiema siostrami: dzwonek, koszyki, markiza i dwa klucze. |
| S16 · Trzy drogi na bazar | Sobota z panem Czesławem, brama, patrol, skrzynka, tory z pociągiem i kolorowe stragany. |
| A1 · Respekt i chodzik | Punkty, pięć rang, utarg, przysługi, cztery nowe bronie i chodzik na zawołanie. |
| A2–A5 · Album Gieni | Cztery poziomy: wyścig 1971, działki, kolejka 1981 i dyskoteka, z trzema nowymi typami przeciwników i dwoma bossami. |

[Plan prototypu, kryteria odbioru i dziennik prób](PLAN.md)

### Co dalej po pierwszej misji?

W [planie kampanii S17–S37](docs/KAMPANIA.md) klucze sióstr prowadzą do budki kasjerki i dalej aż do przetwórni Barona Buraka, który ma pralkę Gieni. Są tam też kolejne bronie i umiejętności. Najbliższy krok to finał bazaru w budce kasjerki. Gotowe polecenie na następną sesję jest w [docs/PROMPT.md](docs/PROMPT.md).

### Testy

W katalogu repozytorium uruchom testy. Poprawny wynik to komunikaty `OK` i kod wyjścia 0. Po pobraniu repozytorium najpierw wykonaj `godot --headless --path game --import`.

```sh
godot --headless --path game --fixed-fps 60 --script res://tests/NAZWA_test.gd
```

| Nazwa | Co sprawdza |
|---|---|
| `locomotion` | Prędkości, skos, zwrot, hamowanie, stopień i kolizje. |
| `course` | Trasę 3/3, kamerę, pauzę i symulowane osie pada. |
| `training` | Przejścia tor–trening–menu i walkę z symulowanego pada. |
| `strike` | Po 10 ciosów każdą bronią, jedno trafienie na zamach, zasięg i serię. |
| `defense` | Brak obrony, blok, unik, kontrę, wyczerpanie i porażkę. |
| `enemies` | Trzy zachowania, nawigację i trzy walki z grupą. |
| `counter` | Kontrę przy ludzkim refleksie 0,16–0,36 s, cios zza pleców, strzałki spoza kadru i trenażer. |
| `throw` | Pięć rzutów przy ścianie, pięć przerwanych chwytów, rzut w kompana i w kartony, trzy bójki oraz 40 rzutów po całym parkingu. |
| `evening` | Drugi dzień w trzech wariantach z tego samego zapisu: kasę i towar po restarcie, zeszyt, patrol, kratę i bramę. |
| `duet` | Siostry Promocja: zapowiedzi ciosów, dzwonek, przerwanie, ostatnią siostrę, koszyki i pojedynki z kontrami i samą gardą. Jedną próbę wybiera dopisek, np. `-- 73 dzwonek`. |
| `market` | Sobotę z panem Czesławem i trzy drogi na plac: alarm, bramę, patrol, skrzynkę, tory, pociąg i powrót po porażce. Dopiski: `czeslaw`, `alarm`, `brama`, `patrol`, `skrzynka`, `tory`, `pociag`, `porazka`. |
| `bazaar` | Całą sobotę od podsumowania do dwóch kluczy z jedną porażką, zapis, stojak i markizę. Dopiski: `-- 73 walka`, `-- 73 bez`, `-- 73 sprzet`. |
| `respect` | Punkty, rangi, utarg, przysługi, jednorazowe nagrody i starsze zapisy. |
| `arsenal` | Każdą nową broń, cios z rozbiegu i chodzik. Dopiski: `rece`, `trzepaczka`, `walek`, `parasolka`, `siatka`, `autobus`, `chodzik`. |
| `race` | Bieg czysty, bez skoków, z potknięciami i na najtrudniejszym poziomie. Dopiski: `czysto`, `bez`, `trudno`, `latwo`. |
| `plots` | Działki: przysługę, inkasentów, króla, zraszacze, parasolkę, rosół i zakupy. Dopiski: `calosc`, `gotowka`, `poslizg`, `parasolka`, `krzyk`, `kopniak`, `rosol`, `zakupy`. |
| `queue` | Kolejkę obronioną, zostawioną samą sobie i kłótnię z cwaniakiem. Dopiski: `obrona`, `bierna`, `klotnia`. |
| `disco` | Dyskotekę: ostrzeżenia, rytm, suwak, kolumny i parasolkę. Dopiski: `calosc`, `pasy`, `parasolka`, `rytm`, `suwak`, `kolumny`. |
| `album` | Cztery karty na jednym zapisie, z zakupem, porażką i restartem. |
| `fair` | Uczciwe walki torebką i laską, bez leczenia. Podaj ziarno i miejsce, np. `-- 1 king`, `sebix`, `plots`, `yard` albo `market` (ochrona przy bramie). |
| `boss` | Szarżę, odsłonięcie, trzy pojedynki samą gardą i trzy z kontrami. |
| `night` | Najwyżej osiem lamp na obiekt, spokojne neony i odbicia bez postaci. |
| `figure` | Części postaci, stopy na ziemi, uchwyt broni, wykrok w ciosie, chustę i stroje. |
| `state` | Zapis, kopię zapasową, uszkodzony plik i jednorazową nagrodę. |
| `sound` | Komplet nagrań, osobne głośności i cichą muzykę w tle. |
| `menu` | Logo i przyciski w czterech rozmiarach okna, od 1024 × 768 do 2560 × 1080. |
| `mission` | Całą misję od menu do rozliczenia, z odczytami i porażką. Dodaj `-- 73 tip` dla skrótu albo `-- 73 gate` dla bramy. |
| `soak` | Pół godziny gry obiema drogami i losowe klawisze w każdym miejscu: blokady, kasę, powroty do menu i wycieki pamięci. Trwa ok. 50 s. |
| `restart` | Zapis i ustawienia po zamknięciu programu. Uruchom dwa razy: z `-- zapis`, potem z `-- odczyt`. |

W testach `enemies` i `boss` walczy prosty automat, który może przegrać pojedyncze starcie. Liczba po `--` zmienia przebieg losowy.

Zrzuty scen i postaci oraz pomiar płynności wymagają karty graficznej.

```sh
godot --path game --fixed-fps 60 --resolution 2560x1080 --script res://tests/shots.gd -- KATALOG
godot --path game --disable-vsync --resolution 2560x1080 --script res://tests/perf_probe.gd
godot --path game --disable-vsync --resolution 2560x1080 --script res://tests/perf_probe.gd -- 20 targ
godot --path game --disable-vsync --resolution 2560x1080 --script res://tests/perf_probe.gd -- 20 bazar
godot --path game --disable-vsync --resolution 2560x1080 --script res://tests/perf_probe.gd -- 20 dyskoteka
godot --path game --resolution 1520x720 --script res://tests/figures.gd -- KATALOG
```

**Próba ręczna.** Przejdź misję raz na klawiaturze z myszą i raz na fizycznym padzie. Oceń czytelność zapowiedzi ciosów, wygodę uniku i kontry, zachowanie kamery przy ścianach oraz głośność muzyki.

### Eksport

Zainstaluj oficjalne szablony eksportu **4.7.2.stable**. Utwórz katalogi `build/linux`, `build/windows` i `build/web`. Z głównego katalogu repozytorium uruchom wybrane polecenia.

```sh
godot --headless --path game --import
godot --headless --path game --export-release "Linux"
godot --headless --path game --export-release "Windows Desktop"
godot --headless --path game --export-release "Web"
python3 -m http.server 3000 --bind 127.0.0.1 --directory build/web
```

**W przeglądarce.** Po ostatnim poleceniu otwórz [localhost na porcie 3000](http://127.0.0.1:3000). Samo kliknięcie pliku `index.html` nie wystarczy. Potrzebna jest klawiatura z myszą, na ekranie dotykowym nie da się grać.

- Z publicznej strony pobiera się ok. 14 MB, lokalnie 43 MB bez kompresji. Pierwsze uruchomienie trwa dodatkowo kilka sekund, bo przeglądarka przygotowuje grafikę.
- Esc oddaje mysz i włącza pauzę. Gdy kamera nie reaguje na mysz, kliknij w grę.
- Zapis zostaje w tej przeglądarce. Znika po wyczyszczeniu danych strony.

Wersje dla Linuksa i Windows zawierają dane gry w pliku wykonywalnym x86-64. Do uruchomienia `SportowaBabcia.exe` nie potrzeba Godota ani innych plików. Plik nie ma podpisu cyfrowego, więc Windows może pokazać ostrzeżenie na innym komputerze.

Gotowy plik sprawdzisz automatem. Przechodzi oba dni, sobotę na bazarze, cały album, trzy warianty sprzedaży i trzy próby skradania w ok. dwie minuty, z osobnym zapisem. Drugi argument to katalog na zrzuty, można go pominąć.

```sh
python tools/play_export.py build/windows/SportowaBabcia.exe KATALOG
```

Wersję w przeglądarce sprawdza drugi automat, w ok. trzy minuty. Sam eksportuje grę, otwiera ją w osobnym Chrome bez okna i dodatkowo pilnuje przejmowania myszy. Wymaga Node 22 i Chrome.

```sh
python tools/play_web.py ŚCIEŻKA_DO_GODOTA KATALOG
```

**Publiczna strona** nie odświeża się sama. Zatwierdź zmiany w `game`, a potem uruchom polecenie poniżej. Buduje ono grę, dokłada licencje silnika i podmienia całą gałąź `gh-pages`. Bez `--push` strona powstaje tylko w `build/strona`.

```sh
python tools/publish_web.py ŚCIEŻKA_DO_GODOTA --push
```

### Zasoby

Modele postaci, ruch, miejsca, oznaczenia i interfejs powstały na potrzeby projektu w GDScript. Wszystkie efekty i utwory wylicza skrypt [tools/make_audio.py](tools/make_audio.py) (Python z numpy), bez cudzych nagrań i sampli. Logotyp [game/ui/logo.webp](game/ui/logo.webp) dostarczył autor projektu. Zrzuty pochodzą z gry. Projekt używa domyślnego fontu silnika. Przy dystrybucji dołącz [licencję Godot i informacje o komponentach](https://godotengine.org/license/).

[Projekt misji](docs/GDD.md) · [Oryginalny opis](docs/BRIEF.md) · [Wyniki prób i kolejne zadania](PLAN.md)
