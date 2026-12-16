# Tally Trail – alles voor App Store Connect

Dit bestand bevat wat je in App Store Connect invult om Tally Trail in te dienen: eerst de algemene velden, dan per taal de vijf tekstvelden. Kopieer elk veld uit het codeblok; dan blijven regelovergangen en tekens intact.

## Eerst controleren: aannames

De teksten noemen alleen wat nu in de app zit (build 2 op TestFlight plus de vertalingen). Controleer dit voordat je indient:

1. De app is gratis en toont advertenties. De aankoop "Verwijder advertenties" zit er nog niet in en wordt daarom nergens genoemd. Komt die erbij (fase 5), dan moet er één zin bij in elke beschrijving.
2. Elke dag drie borden: makkelijk 4×4, gemiddeld 5×5, moeilijk 6×6.
3. Dagreeks, archief met eerdere dagen, eindeloze oefenlevels, hints, ongedaan maken, tot drie sterren, delen zonder spoilers.
4. Er worden geen aantallen levels of dagen genoemd.
5. De herinneringsmelding (fase 6) bestaat nog niet en wordt niet genoemd.

## Algemene velden

| Veld in App Store Connect | Invullen |
| --- | --- |
| Bundle ID | `nl.thomdewit.tallytrail` |
| SKU | vrij te kiezen, bijvoorbeeld `tallytrail-ios` |
| Primaire taal | Engels (VS) |
| Primaire categorie | Games, met subcategorieën Puzzel en Bord |
| Secundaire categorie | geen, of Onderwijs als je op "rekenen" gevonden wilt worden |
| Prijs | Gratis |
| Beschikbaarheid | Alle landen en regio's |
| Leeftijdsclassificatie | Beantwoord alle inhoudsvragen met "Geen". Bij de vraag over advertenties: ja, de app toont advertenties. Verwachte uitkomst: 4+. |
| Copyright | `2026` gevolgd door je eigen naam of bedrijfsnaam |
| Ondersteunings-URL | verplicht; een pagina of e-mailpagina van jou |
| Marketing-URL | `https://thomdewit05-design.github.io/` – nodig: AdMob zoekt `app-ads.txt` op de website uit dit veld, niet op de Support-URL |
| URL privacybeleid | verplicht, omdat de app advertenties toont; regel jij zelf |
| Exportnaleving | al geregeld in de app (geen eigen encryptie); er komt geen vraag meer |
| Inhoudsrechten | de app bevat geen inhoud van derden |
| Advertentie-ID (IDFA) | ja, de app gebruikt de trackingvraag van Apple voor advertenties |
| Aanmeldgegevens voor review | niet nodig: de app heeft geen account of login |

### Opmerking voor App Review (in het Engels, zo te plakken)

```
Tally Trail needs no account or login. The first launch shows a short playable tutorial of three small boards.
After the tutorial the app asks for ad consent and then shows Apple's tracking permission prompt.
Ads: a banner under the board from the fourth board on, an interstitial after some finished boards, and rewarded videos that only start when the player taps a button (extra hint, extra undos, restore streak, open an older archive day).
All game content is generated on the device. There is no user-generated content and no server.
```

### Antwoord op Guideline 2.1 (Information Needed)

Apple vroeg na de eerste indiening (december 2026) om meer informatie. Geen nieuwe build nodig. Stuur dit antwoord via "Reply" bij het bericht van Apple, met een schermopname als bijlage, en plak dezelfde tekst in App Review Information > Notes.

Schermopname: maak hem op een echte iPhone met de ingediende build. Start de opname voordat je de app opent. Laat zien: startscherm, een dagelijks bord tot het resultaat, ongedaan maken, een hint, een oefenlevel, het archief en de instellingen.

Controleer vooraf: punt 7 klopt alleen zolang er geen aankoop aan de versie is gekoppeld, en "4+" moet gelijk zijn aan de leeftijdsclassificatie.

```
Hello,

Thank you for reviewing Tally Trail. Here is the requested information. A screen recording from a physical iPhone is attached.

1. Screen recording
Attached. It starts with launching the app and shows the home screen, a daily board played to the result screen, undo, a hint, a practice level, the archive and the settings screen. The app has no account registration or login, no user-generated content and no paid content.

2. Purpose and target audience
Tally Trail is a casual number puzzle for a general audience (ages 4+), aimed at people who enjoy short daily logic and mental arithmetic puzzles. The player sees a grid of digit tiles and a row of target numbers, and draws a path over neighbouring tiles so that the digits add up to one of the targets. A board is solved when all tiles are cleared. The app offers three new boards every day (easy 4x4, medium 5x5, hard 6x6), a day streak, an archive of earlier days and endless practice levels. Its value is a short, relaxing daily brain exercise that can be played offline.

3. Setup and access
No setup, account or login is needed. On first launch a short playable tutorial explains the rules. After that the home screen shows today's three boards, Practice, Archive and Statistics. To play: tap or drag across neighbouring tiles to build a path; the running sum is shown above the board; release (or tap the last tile again) to submit. All progress is stored locally on the device.

4. External services
- Google Mobile Ads SDK (AdMob): banner, interstitial and rewarded ads.
- Google User Messaging Platform (UMP): consent message where required, followed by the App Tracking Transparency prompt.
The app uses no other external services: no backend, no analytics service, no authentication service, no payment processor and no AI service. Puzzles are generated on the device.

5. Regional differences
The app works the same in all regions where it is available. The only difference is that users in regions where consent is legally required (for example the EEA and the UK) see Google's consent message before ads are shown. The app is localized in 16 languages; gameplay is identical in every language.

6. Regulated industry or third-party material
Not applicable. The app does not operate in a regulated industry and contains no third-party protected material. The game design, puzzles and artwork are original.

7. In-App Purchase
This version does not contain any In-App Purchase. The app is free and supported by ads. Rewarded ads are optional and only start when the user taps a button (extra hint, extra undos, restoring a streak, opening an older archive day).

Kind regards,
Thom
```

