# name, subtitle, keywords, promo, description (None = same as the locale named in SHARED)
L = {}
ORDER = [
    ("en-US", "Engels (VS)"), ("en-GB", "Engels (VK)"), ("nl-NL", "Nederlands"), ("es-ES", "Spaans (Spanje)"),
    ("es-MX", "Spaans (Mexico)"), ("fr-FR", "Frans"), ("de-DE", "Duits"), ("pt-BR", "Portugees (Brazilië)"),
    ("it", "Italiaans"), ("ru", "Russisch"), ("ja", "Japans"), ("ko", "Koreaans"),
    ("zh-Hans", "Chinees (vereenvoudigd)"), ("zh-Hant", "Chinees (traditioneel)"), ("hi", "Hindi"),
    ("ar-SA", "Arabisch"), ("id", "Indonesisch"), ("tr", "Turks"),
]
SHARED = {"en-GB": "en-US", "es-MX": "es-ES"}

L["en-US"] = dict(
    name="Tally Trail: Number Puzzle",
    subtitle="Daily math sums brain game",
    keywords="path,add,logic,grid,streak,digit,connect,target,addition,relax,mind,teaser,arithmetic,link,calm,tile",
    promo="Drag a path over the number tiles until it adds up to a target. Three fresh boards every day, and a streak that grows with you.",
    description="""Drag a path across the number tiles so it adds up to a target. Hit every target and the board is empty.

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

Download Tally Trail and start today's trail.""",
)
L["en-GB"] = dict(
    name="Tally Trail: Number Puzzle",
    subtitle="Add up paths, daily logic",
    keywords="maths,sum,brain,grid,streak,digit,connect,target,addition,teaser,mental,arithmetic,relax,total,swipe",
    promo="Trace a path across the number tiles until it adds up to a target. Three fresh boards every day, and a streak that grows with you.",
    description=None,
)
L["nl-NL"] = dict(
    name="Tally Trail: Cijferpuzzel",
    subtitle="Dagelijks optellen en puzzelen",
    keywords="som,rekenen,getal,breinbreker,hersenkraker,logica,reeks,pad,doel,hoofdrekenen,ontspannen,raster",
    promo="Sleep een pad over de cijfertegels tot de som een doelgetal raakt. Elke dag drie nieuwe borden en een reeks die met je meegroeit.",
    description="""Sleep een pad over de cijfertegels zodat de som precies een doelgetal is. Raak elk doel en het bord is leeg.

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

Download Tally Trail en begin aan het pad van vandaag.""",
)
L["es-ES"] = dict(
    name="Tally Trail: Puzle de Números",
    subtitle="Sumas diarias para tu mente",
    keywords="matemáticas,lógica,cálculo,camino,racha,cifras,reto,cerebro,rompecabezas,sumar,ingenio,mental,relax",
    promo="Arrastra un camino por las fichas hasta que la suma dé un objetivo. Tres tableros nuevos cada día y una racha que crece contigo.",
    description="""Arrastra un camino por las fichas numéricas para que la suma dé exactamente un objetivo. Acierta todos los objetivos y el tablero queda vacío.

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

Descarga Tally Trail y empieza el camino de hoy.""",
)
L["es-MX"] = dict(
    name="Tally Trail: Juego de Números",
    subtitle="Suma caminos, reto diario",
    keywords="matemáticas,lógica,cálculo,racha,cifras,cerebro,rompecabezas,acertijo,mental,destreza,puzzle,ingenio",
    promo="Arrastra un camino por las fichas hasta que la suma dé un objetivo. Tres tableros nuevos cada día y una racha que crece contigo.",
    description=None,
)
L["fr-FR"] = dict(
    name="Tally Trail: Jeu de Chiffres",
    subtitle="Calcul mental et défi du jour",
    keywords="somme,addition,logique,nombres,casse-tête,réflexion,maths,chemin,série,quotidien,cerveau,puzzle",
    promo="Tracez un chemin sur les tuiles jusqu’à ce que la somme atteigne une cible. Trois nouvelles grilles chaque jour et une série qui grandit avec vous.",
    description="""Tracez un chemin sur les tuiles chiffrées pour que la somme tombe exactement sur une cible. Atteignez toutes les cibles et la grille est vide.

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

Téléchargez Tally Trail et commencez le chemin du jour.""",
)
L["de-DE"] = dict(
    name="Tally Trail: Zahlenrätsel",
    subtitle="Tägliches Rechnen und Knobeln",
    keywords="summe,addieren,logik,zahlen,denkspiel,gehirnjogging,mathe,pfad,serie,kopfrechnen,rätsel,puzzle",
    promo="Zieh einen Pfad über die Zahlenfelder, bis die Summe ein Ziel trifft. Jeden Tag drei neue Rätsel und eine Serie, die mit dir wächst.",
    description="""Zieh einen Pfad über die Zahlenfelder, sodass die Summe genau ein Ziel trifft. Triff jedes Ziel und das Feld ist leer.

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

Lade Tally Trail und starte den Pfad von heute.""",
)
L["pt-BR"] = dict(
    name="Tally Trail: Jogo de Números",
    subtitle="Somas diárias para a mente",
    keywords="matemática,lógica,cálculo,caminho,sequência,quebra-cabeça,desafio,cérebro,somar,raciocínio,puzzle",
    promo="Arraste um caminho pelas peças até a soma bater com um alvo. Três tabuleiros novos todos os dias e uma sequência que cresce com você.",
    description="""Arraste um caminho pelas peças numeradas para que a soma dê exatamente um alvo. Acerte todos os alvos e o tabuleiro fica vazio.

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

Baixe Tally Trail e comece o caminho de hoje.""",
)
L["it"] = dict(
    name="Tally Trail: Gioco di Numeri",
    subtitle="Somme e logica ogni giorno",
    keywords="matematica,calcolo,percorso,serie,rompicapo,sfida,cervello,addizione,cifre,puzzle,quotidiano,mente",
    promo="Trascina un percorso sulle tessere finché la somma centra un obiettivo. Tre nuove griglie ogni giorno e una serie che cresce con te.",
    description="""Trascina un percorso sulle tessere numerate in modo che la somma sia esattamente un obiettivo. Centra tutti gli obiettivi e la griglia è vuota.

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

Scarica Tally Trail e inizia il percorso di oggi.""",
)
L["ru"] = dict(
    name="Tally Trail: Головоломка",
    subtitle="Суммы и логика каждый день",
    keywords="числа,математика,счёт,цифры,сложение,путь,серия,мозг,пазл,ежедневная,тренировка,ум,сетка,арифметика",
    promo="Ведите путь по плиткам с цифрами, пока сумма не совпадёт с целью. Три новые доски каждый день и серия, которая растёт вместе с вами.",
    description="""Ведите путь по плиткам с цифрами так, чтобы сумма точно совпала с целью. Закройте все цели — и доска пуста.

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

Скачайте Tally Trail и начните сегодняшний путь.""",
)
L["ja"] = dict(
    name="Tally Trail: 数字パズル",
    subtitle="毎日の足し算パズルで脳トレ",
    keywords="計算,算数,ナンバー,ロジック,暇つぶし,頭の体操,合計,デイリー,ひらめき,数学,思考,なぞる,暗算,たし算,頭脳,大人,マス,ルート,目標,集中,リラックス",
    promo="数字タイルをなぞって、合計を目標の数にぴったり合わせよう。毎日新しい3つの盤面と、続けるほど伸びる連続記録。",
    description="""数字タイルをなぞって道を作り、合計を目標の数にぴったり合わせます。すべての目標を消せば盤面は空っぽに。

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

Tally Trail をダウンロードして、今日の道を始めましょう。""",
)
L["ko"] = dict(
    name="Tally Trail: 숫자 퍼즐",
    subtitle="매일 즐기는 덧셈 두뇌 게임",
    keywords="수학,계산,논리,합계,일일,연속,경로,머리,암산,훈련,넘버,퀴즈,격자,산수,집중,힐링,도전,목표,더하기,길,브레인,타일,캐주얼",
    promo="숫자 타일 위로 길을 그어 합계를 목표 숫자에 딱 맞추세요. 매일 새로운 보드 3개와 함께 자라는 연속 기록.",
    description="""숫자 타일 위로 길을 그어 합계를 목표 숫자에 정확히 맞추세요. 모든 목표를 맞히면 보드가 비워집니다.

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

Tally Trail을 다운로드하고 오늘의 길을 시작하세요.""",
)
L["zh-Hans"] = dict(
    name="Tally Trail: 数字益智",
    subtitle="每日加法连线，轻松练脑",
    keywords="数学,计算,逻辑,求和,休闲,烧脑,心算,解谜,挑战,方格,路径,算术,脑力,加减,数学题,智力,思维,消除,每日一题,专注,减压,口算,打卡",
    promo="在数字方块上划出一条路径，让总和正好等于目标数。每天三个新棋盘，还有随你一起增长的连续天数。",
    description="""在数字方块上划出一条路径，让总和正好等于目标数。完成所有目标，棋盘就清空了。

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

下载 Tally Trail，开始今天的路径。""",
)
L["zh-Hant"] = dict(
    name="Tally Trail: 數字益智",
    subtitle="每日加法連線，輕鬆動腦",
    keywords="數學,計算,邏輯,求和,休閒,燒腦,心算,解謎,挑戰,方格,路徑,算術,腦力,加減,數學題,智力,思維,消除,每日一題,專注,紓壓,口算,打卡",
    promo="在數字方塊上劃出一條路徑，讓總和剛好等於目標數。每天三個新棋盤，還有隨你一起成長的連續天數。",
    description="""在數字方塊上劃出一條路徑，讓總和剛好等於目標數。完成所有目標，棋盤就清空了。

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

下載 Tally Trail，開始今天的路徑。""",
)
L["hi"] = dict(
    name="Tally Trail: नंबर पहेली",
    subtitle="रोज़ जोड़ का दिमागी खेल",
    keywords="गणित,अंक,संख्या,तर्क,योग,दैनिक,पज़ल,दिमाग,हिसाब,मैथ,लॉजिक,गिनती,जोड़ना,बुद्धि,चुनौती,मस्तिष्क,अभ्यास",
    promo="अंकों की टाइलों पर रास्ता खींचें, जब तक जोड़ लक्ष्य के बराबर न हो जाए। हर दिन तीन नए बोर्ड और आपके साथ बढ़ता सिलसिला।",
    description="""अंकों की टाइलों पर ऐसा रास्ता खींचें कि जोड़ ठीक लक्ष्य के बराबर हो। हर लक्ष्य पूरा करें और बोर्ड खाली हो जाएगा।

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

Tally Trail डाउनलोड करें और आज का रास्ता शुरू करें।""",
)
L["ar-SA"] = dict(
    name="Tally Trail: لغز الأرقام",
    subtitle="جمع يومي ولعبة ذكاء",
    keywords="رياضيات,حساب,منطق,أعداد,مجموع,تحدي,عقل,تفكير,ألغاز,مسار,تركيز,ذهن,تمرين,حسابية,شبكة,استرخاء",
    promo="اسحب مسارًا فوق مربعات الأرقام حتى يساوي المجموع أحد الأهداف. ثلاثة ألواح جديدة كل يوم وسلسلة تكبر معك.",
    description="""اسحب مسارًا فوق مربعات الأرقام بحيث يساوي المجموع أحد الأهداف تمامًا. أصب كل الأهداف ليصبح اللوح فارغًا.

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

نزّل Tally Trail وابدأ مسار اليوم.""",
)
L["id"] = dict(
    name="Tally Trail: Teka-teki Angka",
    subtitle="Tebak jumlah harian asah otak",
    keywords="matematika,logika,hitung,tambah,puzzle,jalur,beruntun,tantangan,berhitung,santai,penjumlahan,kotak",
    promo="Tarik jalur di atas ubin angka sampai jumlahnya pas dengan target. Tiga papan baru setiap hari dan runtutan yang tumbuh bersamamu.",
    description="""Tarik jalur di atas ubin angka sehingga jumlahnya tepat sama dengan target. Capai semua target dan papan pun kosong.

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

Unduh Tally Trail dan mulai jalur hari ini.""",
)
L["tr"] = dict(
    name="Tally Trail: Sayı Bulmaca",
    subtitle="Günlük toplama ve zeka oyunu",
    keywords="matematik,mantık,hesap,rakam,toplam,beyin,yol,seri,zihin,işlem,puzzle,akıl,egzersiz,rahatlatıcı",
    promo="Rakam karolarının üzerinden bir yol çiz, toplam bir hedefi tam tuttursun. Her gün üç yeni tahta ve seninle büyüyen bir seri.",
    description="""Rakam karolarının üzerinden öyle bir yol çiz ki toplam tam olarak bir hedefe eşit olsun. Bütün hedefleri tuttur, tahta boşalsın.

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

Tally Trail'i indir ve bugünün yoluna başla.""",
)
