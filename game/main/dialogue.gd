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

const BARKS := {
	&"counter": ["Szybciej, bo mi się rosół gotuje!", "Refleks jak w siedemdziesiątym pierwszym.", "Za wolno, młody."],
	&"beaten": ["Emerytura mała, ale ambicje duże.", "Następny do kasy proszę.", "Reklamacji nie uwzględniam.", "Myślałeś, że to zwykły warzywniak?"],
	&"surprise": ["Dobry wieczór. Paragonik?"],
	&"crash": ["Szlaban był pierwszy.", "Beton na beton. Ładnie."],
	&"throw": ["Zwrot towaru!", "Makulatura w środy.", "W siedemdziesiątym trzecim rzucałam oszczepem.", "Proszę nie blokować alejki."],
	&"soup": ["Rosół. Jedyny legalny doping."],
}