### Privacylabels ("App-privacy")

De app zelf verzamelt niets en slaat alles lokaal op. De advertentie-SDK van Google verzamelt wel gegevens. Volgens Googles eigen opgave voor de Mobile Ads SDK (versie 13.12, gelezen op 10 december 2026) vul je in:

| Gegevenstype | Verzameld | Doel | Gekoppeld aan gebruiker | Gebruikt voor tracking |
| --- | --- | --- | --- | --- |
| Locatie: globale locatie (uit IP-adres) | ja | Advertenties van derden, analyse | ja | ja |
| Identificatoren: apparaat-ID | ja | Advertenties van derden, analyse | ja | ja |
| Gebruiksgegevens: productinteractie | ja | Advertenties van derden, analyse | ja | ja |
| Gebruiksgegevens: advertentiegegevens | ja | Advertenties van derden, analyse | ja | ja |
| Diagnostiek: crashgegevens | ja | Analyse, advertenties van derden | nee | nee |
| Diagnostiek: prestatiegegevens | ja | Analyse, advertenties van derden | ja | ja |

Dit is mijn vertaling van Googles tekst naar de vragen van Apple; de kolommen "gekoppeld" en "tracking" zijn mijn inschatting. Loop ze na met Googles pagina "Data disclosure" voor iOS voordat je ze opslaat. Jij bent als ontwikkelaar verantwoordelijk voor deze labels.

### Schermafbeeldingen

Verplicht: iPhone 6,9 inch (1320 × 2868 of 1290 × 2796 pixels), minimaal één en maximaal tien per taal. Omdat de app ook op iPad draait, zijn ook iPad-schermafbeeldingen van 13 inch verplicht (2064 × 2752 pixels). Zonder eigen set per taal gebruikt Apple de Engelse. De schermafbeeldingen uit de testruns (map `ui-test-output` bij de GitHub-run) zijn van een iPhone 17 Pro en hebben niet dit formaat; teksten óp de schermafbeeldingen zitten niet in dit bestand.

### Vóór je op "Indienen" drukt

- Kies de build in het onderdeel "Build" (nu build 2; na de vertalingen komt build 3).
- De echte AdMob-ID's staan in de app (`TallyTrail/Ads/AdUnitIDs.plist` en de build-instelling `ADMOB_APP_ID`). TestFlight-builds tonen bewust testadvertenties; alleen de versie uit de App Store toont echte.
- Fase 5 (aankoop) en fase 6 (afwerking, definitief icoon) zijn nog niet gedaan.

## Zoekwoorden: waar de keuzes vandaan komen

Bekeken in de App Store: Number Sums (Easybrain, "Numbers game for sharp minds"), Number Sum – Math Puzzle Game, Sum Fun – Number Strategy Game, Path: Daily Number Puzzle, Zip Game: Number Path Puzzle, PathSum en MathPath. Het genre gebruikt vooral: number, sum, math, puzzle, path, daily, brain, logic. De niche "number sums" is vol; "daily" plus "path" is specifieker en past bij wat Tally Trail onderscheidt: drie borden per dag en een dagreeks. Er staan geen namen van andere apps in de zoekwoorden.

Engels (VK) en Spaans (Mexico) hebben bewust een andere ondertitel en andere zoekwoorden dan Engels (VS) en Spaans (Spanje): de App Store indexeert ze mee in andere landen, dus samen dekken ze meer zoektermen. Voeg die twee talen toe in App Store Connect, ook al heeft de app er geen aparte vertaling voor.

## Teksten per taal

Limieten: naam 30, ondertitel 30, zoekwoorden 100, promotietekst 170, beschrijving 4.000 tekens. De aantallen hieronder zijn met een script geteld.


### Engels (VS) – `en-US`

| Veld | Tekens |
| --- | --- |
| Naam | 26 / 30 |
| Ondertitel | 26 / 30 |
| Zoekwoorden | 100 / 100 |
| Promotietekst | 127 / 170 |
| Beschrijving | 852 / 4000 |

Naam:

```
Tally Trail: Number Puzzle
```

Ondertitel:

```
Daily math sums brain game
```

Zoekwoorden:

```
path,add,logic,grid,streak,digit,connect,target,addition,relax,mind,teaser,arithmetic,link,calm,tile
```

Promotietekst:

```
Drag a path over the number tiles until it adds up to a target. Three fresh boards every day, and a streak that grows with you.
```

Beschrijving:

```
Drag a path across the number tiles so it adds up to a target. Hit every target and the board is empty.

Tally Trail is a calm daily number puzzle for anyone who enjoys a few minutes of mental arithmetic. No timer and no rush: just you, a grid of digits and a row of targets.

HOW IT WORKS
• Draw a path over neighboring tiles. The running sum shows as you go.
• Does the sum match a target? The tiles disappear and the target is crossed off.
• Clear the whole board and earn up to three stars.

WHY YOU'LL LIKE IT
• Three new boards every day: easy 4×4, medium 5×5 and hard 6×6.
• A day streak that grows each day you play.
• An archive of earlier days and endless practice levels.
• Hints and undo for when you get stuck.
• Share your result without spoilers.

Tally Trail is free to play and shows ads.

Download Tally Trail and start today's trail.
```


