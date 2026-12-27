extends RefCounted
## The album: Gienia tells her own life, one mission at a time. Lines are [speaker, text]
## or [speaker, text, [answers]].

const TRAINER := "Trener Walczak"
const BURAK := "Skarbnik Burak"
const KING := "Zygmunt III Wąż"
const SEBIX := "DJ Sebix"

# --- 1971 · Numer 73 ---------------------------------------------------------------

const RACE := [
	["Gienia", "To ja. Osiemnaście lat, nogi jak tyczki od fasoli i jeden dres na całą rodzinę."],
	["Gienia", "Rano goniłam autobus linii siedemdziesiąt trzy, bo kierowca ruszył bez babci Pelagii. Dogoniłam go na trzecim przystanku. Z babcią pod pachą."],
	["Gienia", "Przy tylnej szybie siedział trener Walczak. Zapytał, czy mam buty do biegania. Powiedziałam, że mam ziemniaki."],
	["Gienia", "Numerów startowych było siedemdziesiąt dwa. Odkręcił więc tabliczkę z autobusu. I tak już zostało."],
	[TRAINER, "Pietruszka! Płotki bierzesz skokiem, nie czołem. Rów z wodą też. I nie zatrzymuj mi się po kwiatki!"],
]
const RACE_WON := [
	[TRAINER, "Pietruszka! Rekord powiatu! A ty nawet siatki z zakupami nie odłożyłaś!"],
	["Gienia", "Panie trenerze, a autobus o szesnastej pan zatrzyma, czy mam go też dogonić?"],
	[BURAK, "Gratuluję w imieniu komitetu. Nagroda to talon na pralkę. Ja przekażę, proszę się nie martwić."],
	["Gienia", "Minęło pięćdziesiąt pięć lat. Piorę ręcznie. A jego syn wystawia dzisiaj faktury z moim numerem."],
	["Gienia", "Nauczyłam się wtedy dwóch rzeczy. Kto biegnie na autobus, nie mówi przepraszam. I zawsze brać pokwitowanie."],
]

# --- Słoiki zwrotne ----------------------------------------------------------------

const ERRAND := [
	["Pani Halina", "Ta marchewka jest jakaś krzywa."],
	["Gienia", "A pani chciała marchewkę czy linijkę? Zaraz, Halinko. Kto odbiera moje skrzynki na pani siedemnastce?"],
	["Pani Halina", "Skrzynki? U nas nawet wody nie ma! Zawór zakręcony, a jakiś w koronie chodzi i kasuje za wodę. Od łebka i od ogórka."],
	["Gienia", "W koronie? Ze złota?"],
	["Pani Halina", "Z papryki. Da mi pani skrzynkę pustych słoików? Może choć kompot uratujemy.",
		["„Bierze pani, po sąsiedzku.”  +10 respektu", "„Dwadzieścia złotych i po kłopocie.”  +20 zł"]],
]
const ERRAND_GIFT := [
	["Pani Halina", "Złota kobieta! Zaraz powiem wszystkim. Czyli całej klatce."],
	["Gienia", "A ja pojadę na działki. Do króla nie idzie się z pustymi rękami."],
]
const ERRAND_SOLD := [
	["Pani Halina", "Cena uczciwa. Ale z tymi ogórkami to pani nam pomoże, co?"],
	["Gienia", "Pomogę. Do króla nie idzie się z pustymi rękami."],
]
const WALKER := [
	["Gienia", "To mój chodzik. Dostałam go z przychodni, po biodrze. Pan doktor kazał się oszczędzać."],
	["Gienia", "Zenek dospawał uchwyty. Teraz oszczędzam się z całym arsenałem."],
]
const PLOTS := [
	["Gienia", "Ogródki działkowe Jutrzenka. Dostałam tu poletko za zasługi. Zasługi były tajne, to i poletko małe."],
	["Gienia", "Rosną tu pomidory, plotki i emerytury. Obcego poznaje się po czystych butach."],
	["Gienia", "Widzę dwie pary czystych butów. A przy kompoście, założę się, następne."],
]
const KING_TALK := [
	[KING, "Stać! Kto wchodzi na moje włości bez opłaty za rosę?"],
	["Gienia", "Za rosę? A za tęczę co pan bierze?"],
	[KING, "Od koloru! Jam jest Zygmunt Trzeci Wąż. Ogrodowy! Wszystkie zraszacze słuchają mnie!"],
	["Gienia", "Zygmuś, ja ci tę koronę przerobię na leczo."],
]
const KING_BEATEN := [
	[KING, "Proszę zostawić kaloszki! Ja tylko zakręcałem! Faktury wypisuje Baron!"],
	["Gienia", "Numer siedemdziesiąt trzy?"],
	[KING, "Skąd pani wie?"],
	["Gienia", "Bo to mój. Odkręcaj wodę, Zygmuś. Ogórki patrzą."],
]
const PLOTS_END := [
	["Gienia", "I poleciała. Sąsiedzi stali pod zraszaczem jak dzieci. Halina w szlafroku."],
	["Gienia", "Zrzucili się dla mnie po trochu. Nie chciałam brać. Potem wzięłam, bo wałek sam się nie kupi."],
]

