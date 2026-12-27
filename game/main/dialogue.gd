extends RefCounted
## Dialogue of "Awantura o pietruszkę". Lines are [speaker, text] or
## [speaker, text, [answers]].

const ORDER := [
	["Pani Halina", "Dzień dobry, pani Gieniu! Pęczek pietruszki poproszę. Tylko świeżej, bo do rosołu."],
	["Gienia", "U mnie, pani Halinko, pietruszka stoi na baczność. Trzy złote się należy."],
	["Pani Halina", "Proszę. A pani widziała, co się dzieje na parkingu? Pół nocy ktoś tam skrzynki przerzucał.",
		["Zapytać o tę nocną dostawę", "Życzyć smacznego rosołu"]],
]
const TIP := [
	["Pani Halina", "Zza garaży wozili! Tam jest furtka, między siedemdziesiątką trójką a resztą. Wcale jej nie zamykają."],
	["Gienia", "Furtka, powiada pani. A zatem wchodzi się im za plecy. Bardzo ciekawe."],
]
const NO_TIP := [
	["Gienia", "Smacznego, pani Halinko. I proszę nie solić przed czasem."],
]
const THREAT := [
	["Człowiek Kartelu", "Ładny warzywniak, babciu. Szkoda by było, jakby się komuś rozsypał."],
	["Gienia", "Rozsypał to się panu but. Pan kupuje czy pan ogląda?"],
	["Człowiek Kartelu", "Od dzisiaj każdy sklep na osiedlu płaci za ochronę. Dwie stówy tygodniowo. Pozdrowienia od Barona Buraka.",
		["„Nie podskakuj, bo cię przestawię jak ceny pietruszki.”", "„Ja w twoim wieku z trzema siatkami do domu biegłam!”"]],
	["Człowiek Kartelu", "Pożałuje pani. Czekamy na parkingu. Do rana."],
]
const CLOSING := [
	["Gienia", "Ziemniaki po cztery złote, sprawiedliwość gratis."],
	["Gienia", "Czterdzieści lat ta szafa w piwnicy stała zamknięta. Zobaczymy, czy dres jeszcze pasuje."],
]
const NOT_DRESSED := [
	["Gienia", "W fartuchu na akcję? Co by dziewczyny z Koła powiedziały. Najpierw dres."],
]
const DRESSED := [
	["Gienia", "Leży jak ulał. Torebka do zwarcia, laska na dystans. Kolana pamiętają."],
	["Gienia", "Mogę się rozgrzać na manekinie. Albo od razu wyjść tylnymi drzwiami."],
]
const BOSS := [
	["Janusz Beton", "Parking strzeżony. Dwa złote za godzinę. Emeryci cztery."],
	["Gienia", "Młody, ja rozgrzewkę robiłam, zanim się urodziłeś."],
	["Janusz Beton", "Ja tu beton wylewałem własnymi rękami! Przejdę przez panią jak przez szlaban!"],
	["Gienia", "Kolano mnie boli, ale ciebie zaraz będzie bardziej."],
]
const BOSS_BEATEN := [
	["Janusz Beton", "Kto... kto panią trenował?"],
	["Gienia", "Koło Gospodyń Specjalnych, rocznik siedemdziesiąty pierwszy. A teraz mów, gdzie znajdę Barona Buraka."],
	["Janusz Beton", "Nikt go nie widział. Tylko faktury przychodzą. Wszystkie z numerem siedemdziesiąt trzy."],
	["Gienia", "Mój numer. No to mamy o czym rozmawiać. Ale najpierw rosół, bo mi się gotuje."],
]
const MORNING_AFTER := [
	["Pani Halina", "Pani Gieniu, słyszała pani? Ktoś w nocy wymiótł całe to towarzystwo z parkingu!"],
	["Gienia", "Coś takiego. Ja o dziewiątej już spałam."],
	["Pani Halina", "Sąsiedzi się złożyli dla tego kogoś. Siedemdziesiąt trzy złote. Tylko nie wiadomo, komu oddać."],
	["Gienia", "Proszę zostawić na ladzie. Ja przekażę."],
]

# --- "Dwie w cenie jednej" -----------------------------------------------------