### Engels (VK) – `en-GB`

| Veld | Tekens |
| --- | --- |
| Naam | 26 / 30 |
| Ondertitel | 25 / 30 |
| Zoekwoorden | 100 / 100 |
| Promotietekst | 130 / 170 |
| Beschrijving | 852 / 4000 |

Naam:

```
Tally Trail: Number Puzzle
```

Ondertitel:

```
Add up paths, daily logic
```

Zoekwoorden:

```
maths,sum,brain,grid,streak,digit,connect,target,addition,teaser,mental,arithmetic,relax,total,swipe
```

Promotietekst:

```
Trace a path across the number tiles until it adds up to a target. Three fresh boards every day, and a streak that grows with you.
```

Beschrijving: dezelfde als Engels (VS) (`en-US`).


### Nederlands – `nl-NL`

| Veld | Tekens |
| --- | --- |
| Naam | 25 / 30 |
| Ondertitel | 30 / 30 |
| Zoekwoorden | 95 / 100 |
| Promotietekst | 129 / 170 |
| Beschrijving | 966 / 4000 |

Naam:

```
Tally Trail: Cijferpuzzel
```

Ondertitel:

```
Dagelijks optellen en puzzelen
```

Zoekwoorden:

```
som,rekenen,getal,breinbreker,hersenkraker,logica,reeks,pad,doel,hoofdrekenen,ontspannen,raster
```

Promotietekst:

```
Sleep een pad over de cijfertegels tot de som een doelgetal raakt. Elke dag drie nieuwe borden en een reeks die met je meegroeit.
```

Beschrijving:

```
Sleep een pad over de cijfertegels zodat de som precies een doelgetal is. Raak elk doel en het bord is leeg.

Tally Trail is een rustige dagelijkse cijferpuzzel voor iedereen die graag een paar minuten hoofdrekent. Geen klok en geen haast: alleen jij, een raster met cijfers en een rij doelgetallen.

ZO WERKT HET
• Trek een pad over tegels die naast elkaar liggen. De som loopt mee terwijl je sleept.
• Klopt de som met een doelgetal? Dan verdwijnen de tegels en wordt het doel afgestreept.
• Maak het hele bord leeg en verdien tot drie sterren.

DAAROM IS HET FIJN
• Elke dag drie nieuwe borden: makkelijk 4×4, gemiddeld 5×5 en moeilijk 6×6.
• Een dagreeks die groeit met elke dag dat je speelt.
• Een archief met eerdere dagen en eindeloos veel oefenlevels.
• Hints en ongedaan maken voor als je vastloopt.
• Deel je uitslag zonder iets te verklappen.

Tally Trail is gratis te spelen en toont advertenties.

Download Tally Trail en begin aan het pad van vandaag.
```


### Spaans (Spanje) – `es-ES`

| Veld | Tekens |
| --- | --- |
| Naam | 29 / 30 |
| Ondertitel | 27 / 30 |
| Zoekwoorden | 99 / 100 |
| Promotietekst | 128 / 170 |
| Beschrijving | 961 / 4000 |

Naam:

```
Tally Trail: Puzle de Números
```

Ondertitel:

```
Sumas diarias para tu mente
```

Zoekwoorden:

```
matemáticas,lógica,cálculo,camino,racha,cifras,reto,cerebro,rompecabezas,sumar,ingenio,mental,relax
```

Promotietekst:

```
Arrastra un camino por las fichas hasta que la suma dé un objetivo. Tres tableros nuevos cada día y una racha que crece contigo.
```

Beschrijving:

```
Arrastra un camino por las fichas numéricas para que la suma dé exactamente un objetivo. Acierta todos los objetivos y el tablero queda vacío.

Tally Trail es un puzle diario de números, tranquilo, para quien disfruta de unos minutos de cálculo mental. Sin reloj y sin prisas: solo tú, una cuadrícula de cifras y una fila de objetivos.

CÓMO FUNCIONA
• Traza un camino por fichas vecinas. La suma se actualiza mientras arrastras.
• ¿La suma coincide con un objetivo? Las fichas desaparecen y el objetivo queda tachado.
• Vacía todo el tablero y consigue hasta tres estrellas.

POR QUÉ TE GUSTARÁ
• Tres tableros nuevos cada día: fácil 4×4, medio 5×5 y difícil 6×6.
• Una racha de días que crece cada día que juegas.
• Un archivo con días anteriores y niveles de práctica sin fin.
• Pistas y deshacer para cuando te atasques.
• Comparte tu resultado sin destripar nada.

Tally Trail es gratis y muestra anuncios.

Descarga Tally Trail y empieza el camino de hoy.
```


### Spaans (Mexico) – `es-MX`

| Veld | Tekens |
| --- | --- |
| Naam | 29 / 30 |
| Ondertitel | 25 / 30 |
| Zoekwoorden | 100 / 100 |
| Promotietekst | 128 / 170 |
| Beschrijving | 961 / 4000 |

Naam:

```
Tally Trail: Juego de Números
```

Ondertitel:

```
Suma caminos, reto diario
```

Zoekwoorden:

```
matemáticas,lógica,cálculo,racha,cifras,cerebro,rompecabezas,acertijo,mental,destreza,puzzle,ingenio
```

