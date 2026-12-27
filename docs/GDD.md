# Sportowa Babcia — projekt pierwszej misji

**Część I – Warzywniak po zmroku**

*Wiek to tylko liczba. Torebka to argument.*

[Plan sesji i postępy](../PLAN.md) · [Pełne wymagania](BRIEF.md)

## Co ma poczuć gracz

Za ladą 73-letnia Genowefa „Gienia” Pietruszka zna każdego sąsiada. Na parkingu ta sama wiedza pozwala jej zajść ludzi Kartelu Buraka od tyłu. Gracz ma poczuć, że prowadzenie warzywniaka pomaga Gieni wygrać nocne starcie. Najważniejsze są przyjemność poruszania się, czytelne animacje i szybka odpowiedź na polecenia.

Zachowujemy historię Gieni z Koła Gospodyń Specjalnych, Żelazogród i zagrożenie ze strony Barona Buraka. **Robocze decyzje na potrzeby prototypu** obejmują wybór Janusza Betona na pierwszego bossa, skrót między garażami, zachowania trzech napastników i zasady walki opisane poniżej. Można je zmieniać na podstawie prób i uwag użytkownika.

## „Awantura o pietruszkę”

| Moment | Działanie gracza i widoczny skutek |
|---|---|
| Rano w sklepie | Gienia sprzedaje pietruszkę. Ubywa towaru i rośnie utarg. Jeśli gracz dopyta klientkę o dostawę, dowie się o otwartym przejściu między garażami. |
| Wizyta Kartelu | Gang żąda haraczu. Gracz odmawia i zamyka sklep. Gienia rzuca „Ziemniaki po cztery złote, sprawiedliwość gratis”. |
| Pod sklepem | W tajnej piwnicy gracz zmienia fartuch na czerwony dres, bierze torebkę i laskę. Może przećwiczyć kontrę na manekinie. Trening jest opcjonalny. |
| Po zmroku | Tylne wyjście prowadzi na podwórko. Gracz idzie pod oświetloną bramę lub korzysta ze wskazówki i wchodzi z boku przez garaże. Obie drogi prowadzą do tego samego starcia, lecz zmieniają pozycję Gieni względem grupy. |
| Parking | Po pokonaniu grupy Gienia mierzy się z Januszem Betonem, który pilnuje nielegalnego parkingu. Przed szarżą Janusz opuszcza bark. Jeśli minie Gienię i uderzy w szlaban, przez chwilę nie może się bronić. |
| Następny poranek | Gracz wraca do warzywniaka. Klientka komentuje nocną awanturę. Zadanie zamyka się, a nagroda trafia do portfela dokładnie raz. |

**Porażka i wznowienie.** Zapisać stan po obsłudze klientki, przy wyjściu z piwnicy, przed bossem i po rozliczeniu misji. Odczyt przywraca ostatni bezpieczny punkt, trasę dostępną dzięki rozmowie, stan sklepu, wyposażenie, zdrowie, porę dnia i cel. Porażka z bossem pozwala ponowić pojedynek bez powtarzania dnia. Wersjonować zapis i sprawdzić, czy uszkodzony plik nie powoduje utraty ostatniej poprawnej kopii.

## Walka i przeciwnicy

Torebka pozwala szybko połączyć ciosy w zwarciu. Laska sięga dalej, lecz po ciężkim zamachu Gienia dłużej wraca do gardy. Unik i ciężki atak zużywają wytrzymałość. Krótka przerwa ją odnawia. Garda podniesiona po błysku pięści paruje cios i otwiera okno na kontrę. Od błysku do trafienia mija 0,4 s, żeby wystarczył zwykły ludzki refleks. Zbyt wczesna garda tylko blokuje, a gra mówi o tym wprost.

Po kontrze Gienia może też chwycić odsłoniętego wroga, unieść go na 0,6 s i rzucić. Sam chwyt nie zadaje obrażeń. Upadek na ziemię zabiera 16 punktów, uderzenie o ścianę 24, a wpadnięcie w kartony 32. Lecący wróg przewraca kompanów. Każdy cios, który dosięgnie Gieni w trakcie chwytu, uwalnia trzymanego bez obrażeń, więc przy kilku wrogach bezpieczniejszy bywa zwykły cios. Janusz jest za ciężki.

 Gardę można podnieść także we własnym zamachu. Animacja sygnalizuje moment trafienia. Pomyłka gracza powinna być zrozumiała także bez wskaźników.

| Przeciwnik | Zachowanie | Odpowiedź Gieni |
|---|---|---|
| Napastnik | Skraca dystans, wyprowadza serię i cofa się. | Blok, potem szybka kombinacja torebką. |
| Ochroniarz | Osłania przód, naciska i przygotowuje ciężki cios. | Unik w bok lub parowanie i kontra. |
| Biegacz | Obiega skrzynki i próbuje zaatakować z flanki, gdy Gienia walczy z innym wrogiem. | Zmiana celu i zatrzymanie go laską. |

