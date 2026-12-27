# Polecenie na następną sesję

Skopiuj całość poniżej linii i wklej jako pierwszą wiadomość w nowej sesji. Po każdej sesji to polecenie zastępujemy nowym.

---

Kontynuuj grę „Sportowa Babcia” z repozytorium https://github.com/anonimov94/SportowaBabcia. Odpowiadaj po polsku, krótko i prostym językiem. Zrób **S17: finał bazaru w budce kasjerki**.

**Zanim zaczniesz**

1. Przeczytaj `AGENTS.md`, „Punkt wznowienia” i ostatni wpis dziennika w `PLAN.md`, a w `docs/KAMPANIA.md` rozdziały „S15–S17 · Dwie w cenie jednej” i wątek Koła Gospodyń.
2. Sprawdź na GitHubie, czy PR z gałęzi `codex/s16-trzy-drogi-na-bazar` jest scalony. Jeśli tak, załóż nową gałąź od `main`. Jeśli nie, załóż ją od tamtej gałęzi i napisz w PR, że tamten trzeba scalić pierwszy.
3. Uruchom testy `market` i `bazaar`, żeby zacząć od działającej gry.

**Co ma powstać**

- Po walce z Siostrami Promocja gracz sam podchodzi do budki kasjerki i otwiera ją dwoma kluczami. Teraz sprawa kończy się od razu po rozmowie z siostrami.
- Rozmowa z kasjerką: Gienia oddaje kopię faktury i zabiera oryginał. W zeszycie odsłania się pieczątka „ROD Jutrzenka, działka 17”, która prowadzi do pani Haliny i na działki.
- Na straganie ze starociami leży zdjęcie Koła Gospodyń z młodą Gienią i Zenonem. Na odwrocie: „Gieni za ostatni wspólny garnek. B.” Gienia chowa je bez słowa. Można je pominąć.
- Podsumowanie wieczoru liczy ciosy, kontry i upadki tylko z tej sprawy. Teraz sumuje wszystkie dni.
- Jeśli wystarczy miejsca, dodaj krótkie poranne rozmowy z rozdziału „Małe dodatki”.

Teksty i szczegóły improwizuj w klimacie: Gienia jest spokojna, dowcipna i niczemu się nie dziwi. Nie pytaj mnie o projekt poziomu.

**Kiedy jest gotowe**

- Porażka z siostrami, wznowienie przed walką i wygrana działają od każdej z trzech dróg.
- Po dwukrotnym wczytaniu jest jedno rozliczenie w kasie i jeden kwit w zeszycie.
- Zapisy sprzed S17, które mają już dwa klucze albo otwarty album, wczytują się i idą dalej.
- Najpierw powstaje test, który zawodzi, potem kod. Sprawdź też kilkoma podłożonymi błędami, czy nowe testy umieją zawieść.
- Przechodzą wszystkie testy z tabeli w `README.md`, półgodzinna próba `soak` oraz przejście całej gry w pliku dla Windows (`tools/play_export.py`) i w przeglądarce (`tools/play_web.py`).
- Obejrzałeś nowe miejsca na zrzutach z `shots.gd` i poprawiłeś to, co źle wygląda.

**Na co uważać**

- Nie zmieniaj dawnych walk. Testy `boss`, `enemies`, `counter`, `defense`, `throw`, `training` i `strike` mają dawać te same dzienniki co na `main`.
- Nie używaj `SpotLight3D`, `AreaLight3D` ani `LightmapGI`, bo wersja web wycina je z grafiki. Na jeden obiekt może świecić najwyżej osiem lamp, pilnuje tego `night_test`.
- Zapowiedź każdego ciosu musi trwać dłużej niż 0,4 s.
- Muzyka ma zostać cicha. Nowe dźwięki dopisuj na końcu `tools/make_audio.py`, wtedy stare się nie zmienią.
- W gotowym pliku odwołanie do postaci, której nie ma już w grze, zamyka program bez komunikatu. Po każdej zmianie miejsca automat musi pobrać postać od nowa.
- Okna testowe uruchamiaj wyciszone i tak, by nie przejmowały klawiatury. Moich zapisów w `%APPDATA%/Godot/app_userdata/Sportowa Babcia` nie zmieniaj.

**Na koniec**

1. Zaktualizuj `PLAN.md` (stan, punkt wznowienia, wpis w dzienniku), `README.md` i `docs/KAMPANIA.md`. Zapisz uczciwie, czego nie sprawdzono.
2. Zastąp to polecenie w `docs/PROMPT.md` poleceniem na kolejną sesję.
3. Wyślij gałąź na GitHub, otwórz PR po polsku i podaj link. Nie scalaj go i nie odświeżaj publicznej strony bez mojej zgody.
4. Uruchom mi grę i napisz, co warto sprawdzić.