Promotietekst:

```
Arrastra un camino por las fichas hasta que la suma dé un objetivo. Tres tableros nuevos cada día y una racha que crece contigo.
```

Beschrijving: dezelfde als Spaans (Spanje) (`es-ES`).


### Frans – `fr-FR`

| Veld | Tekens |
| --- | --- |
| Naam | 28 / 30 |
| Ondertitel | 29 / 30 |
| Zoekwoorden | 95 / 100 |
| Promotietekst | 147 / 170 |
| Beschrijving | 1060 / 4000 |

Naam:

```
Tally Trail: Jeu de Chiffres
```

Ondertitel:

```
Calcul mental et défi du jour
```

Zoekwoorden:

```
somme,addition,logique,nombres,casse-tête,réflexion,maths,chemin,série,quotidien,cerveau,puzzle
```

Promotietekst:

```
Tracez un chemin sur les tuiles jusqu’à ce que la somme atteigne une cible. Trois nouvelles grilles chaque jour et une série qui grandit avec vous.
```

Beschrijving:

```
Tracez un chemin sur les tuiles chiffrées pour que la somme tombe exactement sur une cible. Atteignez toutes les cibles et la grille est vide.

Tally Trail est un jeu de chiffres quotidien et paisible, pour celles et ceux qui aiment quelques minutes de calcul mental. Pas de chrono, pas de pression : juste vous, une grille de chiffres et une rangée de cibles.

COMMENT ÇA MARCHE
• Tracez un chemin sur des tuiles voisines. La somme s’affiche au fur et à mesure.
• La somme correspond à une cible ? Les tuiles disparaissent et la cible est barrée.
• Videz toute la grille et gagnez jusqu’à trois étoiles.

POURQUOI VOUS ALLEZ L’AIMER
• Trois nouvelles grilles chaque jour : facile 4×4, moyen 5×5 et difficile 6×6.
• Une série de jours qui s’allonge chaque jour où vous jouez.
• Des archives des jours précédents et des niveaux d’entraînement sans fin.
• Des indices et l’annulation quand vous êtes bloqué.
• Partagez votre résultat sans rien dévoiler.

Tally Trail est gratuit et affiche des publicités.

Téléchargez Tally Trail et commencez le chemin du jour.
```


### Duits – `de-DE`

| Veld | Tekens |
| --- | --- |
| Naam | 25 / 30 |
| Ondertitel | 29 / 30 |
| Zoekwoorden | 94 / 100 |
| Promotietekst | 132 / 170 |
| Beschrijving | 939 / 4000 |

Naam:

```
Tally Trail: Zahlenrätsel
```

Ondertitel:

```
Tägliches Rechnen und Knobeln
```

Zoekwoorden:

```
summe,addieren,logik,zahlen,denkspiel,gehirnjogging,mathe,pfad,serie,kopfrechnen,rätsel,puzzle
```

Promotietekst:

```
Zieh einen Pfad über die Zahlenfelder, bis die Summe ein Ziel trifft. Jeden Tag drei neue Rätsel und eine Serie, die mit dir wächst.
```

Beschrijving:

```
Zieh einen Pfad über die Zahlenfelder, sodass die Summe genau ein Ziel trifft. Triff jedes Ziel und das Feld ist leer.

Tally Trail ist ein ruhiges tägliches Zahlenrätsel für alle, die gern ein paar Minuten kopfrechnen. Keine Uhr und keine Eile: nur du, ein Gitter aus Ziffern und eine Reihe von Zielen.

SO FUNKTIONIERT ES
• Zieh einen Pfad über benachbarte Felder. Die Summe läuft beim Ziehen mit.
• Passt die Summe zu einem Ziel? Dann verschwinden die Felder und das Ziel wird durchgestrichen.
• Räum das ganze Feld ab und hol dir bis zu drei Sterne.

DARUM MACHT ES SPASS
• Jeden Tag drei neue Rätsel: leicht 4×4, mittel 5×5 und schwer 6×6.
• Eine Tagesserie, die mit jedem gespielten Tag wächst.
• Ein Archiv früherer Tage und endlose Übungslevel.
• Tipps und Rückgängig, wenn du feststeckst.
• Teile dein Ergebnis, ohne etwas zu verraten.

Tally Trail ist kostenlos und zeigt Werbung.

Lade Tally Trail und starte den Pfad von heute.
```


### Portugees (Brazilië) – `pt-BR`

| Veld | Tekens |
| --- | --- |
| Naam | 28 / 30 |
| Ondertitel | 26 / 30 |
| Zoekwoorden | 97 / 100 |
| Promotietekst | 133 / 170 |
| Beschrijving | 919 / 4000 |

Naam:

```
Tally Trail: Jogo de Números
```

Ondertitel:

```
Somas diárias para a mente
```

Zoekwoorden:

```
matemática,lógica,cálculo,caminho,sequência,quebra-cabeça,desafio,cérebro,somar,raciocínio,puzzle
```

Promotietekst:

```
Arraste um caminho pelas peças até a soma bater com um alvo. Três tabuleiros novos todos os dias e uma sequência que cresce com você.
```

Beschrijving:

```
Arraste um caminho pelas peças numeradas para que a soma dê exatamente um alvo. Acerte todos os alvos e o tabuleiro fica vazio.

Tally Trail é um jogo de números diário e tranquilo para quem gosta de alguns minutos de cálculo mental. Sem relógio e sem pressa: só você, uma grade de algarismos e uma fileira de alvos.

COMO FUNCIONA
• Trace um caminho por peças vizinhas. A soma aparece enquanto você arrasta.
• A soma bate com um alvo? As peças somem e o alvo é riscado.
• Limpe o tabuleiro inteiro e ganhe até três estrelas.

POR QUE VOCÊ VAI GOSTAR
• Três tabuleiros novos todos os dias: fácil 4×4, médio 5×5 e difícil 6×6.
• Uma sequência de dias que cresce a cada dia jogado.
• Um arquivo com os dias anteriores e níveis de prática sem fim.
• Dicas e desfazer para quando você travar.
• Compartilhe seu resultado sem spoilers.

Tally Trail é gratuito e exibe anúncios.

Baixe Tally Trail e comece o caminho de hoje.
```


### Italiaans – `it`

| Veld | Tekens |
| --- | --- |
| Naam | 28 / 30 |
| Ondertitel | 26 / 30 |
| Zoekwoorden | 98 / 100 |
| Promotietekst | 132 / 170 |
| Beschrijving | 983 / 4000 |

Naam:

```
Tally Trail: Gioco di Numeri
```

Ondertitel:

```
Somme e logica ogni giorno
```

Zoekwoorden:

```
matematica,calcolo,percorso,serie,rompicapo,sfida,cervello,addizione,cifre,puzzle,quotidiano,mente
```

Promotietekst:

```
Trascina un percorso sulle tessere finché la somma centra un obiettivo. Tre nuove griglie ogni giorno e una serie che cresce con te.
```

Beschrijving:

```
Trascina un percorso sulle tessere numerate in modo che la somma sia esattamente un obiettivo. Centra tutti gli obiettivi e la griglia è vuota.

Tally Trail è un gioco di numeri quotidiano e rilassante per chi ama qualche minuto di calcolo mentale. Niente timer e niente fretta: solo tu, una griglia di cifre e una fila di obiettivi.

COME FUNZIONA
• Traccia un percorso su tessere vicine. La somma si aggiorna mentre trascini.
• La somma coincide con un obiettivo? Le tessere spariscono e l’obiettivo viene barrato.
• Svuota tutta la griglia e ottieni fino a tre stelle.

PERCHÉ TI PIACERÀ
• Tre nuove griglie ogni giorno: facile 4×4, media 5×5 e difficile 6×6.
• Una serie di giorni che cresce ogni giorno in cui giochi.
• Un archivio dei giorni passati e livelli di allenamento senza fine.
• Suggerimenti e annulla per quando resti bloccato.
• Condividi il risultato senza svelare nulla.

Tally Trail è gratuito e mostra annunci.

Scarica Tally Trail e inizia il percorso di oggi.
```


### Russisch – `ru`

| Veld | Tekens |
| --- | --- |
| Naam | 24 / 30 |
| Ondertitel | 26 / 30 |
| Zoekwoorden | 99 / 100 |
| Promotietekst | 132 / 170 |
| Beschrijving | 848 / 4000 |

Naam:

```
Tally Trail: Головоломка
```

Ondertitel:

```
Суммы и логика каждый день
```

Zoekwoorden:

```
числа,математика,счёт,цифры,сложение,путь,серия,мозг,пазл,ежедневная,тренировка,ум,сетка,арифметика
```

Promotietekst:

```
Ведите путь по плиткам с цифрами, пока сумма не совпадёт с целью. Три новые доски каждый день и серия, которая растёт вместе с вами.
```

Beschrijving:

```
Ведите путь по плиткам с цифрами так, чтобы сумма точно совпала с целью. Закройте все цели — и доска пуста.

Tally Trail — спокойная ежедневная числовая головоломка для тех, кто любит несколько минут посчитать в уме. Без таймера и без спешки: только вы, сетка цифр и ряд целей.

КАК ЭТО РАБОТАЕТ
• Проведите путь по соседним плиткам. Сумма видна, пока вы ведёте.
• Сумма совпала с целью? Плитки исчезают, а цель зачёркивается.
• Очистите всю доску и получите до трёх звёзд.

ПОЧЕМУ ВАМ ПОНРАВИТСЯ
• Три новые доски каждый день: лёгкая 4×4, средняя 5×5 и сложная 6×6.
• Серия дней, которая растёт с каждым днём игры.
• Архив прошлых дней и бесконечные тренировочные уровни.
• Подсказки и отмена хода, если вы застряли.
• Делитесь результатом без спойлеров.

Tally Trail — бесплатная игра с рекламой.

Скачайте Tally Trail и начните сегодняшний путь.
```


### Japans – `ja`

| Veld | Tekens |
| --- | --- |
| Naam | 18 / 30 |
| Ondertitel | 13 / 30 |
| Zoekwoorden | 80 / 100 |
| Promotietekst | 54 / 170 |
| Beschrijving | 440 / 4000 |

Naam:

```
Tally Trail: 数字パズル
```

Ondertitel:

```
毎日の足し算パズルで脳トレ
```

Zoekwoorden:

```
計算,算数,ナンバー,ロジック,暇つぶし,頭の体操,合計,デイリー,ひらめき,数学,思考,なぞる,暗算,たし算,頭脳,大人,マス,ルート,目標,集中,リラックス
```

Promotietekst:

```
数字タイルをなぞって、合計を目標の数にぴったり合わせよう。毎日新しい3つの盤面と、続けるほど伸びる連続記録。
```

Beschrijving:

```
数字タイルをなぞって道を作り、合計を目標の数にぴったり合わせます。すべての目標を消せば盤面は空っぽに。

Tally Trail は、数分の暗算を楽しみたい人のための、落ち着いたデイリー数字パズルです。タイマーもなく、急ぐ必要もありません。あるのは数字のマスと目標の列だけ。

遊び方
• 隣り合うタイルをなぞって道を作ります。なぞっている間、合計が表示されます。
• 合計が目標と同じなら、タイルが消えて目標に線が引かれます。
• 盤面をすべて消して、最大3つの星を獲得しましょう。

おすすめポイント
• 毎日新しい3つの盤面：かんたん4×4、ふつう5×5、むずかしい6×6。
• 遊んだ日だけ伸びる連続記録。
• 過去の日のアーカイブと、終わりのない練習レベル。
• 行き詰まったときのヒントと「元に戻す」。
• ネタバレなしで結果を共有。

Tally Trail は無料で遊べ、広告が表示されます。

Tally Trail をダウンロードして、今日の道を始めましょう。
```


### Koreaans – `ko`

| Veld | Tekens |
| --- | --- |
| Naam | 18 / 30 |
| Ondertitel | 15 / 30 |
| Zoekwoorden | 70 / 100 |
| Promotietekst | 61 / 170 |
| Beschrijving | 475 / 4000 |

Naam:

```
Tally Trail: 숫자 퍼즐
```

Ondertitel:

```
매일 즐기는 덧셈 두뇌 게임
```

Zoekwoorden:

```
수학,계산,논리,합계,일일,연속,경로,머리,암산,훈련,넘버,퀴즈,격자,산수,집중,힐링,도전,목표,더하기,길,브레인,타일,캐주얼
```

Promotietekst:

```
숫자 타일 위로 길을 그어 합계를 목표 숫자에 딱 맞추세요. 매일 새로운 보드 3개와 함께 자라는 연속 기록.
```

Beschrijving:

```
숫자 타일 위로 길을 그어 합계를 목표 숫자에 정확히 맞추세요. 모든 목표를 맞히면 보드가 비워집니다.

Tally Trail은 몇 분간의 암산을 즐기는 분들을 위한 차분한 일일 숫자 퍼즐입니다. 타이머도 없고 서두를 필요도 없습니다. 숫자 격자와 목표 줄만 있으면 됩니다.

플레이 방법
• 이웃한 타일을 따라 길을 그으세요. 긋는 동안 합계가 표시됩니다.
• 합계가 목표와 같나요? 타일이 사라지고 목표에 줄이 그어집니다.
• 보드를 모두 비우고 별을 최대 3개까지 받으세요.

이런 점이 좋아요
• 매일 새로운 보드 3개: 쉬움 4×4, 보통 5×5, 어려움 6×6.
• 플레이한 날마다 늘어나는 연속 기록.
• 지난 날의 보관함과 끝없는 연습 레벨.
• 막혔을 때 쓰는 힌트와 실행 취소.
• 스포일러 없이 결과를 공유하세요.

Tally Trail은 무료이며 광고가 표시됩니다.

Tally Trail을 다운로드하고 오늘의 길을 시작하세요.
```


### Chinees (vereenvoudigd) – `zh-Hans`

| Veld | Tekens |
| --- | --- |
| Naam | 17 / 30 |
| Ondertitel | 11 / 30 |
| Zoekwoorden | 71 / 100 |
| Promotietekst | 46 / 170 |
| Beschrijving | 331 / 4000 |

Naam:

```
Tally Trail: 数字益智
```

Ondertitel:

```
每日加法连线，轻松练脑
```

Zoekwoorden:

```
数学,计算,逻辑,求和,休闲,烧脑,心算,解谜,挑战,方格,路径,算术,脑力,加减,数学题,智力,思维,消除,每日一题,专注,减压,口算,打卡
```

Promotietekst:

```
在数字方块上划出一条路径，让总和正好等于目标数。每天三个新棋盘，还有随你一起增长的连续天数。
```

Beschrijving:

```
在数字方块上划出一条路径，让总和正好等于目标数。完成所有目标，棋盘就清空了。

Tally Trail 是一款安静的每日数字益智游戏，适合喜欢花几分钟做心算的你。没有计时，也不用着急：只有你、一格格数字和一排目标数。

玩法
• 在相邻的方块上划出路径，划动时会显示当前总和。
• 总和等于某个目标数？方块消失，目标被划掉。
• 清空整个棋盘，最多可获得三颗星。

为什么你会喜欢
• 每天三个新棋盘：简单 4×4、中等 5×5、困难 6×6。
• 每玩一天就增长的连续天数。
• 往期棋盘和无尽的练习关卡。
• 卡住时可以用提示和撤销。
• 分享成绩，不会剧透。

Tally Trail 可免费游玩，含广告。

下载 Tally Trail，开始今天的路径。
```


### Chinees (traditioneel) – `zh-Hant`

| Veld | Tekens |
| --- | --- |
| Naam | 17 / 30 |
| Ondertitel | 11 / 30 |
| Zoekwoorden | 71 / 100 |
| Promotietekst | 46 / 170 |
| Beschrijving | 331 / 4000 |

Naam:

```
Tally Trail: 數字益智
```

Ondertitel:

```
每日加法連線，輕鬆動腦
```

Zoekwoorden:

```
數學,計算,邏輯,求和,休閒,燒腦,心算,解謎,挑戰,方格,路徑,算術,腦力,加減,數學題,智力,思維,消除,每日一題,專注,紓壓,口算,打卡
```