# --- 1981 · Pan tu nie stał! ---------------------------------------------------------

const QUEUE := [
	["Gienia", "Osiemdziesiąty pierwszy. Zima, mróz i wiadomość, która postawiła na nogi całe osiedle: rzucili papier."],
	["Gienia", "Stałam od czwartej rano. Przede mną czternaście osób, za mną pół miasta i jeden pan, który stał dla kogoś innego."],
	["Gienia", "Kolejka to była świętość. Miała listę, sumienie i mnie. Z siatką ziemniaków."],
	["Kierowniczka", "Towaru jest, ile jest! Kto wejdzie bokiem, ten bierze z waszego!"],
]
const QUEUE_WON := [
	["Pani Jadwiga", "Obserwuję panią od rana. Tylu odprawionych i ani jeden ziemniak się nie obił."],
	["Gienia", "Dwa się obiły. Pójdą na placki."],
	["Pani Jadwiga", "Dziesięć lat robi pani w Kole Gospodyń sałatkę. Pora na zadania specjalne. Zebrania w czwartki, kondycja we wtorki."],
	["Gienia", "Papieru dostałam jedną girlandę. Nosiłam ją na szyi jak medal. Ładniejszego nie miałam, bo tamten też przepadł u Buraka."],
]

# --- Cisza nocna ---------------------------------------------------------------------

const NOISE := [
	["Szewc Mietek", "Pani Gieniu, trzecia noc bez spania. DJ Sebix zrobił na podwórku dyskotekę. Żona przez sen tańczy makarenę."],
	["Gienia", "Sebix? Ten chudy, co w środy bierze jednego pora na fakturę?"],
	["Szewc Mietek", "Ten sam. Ma pani coś do uszu? Watę, wosk, cokolwiek. Cała klatka B prosi.",
		["„Bierzcie, sąsiedzi. Rozliczymy się w niebie.”  +10 respektu", "„Wata po dwadzieścia. Noc jest długa.”  +20 zł"]],
]
const NOISE_GIFT := [
	["Szewc Mietek", "Klatka B pani tego nie zapomni. O ile się kiedyś wyśpi."],
	["Gienia", "O dwudziestej drugiej jest cisza nocna. O dwudziestej drugiej pięć jestem ja."],
]
const NOISE_SOLD := [
	["Szewc Mietek", "Drogo, ale przynajmniej pani nie usłyszy, jak narzekam."],
	["Gienia", "O dwudziestej drugiej jest cisza nocna. O dwudziestej drugiej pięć jestem ja."],
]
const YARD := [
	["Gienia", "To podwórko znam od sześćdziesiątego dziewiątego. Tu trzepałam dywany. Tu Halina poznała męża i tu go też zgubiła."],
	["Gienia", "Na tym trzepaku wyrosło pół reprezentacji powiatu. Dzisiaj wisi na nim laser."],
	["Gienia", "Trzy kolumny. Nie lubię, jak mi buczy w kolanie coś, czego nie znam."],
]
const SEBIX_TALK := [
	[SEBIX, "Joł, joł, joł! Kto wpuścił babcię na parkiet?"],
	["Gienia", "Pora brałeś na fakturę, a za hałas nie płacisz."],
	[SEBIX, "To jest drop, pani Gieniu! Tego się nie wycisza. To się CZUJE!"],
	["Gienia", "Ja czuję kolano. A ono mówi, że idzie burza."],
]
const SEBIX_BEATEN := [
	[SEBIX, "Ale pani ma flow... To Baron kazał grać. Ludzie mieli się wyprowadzić, a on kupuje mieszkania. Hurtem."],
	["Gienia", "Hurtem to on dostanie pietruszki. Wyłączaj, dziecko, i do domu. Jutro środa, por czeka."],
]
const YARD_END := [
	["Gienia", "I cisza. Słychać, jak komuś pyrka rosół i jak Mietek chrapie na drugim piętrze."],
	["Gienia", "Pytają mnie, po co mi to w tym wieku. A ja pytam, w którym byłoby lepiej."],
	["Gienia", "Osiemnastkę miałam na bieżni, trzydziestkę prawie w kolejce. Siedemdziesiąt trzy to nie wiek. To mój numer."],
	["Gienia", "Jutro poszukam Barona Buraka. Ma moją pralkę."],
]