Przeciwnicy poruszają się równocześnie. Kamera powinna utrzymywać w kadrze bieżący cel i pokazywać nadchodzące zagrożenie. Powalenia mają bawić, bez drastycznych obrażeń.

## Drugi wieczór: cena, zeszyt i patrol

Po pierwszej sprawie zaczyna się drugi dzień. Szewc Mietek odbiera partię ziemniaków umówioną na 30 zł. Za rabat 10 zł podkleja trampki filcem. Przy pełnej cenie Gienia może kupić u ślusarza okucie laski za 10 zł. Oba ulepszenia się wykluczają, bo trampki leżą u szewca, a w kapciach Gienia do ślusarza nie pójdzie. **Zeszyt pod ladą** pokazuje kasę, umowę, ofertę, skutek na noc i zdobyte dowody. Jest też w menu pauzy.

| Ruch | Zasięg kroków bez filcu | Z filcem |
|---|---:|---:|
| Cichy chód | 5,6 m | 1,3 m |
| Bieg | 7,5 m | 3,2 m |
| Sprint | 11 m | 11 m |

Ściana tłumi hałas do 40%. Strażnik widzi na 8 m w smudze latarki, a wątpliwość narasta ok. pół sekundy, zanim podniesie alarm. Alarm oznacza zwykłą walkę, więc sprawę da się skończyć każdą drogą i z pustą kasą.

## Obraz i dźwięk

Punktem odniesienia jest dostarczony logotyp. W widoku zza pleców Gienię wyróżniają siwy kok, kwiecista chusta i czerwony dres z kremowymi pasami. Z przodu widać ciemne okulary i pewny uśmiech. Sylwetkę uzupełniają sportowe buty retro, brązowa torebka oraz zakrzywiona drewniana laska. Końce chusty powiewają w biegu, a cios wychodzi z wykroku. W menu Gienia stoi w pozie z logo.

Stylizowany realizm 3D z komiksowym konturem. Czerwień, krem i pomarańcz odcinają bohaterkę od granatowo-czarnego tła. Osiedle z wielkiej płyty, retro szyld, trzepak i mokry asfalt pod neonami budują klimat polskiego miasta przemysłowego. Muzyka to cichy, spokojny jazz w tle: rano bossa nova, po zmroku wolny motyw detektywistyczny, a przy bossie ten sam skład w szybszym tempie. Nie może przykrywać odgłosów walki. Muzyka ma być oryginalna. Dla każdego zasobu odnotowujemy autora, pochodzenie i prawo do użycia.

## Moduły Godot

| Moduł | Odpowiedzialność |
|---|---|
| Sterowanie i kamera | Wspólne akcje dla klawiatury, myszy i pada. Ruch względem kamery, kolizje i wybór celu. |
| Postacie i animacje | Osobne maszyny stanów Gieni i wrogów. Wspólny mechanizm odtwarzania ruchu, reakcji i upadków. |
| Walka | Dane broni, czas aktywności ciosu, trafienia, obrona, zdrowie i wytrzymałość. HUD odczytuje wyniki walki. |
| Przeciwnicy | Rozpoznawanie otoczenia, nawigacja, wybór zachowania i współpraca. Boss korzysta z tych samych reguł trafień. |
| Osiedle i sklep | Osobne sceny miejsc, przejścia, pora dnia, zapas towarów, pieniądze i rozmowy. |
| Misja i zapis | Reakcje na sprzedaż, rozmowę i walkę. Trwały stan zadania, bezpieczne punkty powrotu i jednokrotne nagrody. |
| Menu, ustawienia i dźwięk | Interfejs skalowany do ekranu, ustawienia użytkownika niezależne od zapisu misji i muzyka reagująca na przebieg gry. |

## Rozwój po odbiorze prototypu

[Plan kampanii po S12](KAMPANIA.md) rozwija poniższe kierunki w siedem kolejnych spraw. Ich wspólnym elementem jest zeszyt pod ladą, w którym gracz śledzi zobowiązania wobec sąsiadów i dowody przeciw Kartelowi.

1. **Rozszerzyć walkę.** Dodać chwyty, rzuty, kopnięcia, parkour, użycie otoczenia i umiejętności specjalne z rozdziału 6 opisu. Sprawdzić je na znanym parkingu przed tworzeniem kolejnych aren.
2. **Pogłębić podwójne życie.** Wprowadzać dostawy, ceny, posiłki, rozwój sklepu i wyposażenia. Pierwszą próbą będzie zakup ulepszenia za dzienny utarg i sprawdzenie jego działania nocą.
3. **Rozbudowywać Żelazogród.** Dodawać dzielnice z własnymi misjami, bossami i mieszkańcami. Rozwijać cykl dobowy, pogodę, ruch uliczny, harmonogramy i losowe zdarzenia. Po każdej rozbudowie ponownie przejść pierwszą misję i porównać płynność.