Promotietekst:

```
在數字方塊上劃出一條路徑，讓總和剛好等於目標數。每天三個新棋盤，還有隨你一起成長的連續天數。
```

Beschrijving:

```
在數字方塊上劃出一條路徑，讓總和剛好等於目標數。完成所有目標，棋盤就清空了。

Tally Trail 是一款安靜的每日數字益智遊戲，適合喜歡花幾分鐘做心算的你。沒有計時，也不用著急：只有你、一格格數字和一排目標數。

玩法
• 在相鄰的方塊上劃出路徑，劃動時會顯示目前總和。
• 總和等於某個目標數？方塊消失，目標被劃掉。
• 清空整個棋盤，最多可獲得三顆星。

為什麼你會喜歡
• 每天三個新棋盤：簡單 4×4、中等 5×5、困難 6×6。
• 每玩一天就增加的連續天數。
• 往期棋盤和無盡的練習關卡。
• 卡住時可以用提示和復原。
• 分享成績，不會劇透。

Tally Trail 可免費遊玩，含廣告。

下載 Tally Trail，開始今天的路徑。
```


### Hindi – `hi`

| Veld | Tekens |
| --- | --- |
| Naam | 23 / 30 |
| Ondertitel | 23 / 30 |
| Zoekwoorden | 100 / 100 |
| Promotietekst | 117 / 170 |
| Beschrijving | 859 / 4000 |

Naam:

```
Tally Trail: नंबर पहेली
```

Ondertitel:

```
रोज़ जोड़ का दिमागी खेल
```

Zoekwoorden:

```
गणित,अंक,संख्या,तर्क,योग,दैनिक,पज़ल,दिमाग,हिसाब,मैथ,लॉजिक,गिनती,जोड़ना,बुद्धि,चुनौती,मस्तिष्क,अभ्यास
```

Promotietekst:

```
अंकों की टाइलों पर रास्ता खींचें, जब तक जोड़ लक्ष्य के बराबर न हो जाए। हर दिन तीन नए बोर्ड और आपके साथ बढ़ता सिलसिला।
```

Beschrijving:

```
अंकों की टाइलों पर ऐसा रास्ता खींचें कि जोड़ ठीक लक्ष्य के बराबर हो। हर लक्ष्य पूरा करें और बोर्ड खाली हो जाएगा।

Tally Trail एक शांत दैनिक नंबर पहेली है, उन सबके लिए जिन्हें कुछ मिनट मन में हिसाब लगाना पसंद है। न टाइमर, न जल्दबाज़ी: बस आप, अंकों की एक ग्रिड और लक्ष्यों की एक पंक्ति।

कैसे खेलें
• पास-पास की टाइलों पर रास्ता खींचें। खींचते समय जोड़ दिखता रहता है।
• जोड़ किसी लक्ष्य से मिल गया? टाइलें गायब हो जाती हैं और लक्ष्य कट जाता है।
• पूरा बोर्ड खाली करें और तीन सितारे तक पाएँ।

आपको यह क्यों पसंद आएगा
• हर दिन तीन नए बोर्ड: आसान 4×4, मध्यम 5×5 और कठिन 6×6।
• दिनों का सिलसिला, जो हर खेले गए दिन के साथ बढ़ता है।
• पिछले दिनों का संग्रह और अंतहीन अभ्यास स्तर।
• अटकने पर संकेत और चाल वापस लेने की सुविधा।
• बिना कुछ बताए अपना नतीजा साझा करें।

Tally Trail मुफ़्त है और इसमें विज्ञापन दिखते हैं।

Tally Trail डाउनलोड करें और आज का रास्ता शुरू करें।
```


### Arabisch – `ar-SA`

| Veld | Tekens |
| --- | --- |
| Naam | 24 / 30 |
| Ondertitel | 19 / 30 |
| Zoekwoorden | 91 / 100 |
| Promotietekst | 103 / 170 |
| Beschrijving | 716 / 4000 |

Naam:

```
Tally Trail: لغز الأرقام
```

Ondertitel:

```
جمع يومي ولعبة ذكاء
```

Zoekwoorden:

```
رياضيات,حساب,منطق,أعداد,مجموع,تحدي,عقل,تفكير,ألغاز,مسار,تركيز,ذهن,تمرين,حسابية,شبكة,استرخاء
```

Promotietekst:

```
اسحب مسارًا فوق مربعات الأرقام حتى يساوي المجموع أحد الأهداف. ثلاثة ألواح جديدة كل يوم وسلسلة تكبر معك.
```

Beschrijving:

```
اسحب مسارًا فوق مربعات الأرقام بحيث يساوي المجموع أحد الأهداف تمامًا. أصب كل الأهداف ليصبح اللوح فارغًا.

Tally Trail لغز أرقام يومي هادئ لكل من يستمتع ببضع دقائق من الحساب الذهني. لا مؤقت ولا استعجال: أنت فقط وشبكة من الأرقام وصف من الأهداف.

طريقة اللعب
• ارسم مسارًا فوق المربعات المتجاورة. يظهر المجموع أثناء السحب.
• هل يطابق المجموع أحد الأهداف؟ تختفي المربعات ويُشطب الهدف.
• أفرغ اللوح كله واحصل على ما يصل إلى ثلاث نجوم.

لماذا ستحبها
• ثلاثة ألواح جديدة كل يوم: سهل 4×4 ومتوسط 5×5 وصعب 6×6.
• سلسلة أيام تكبر مع كل يوم تلعب فيه.
• أرشيف للأيام السابقة ومستويات تدريب بلا نهاية.
• تلميحات وتراجع عندما تتعثر.
• شارك نتيجتك دون كشف الحل.

Tally Trail مجانية وتعرض إعلانات.

نزّل Tally Trail وابدأ مسار اليوم.
```