const COBBLER := [
	["Szewc Mietek", "Dzień dobry, pani Gieniu. Ja po swoją partię ziemniaków. Trzydzieści złotych, jak w zeszycie."],
	["Gienia", "Odłożone, panie Mietku. A co pan taki markotny?"],
	["Szewc Mietek", "Dwa żuki pod sklepem i jedna faktura. Numer siedemdziesiąt trzy! Kopia wisi na budce na parkingu, tylko patrol tam chodzi i nasłuchuje."],
	["Szewc Mietek", "Opuści pani dziesiątkę, to do wieczora podkleję pani trampki filcem.",
		["„Dwadzieścia i podklejamy trampki.”", "„Trzydzieści, jak w zeszycie.”"]],
]
const COBBLER_DISCOUNT := [
	["Szewc Mietek", "Będą ciche jak kot na dywanie. Tylko proszę nie biegać, bo sprint słychać nawet w filcu."],
	["Gienia", "Biegać? W moim wieku? Najwyżej za autobusem."],
]
const COBBLER_FULL := [
	["Szewc Mietek", "Cena to cena. A ślusarz Zenek za dziesięć złotych okuwa laski metalem. Taka końcówka niejedną kratę podważy."],
	["Gienia", "Mam to w zeszycie. Pomyślę, zanim zamknę."],
]
const CLOSING_SECOND := [
	["Gienia", "Ziemniaki mogę kupić dwa razy. Tych samych to już nie."],
]
const STILL_OPEN := [
	["Gienia", "Sklep otwarty, a ja na parking? Najpierw zamknę, potem interwencja."],
]
const GRATE_SHUT := [
	["Gienia", "Krata siedzi mocno. Drewnianą laską jej nie ruszę, przydałoby się metalowe okucie."],
]
const RECEIPT := [
	["Gienia", "Numer siedemdziesiąt trzy i moje własne pismo. Ktoś kasuje dwa razy za tę samą skrzynkę."],
	["Gienia", "Przez kalkę. Kopię wepnę do zeszytu. Po oryginał pójdę na bazar."],
]

const SISTERS := [
	["Danka Rabat", "Kasa zamknięta, złotko. Chyba że na promocję..."],
	["Baśka Gratis", "...dwie w cenie jednej! Siostra przytrzyma..."],
	["Danka Rabat", "...a siostra skasuje."],
	["Gienia", "Dwie za jedną? Ja nawet jednej nie zamawiałam!"],
	["Baśka Gratis", "Danka, ona chyba nie ma karty stałego klienta!"],
]
const SISTERS_BEATEN := [
	["Danka Rabat", "Klucze od budki mamy..."],
	["Baśka Gratis", "...po jednym. Żeby żadna nie podbierała."],
	["Gienia", "Dwa klucze w cenie jednego. Pierwsza uczciwa promocja na tym bazarze."],
]

const CASHIER := [
	["Kasjerka", "Pani z reklamacją? Przyjmujemy w soboty. Od ósmej do ósmej pięć."],
	["Gienia", "Zdążymy. Tu jest kopia faktury numer 73. Proszę mi dać oryginał."],
	["Kasjerka", "Jedna skrzynka, dwie wpłaty… Zatrzymam kopię. Tu ma pani zwrot i oryginał."],
	["Gienia", "A ten ślad pod spodem?"],
	["Kasjerka", "Pieczątka odbiorcy. Proszę odgiąć róg."],
]
const LEAD := [
	["Gienia", "Siedemnastka. Przecież tam Halina hoduje ogórki. Od kiedy bierze je ode mnie?"],
]

# --- Saturday ------------------------------------------------------------------