const BARKS := {
	&"hop": ["Hop!", "Jak przez kałużę.", "I nawet spódnicy nie trzeba trzymać."],
	&"trip": ["Kostka! Ta sama!", "Płotek, a jakby drzewo.", "Przepraszam pana płotka."],
	&"walker": ["Chodzik! Do nogi!", "No jedź, nie wstydź się.", "Taksówka z przychodni."],
	&"jar": ["Pani Gieniu, łapie pani rosół!", "Rosołek leci! Z makaronem!", "Niech pani zje, bo pani zmizerniała!"],
	&"slip": ["Uwaga, mokra podłoga.", "Korona się nie rozmoczyła?", "Śliskie to panowanie."],
	&"wet": ["Trwałą miałam robić w piątek!", "Zimna! Jak w Jastarni."],
	&"stop": ["Pan tu nie stał!", "Na koniec. Tam, gdzie kończy się miasto.", "Kolejka to nie sugestia.", "Lista jest? Jest. Pan na niej jest? Nie."],
	&"slipped": ["Wszedł! Bokiem! Widziały panie?", "Ja mu tę rolkę policzę."],
	&"beat": ["Raz, dwa, w kolano!", "Mam to w biodrze. W tym nowym.", "Tak się trzepało w siedemdziesiątym piątym."],
	&"speaker": ["Jedna mniej. Już słyszę własne myśli.", "Reklamacja głośnika uwzględniona."],
	&"rush": ["Autobus nie poczeka!", "Przejście dla pieszych!"],
}
## What queue-jumpers have to say for themselves.
const EXCUSES := ["Ja tylko zapytać!", "Ja tu stałem!", "Ja po chorobie!", "Mnie zajęto miejsce!", "Ja z polecenia!", "Tylko jedną rolkę!", "Ja byłem przed panią!", "Mam zwolnienie!", "Ja na chwilkę!"]

## The page after each chapter: title, name of the page, what is left of it.
const PAGES := {
	&"medal": ["REKORD POWIATU", "Album Gieni · 1971 · „Numer 73”", "Za zdjęciem z podium: koperta „na czarną godzinę”.",
			"Przypomniany ruch: „Pośpiech na autobus”. Lekki cios w sprincie.", "Następny dzień"],
	&"jars": ["WODA WRÓCIŁA", "Album Gieni · dzisiaj · „Słoiki zwrotne”", "Korona z papryki poszła na leczo dla całej alejki.",
			"Kto zakręcał kurek, już odkręca. Za darmo.", "Następna karta albumu"],
	&"paper": ["KOLEJKA OBRONIONA", "Album Gieni · 1981 · „Pan tu nie stał!”", "W kieszeni starego kożucha leżały zaskórniaki.",
			"Siatka z ziemniakami wisi teraz na chodziku.", "Następny dzień"],
	&"quiet": ["CISZA NOCNA", "Album Gieni · dzisiaj · ostatnia karta na razie", "Klatka B śpi. Mietek chrapie w rytmie disco.",
			"Trop: Baron Burak skupuje mieszkania. I ma talon na pralkę.", ""],
}
## What the notebook says about the case in hand.
const NOTES := {
	&"race": "Album otwarty na stronie: stadion Kolejarza, 1971.",
	&"medal": "Na odwrocie zdjęcia: „Pralka u Buraka”. Podkreślone dwa razy.",
	&"errand": "Działki Jutrzenka: ktoś zakręcił zawór i kasuje za wodę.",
	&"plots": "Działki Jutrzenka: rozpędzić inkasentów, dojść do zaworu.",
	&"king": "Zygmunt III Wąż. Moknie tak samo jak wszyscy, a potem się ślizga.",
	&"jars": "Faktury dla króla wypisywał Baron. Mój numer.",
	&"queue": "Album otwarty na stronie: kolejka pod Społem, 1981.",
	&"paper": "Koło Gospodyń: czwartki zebranie, wtorki kondycja.",
	&"noise": "Podwórko klatki B: DJ Sebix, trzecia noc bez przerwy.",
	&"yard": "Trzy kolumny do uciszenia. Potem realizator.",
	&"sebix": "Sebix bije w rytmie. Kto trzepał dywany, ten rytm zna.",
	&"quiet": "Baron Burak skupuje mieszkania po hałasie. Szukać hurtu.",
}