### Indonesisch – `id`

| Veld | Tekens |
| --- | --- |
| Naam | 28 / 30 |
| Ondertitel | 29 / 30 |
| Zoekwoorden | 98 / 100 |
| Promotietekst | 130 / 170 |
| Beschrijving | 933 / 4000 |

Naam:

```
Tally Trail: Teka-teki Angka
```

Ondertitel:

```
Tebak jumlah harian asah otak
```

Zoekwoorden:

```
matematika,logika,hitung,tambah,puzzle,jalur,beruntun,tantangan,berhitung,santai,penjumlahan,kotak
```

Promotietekst:

```
Tarik jalur di atas ubin angka sampai jumlahnya pas dengan target. Tiga papan baru setiap hari dan runtutan yang tumbuh bersamamu.
```

Beschrijving:

```
Tarik jalur di atas ubin angka sehingga jumlahnya tepat sama dengan target. Capai semua target dan papan pun kosong.

Tally Trail adalah teka-teki angka harian yang tenang untuk siapa saja yang suka berhitung di kepala selama beberapa menit. Tanpa timer dan tanpa terburu-buru: hanya kamu, kotak-kotak angka, dan sebaris target.

CARA BERMAIN
• Tarik jalur melewati ubin yang bersebelahan. Jumlahnya terlihat saat kamu menarik.
• Jumlahnya cocok dengan target? Ubin menghilang dan target dicoret.
• Kosongkan seluruh papan dan raih hingga tiga bintang.

KENAPA KAMU AKAN SUKA
• Tiga papan baru setiap hari: mudah 4×4, sedang 5×5, dan sulit 6×6.
• Runtutan hari yang bertambah setiap hari kamu bermain.
• Arsip hari-hari sebelumnya dan level latihan tanpa akhir.
• Petunjuk dan urungkan saat kamu buntu.
• Bagikan hasilmu tanpa bocoran.

Tally Trail gratis dimainkan dan menampilkan iklan.

Unduh Tally Trail dan mulai jalur hari ini.
```


### Turks – `tr`

| Veld | Tekens |
| --- | --- |
| Naam | 25 / 30 |
| Ondertitel | 28 / 30 |
| Zoekwoorden | 95 / 100 |
| Promotietekst | 124 / 170 |
| Beschrijving | 850 / 4000 |

Naam:

```
Tally Trail: Sayı Bulmaca
```

Ondertitel:

```
Günlük toplama ve zeka oyunu
```

Zoekwoorden:

```
matematik,mantık,hesap,rakam,toplam,beyin,yol,seri,zihin,işlem,puzzle,akıl,egzersiz,rahatlatıcı
```

Promotietekst:

```
Rakam karolarının üzerinden bir yol çiz, toplam bir hedefi tam tuttursun. Her gün üç yeni tahta ve seninle büyüyen bir seri.
```

Beschrijving:

```
Rakam karolarının üzerinden öyle bir yol çiz ki toplam tam olarak bir hedefe eşit olsun. Bütün hedefleri tuttur, tahta boşalsın.

Tally Trail, birkaç dakika zihinden hesap yapmayı sevenler için sakin bir günlük sayı bulmacasıdır. Süre yok, acele yok: sadece sen, rakamlardan bir ızgara ve bir sıra hedef.

NASIL OYNANIR
• Komşu karoların üzerinden bir yol çiz. Çizerken toplam görünür.
• Toplam bir hedefle eşleşti mi? Karolar kaybolur ve hedefin üstü çizilir.
• Tahtayı tamamen boşalt ve en fazla üç yıldız kazan.

NEDEN SEVECEKSİN
• Her gün üç yeni tahta: kolay 4×4, orta 5×5 ve zor 6×6.
• Oynadığın her gün büyüyen bir gün serisi.
• Önceki günlerin arşivi ve sonsuz alıştırma seviyeleri.
• Takıldığında ipucu ve geri alma.
• Sonucunu ipucu vermeden paylaş.

Tally Trail ücretsizdir ve reklam gösterir.

Tally Trail'i indir ve bugünün yoluna başla.
```


## Wat hier niet in staat

- Teksten óp de schermafbeeldingen.
- "Wat is er nieuw": bij de eerste versie vraagt App Store Connect daar niet om.
- De productpagina van de aankoop "Verwijder advertenties" (komt bij fase 5).
- Het privacybeleid zelf.

## Wat niet zeker is

- Nederlands, Engels, Duits, Frans en Spaans heb ik zelf geschreven en nagelezen. De overige talen (Portugees, Italiaans, Russisch, Japans, Koreaans, Chinees, Hindi, Arabisch, Indonesisch, Turks) zijn niet door een moedertaalspreker nagelezen.
- De zoekwoorden zijn een inschatting op basis van wat het genre in de App Store gebruikt; ze zijn niet op zoekvolume getoetst.
- De naam "Tally Trail: Number Puzzle" is voor Engels geaccepteerd. Of de namen in de andere talen vrij zijn, zie je pas bij het opslaan in App Store Connect.

De teksten staan ook als gegevens in `AppStore/store_texts.py`.