const CZESLAW := [
	["Pan Czesław", "Poproszę ziemniaki, które nie pamiętają poprzedniego sezonu."],
	["Gienia", "To pan szuka archeologa. A na rosół jak zwykle?"],
	["Pan Czesław", "Włoszczyznę na niedzielny rosół. Trzydzieści złotych, jak co sobotę."],
	["Pan Czesław", "Trzydzieści lat woziłem ludzi siedemdziesiątką trójką. Nikt mnie nie dogonił. Raz tylko jedna dziewczyna. Na piechotę."],
	["Gienia", "Coś takiego. Widocznie jej się spieszyło."],
	["Gienia", "Panie Czesławie, w zeszłym tygodniu waga policzyła panu dwa złote za dużo. Pan nie zauważył. Ja tak.",
		["„Oddaję dwa złote. Uczciwość nie waży.”  28 zł", "„Dołożę selera i sprzedam większą siatkę.”  35 zł"]],
]
const CZESLAW_HONEST := [
	["Pan Czesław", "Dwa złote! Człowiek jeździł trzydzieści lat i nikt mu reszty nie wydał. Proszę, moja stara karta przejazdowa."],
	["Pan Czesław", "Otwiera wszystko, co kolejowe. Kratę przy torach na bazarze też."],
	["Gienia", "A co pan robił przy torach na bazarze?"],
	["Pan Czesław", "Skracałem trasę, pani Gieniu. Skracałem trasę."],
]
const CZESLAW_CRATE := [
	["Pan Czesław", "Z selerem? A niech będzie. Tylko skrzynki już nie udźwignę, kręgosłup. Solidna, po pomarańczach. Zostawię pani."],
	["Gienia", "Niech stoi. W moim wieku dobrze wiedzieć, gdzie się schować."],
]
const CLOSING_SATURDAY := [
	["Gienia", "W sobotę do trzynastej. Bazar pod wiaduktem też już zamknięty. Kasa tam podobno pracuje dalej."],
]
const MARKET := [
	["Gienia", "Bazar pod wiaduktem. W dzień czosnek i rajstopy, w nocy podwójne faktury."],
	["Gienia", "Brama. Dwóch pilnuje i żaden nie usiadł. Od razu widać, że nie stąd."],
	["Gienia", "Między straganami jest luka. Trzeci chodzi w kółko z latarką. Kto chodzi w kółko, ten co chwilę stoi tyłem."],
	["Gienia", "I krata przy torach. Jak jedzie nocny, nikt nic nie słyszy. Tylko nie należy przy tym stać na szynach."],
]
const RAILS_SHUT := [
	["Gienia", "Zamek kolejowy. Na kartę albo na coś metalowego. Drewniana laska tu nie wystarczy."],
]
const SISTERS_BEHIND := [
	["Danka Rabat", "...i jeszcze raz siedemdziesiąt trzy. Dwa razy to samo, a jak ładnie wygląda."],
	["Baśka Gratis", "Danka, a czemu tu pachnie rosołem?"],
	["Gienia", "Dobry wieczór. Paragonik poproszę."],
	["Danka Rabat", "Matko! Kto panią wpuścił?"],
	["Gienia", "Państwa ochrona. Odwróciła się plecami, to weszłam."],
]
const SISTERS_TRACKS := [
	["Baśka Gratis", "Danka! Ktoś wyszedł z torów!"],
	["Danka Rabat", "Tamtędy się nie chodzi! Tam jeździ pociąg!"],
	["Gienia", "Cztery minuty spóźnienia miał. Zdążyłam."],
	["Baśka Gratis", "Ale promocja jest tylko dla klientów z przodu!"],
	["Gienia", "To ja wezmę koszyk."],
]

const BARKS := {
	&"counter": ["Szybciej, bo mi się rosół gotuje!", "Refleks jak w siedemdziesiątym pierwszym.", "Za wolno, młody."],
	&"beaten": ["Emerytura mała, ale ambicje duże.", "Następny do kasy proszę.", "Reklamacji nie uwzględniam.", "Myślałeś, że to zwykły warzywniak?"],
	&"noticed": ["No i masz. Kolano strzyknęło.", "Dobry wieczór. Ja tylko po kwit.", "Jaka głośna ta młodzież."],
	&"surprise": ["Dobry wieczór. Paragonik?"],
	&"crate": ["Skrzynka. Nikt tu nic nie sprząta.", "Ta skrzynka tu była? Pewnie była.", "Skrzynka w trampkach. Muszę się wyspać."],
	&"train": ["Bilet mam ulgowy!", "Siedemdziesiąt trójka też nie czekała.", "Nie na torach, Gienia, nie na torach!"],
	&"crash": ["Szlaban był pierwszy.", "Beton na beton. Ładnie."],
	&"throw": ["Zwrot towaru!", "Makulatura w środy.", "W siedemdziesiątym trzecim rzucałam oszczepem.", "Proszę nie blokować alejki."],
	&"bell": ["Dzwonisz po posiłki czy po rozum?"],
	&"danka_alone": ["Baśka! Nie zostawiaj mnie z pełną ceną!"],
	&"baska_alone": ["Danka! A kto teraz dokończy za mnie..."],
	&"soup": ["Rosół. Jedyny legalny doping."],
}
