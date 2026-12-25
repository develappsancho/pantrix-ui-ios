## EnvironmentValues.pantrixWindow

> The window the view is drawn in, as its theme reads it, or the one a `PantrixWindowFrame` stands in for.
Görünümün çizildiği pencere, temasının okuduğu hâliyle, ya da bir `PantrixWindowFrame`'in onun yerine koyduğu.

## PantrixWindow

> The window an app is drawn in: its size, how its screen is folded, and the bar the system keeps along its side.
Bir uygulamanın çizildiği pencere: boyutu, ekranının nasıl katlandığı ve sistemin onun bir yanı boyunca ayırdığı bar.

> A layout asks it and never the device: an iPad's window can be as narrow as a phone's, and a folding iPhone's screen changes while the app runs.
Bir düzen cihaza değil, hep ona sorar: bir iPad'in penceresi bir telefonunki kadar dar olabilir, katlanan bir iPhone'un ekranı da uygulama çalışırken değişir.

### breakpoints

> The widths and the heights the classes start at.
Sınıfların başladığı genişlikler ve yükseklikler.

### posture

> How the screen is folded.
Ekranın nasıl katlandığı.

### size

> The size in points.
Punto cinsinden boyutu.

### verticalBar

> The column the system keeps along one side for its bars.
Sistemin bir yan boyunca kendi bar'ları için ayırdığı sütun.

### size

> The size in points. Nothing each way until it is known, which it is once the window is on a screen.
Punto cinsinden boyutu. Bilinene kadar iki yönde de sıfırdır; pencere ekrana gelince bilinir.

### verticalBar

> The column the system keeps along one side for its bars, on the outer screen of a folding iPhone, or nil where it keeps none.
Sistemin, katlanan bir iPhone'un dış ekranında, bir yan boyunca kendi bar'ları için ayırdığı sütun; ayırmadığı yerde nil.

### isSizeKnown

> Whether the size is known.
Boyutun bilinip bilinmediği.

### widthClass

> How wide the window is.
Pencerenin ne kadar geniş olduğu.

### heightClass

> How tall the window is.
Pencerenin ne kadar yüksek olduğu.

### isNarrow

> Whether the window is as narrow as a phone held upright.
Pencerenin dikey tutulan bir telefon kadar dar olup olmadığı.

### isShort

> Whether the window is as short as a phone on its side.
Pencerenin yatay tutulan bir telefon kadar kısa olup olmadığı.

### byWidth

> A value by the window's width. A class that is given none takes the one before it.
Pencerenin genişliğine göre bir değer. Değer verilmeyen sınıf bir öncekinin değerini alır.

### byWidth compact

> The value of a narrow window.
Dar bir pencerenin değeri.

### byWidth expanded

> The value from `expanded` on.
`expanded`'dan itibaren geçerli değer.

### byWidth extraLarge

> The value from `extraLarge` on.
`extraLarge`'dan itibaren geçerli değer.

### byWidth large

> The value from `large` on.
`large`'dan itibaren geçerli değer.

### byWidth medium

> The value from `medium` on.
`medium`'dan itibaren geçerli değer.

### byHeight

> A value by the window's height. A class that is given none takes the one before it.
Pencerenin yüksekliğine göre bir değer. Değer verilmeyen sınıf bir öncekinin değerini alır.

### byHeight compact

> The value of a short window.
Kısa bir pencerenin değeri.

### byPosture

> A value by how the screen is folded.
Ekranın nasıl katlandığına göre bir değer.

### byPosture book

> The value of one held open like a book, or `flat`'s.
Kitap gibi yarı açık tutulan bir ekranın değeri; verilmezse `flat`'inki.

### byPosture flat

> The value of a screen that is not half folded.
Yarı katlanmamış bir ekranın değeri.

### byPosture tabletop

> The value of one that stands on a table half folded, or `flat`'s.
Masada yarı katlı duran bir ekranın değeri; verilmezse `flat`'inki.

### paneCount

> How many panes stand side by side in the window: one in a narrow or a medium one, two in an expanded one and, for a layout of three, three from a large one on. A fold that parts the screen from top to bottom makes them two at the least.
Pencerede yan yana kaç panelin durduğu: dar ya da orta bir pencerede bir, geniş bir pencerede iki, üç panelli bir düzen için büyük bir pencereden itibaren üç. Ekranı yukarıdan aşağı ayıran bir kat yeri onları en az iki yapar.

### paneCount maxPanes

> The most the layout has.
Düzenin en çok kaç paneli olduğu.

## PantrixWindowWidthClass

> How wide a window is, in the steps a layout changes at.
Bir pencerenin ne kadar geniş olduğu, bir düzenin değiştiği basamaklarla.

### compact

> Under 600 points: a phone held upright, an iPad's narrow split.
600 puntodan dar: dikey tutulan bir telefon, bir iPad'in dar bölünmüş ekranı.

### medium

> From 600 points: a small phone on its side, an iPad's half.
600 puntodan itibaren: yatay tutulan küçük bir telefon, bir iPad'in yarısı.

### expanded

> From 840 points: an iPad, the inner screen of a folding iPhone.
840 puntodan itibaren: bir iPad, katlanan bir iPhone'un iç ekranı.

### large

> From 1200 points: a large iPad on its side.
1200 puntodan itibaren: yatay tutulan büyük bir iPad.

### extraLarge

> From 1600 points: an external display.
1600 puntodan itibaren: harici bir ekran.

## PantrixWindowHeightClass

> How tall a window is, in the steps a layout changes at.
Bir pencerenin ne kadar yüksek olduğu, bir düzenin değiştiği basamaklarla.

### compact

> Under 480 points: a phone on its side.
480 puntodan kısa: yatay tutulan bir telefon.

### medium

> From 480 points.
480 puntodan itibaren.

### expanded

> From 900 points.
900 puntodan itibaren.

## PantrixFoldOrientation

> Which way a fold runs.
Bir kat yerinin hangi yönde uzandığı.

### vertical

> From top to bottom: the panes stand side by side.
Yukarıdan aşağı: paneller yan yana durur.

### horizontal

> From side to side: one pane stands above the other.
Bir yandan öbür yana: bir panel ötekinin üstünde durur.

## PantrixBreakpoints

> The widths and the heights a window's classes start at.
Bir pencerenin sınıflarının başladığı genişlikler ve yükseklikler.

### expanded

> The width `expanded` starts at.
`expanded`'ın başladığı genişlik.

### extraLarge

> The width `extraLarge` starts at.
`extraLarge`'ın başladığı genişlik.

### heightExpanded

> The height `expanded` starts at.
`expanded`'ın başladığı yükseklik.

### heightMedium

> The height `medium` starts at.
`medium`'un başladığı yükseklik.

### large

> The width `large` starts at.
`large`'ın başladığı genişlik.

### medium

> The width `medium` starts at.
`medium`'un başladığı genişlik.

### standard

> Pantrix's own.
Pantrix'in kendisininkiler.

### widthClass

> The class of a width. One that is not known yet is `compact`.
Bir genişliğin sınıfı. Henüz bilinmeyen bir genişlik `compact`'tır.

### widthClass width

> The width.
Genişlik.

### heightClass

> The class of a height. One that is not known yet is `compact`.
Bir yüksekliğin sınıfı. Henüz bilinmeyen bir yükseklik `compact`'tır.

### heightClass height

> The height.
Yükseklik.

## PantrixLayout

> A page's grid at one width: its margins, its columns and what stands between them.
Bir sayfanın bir genişlikteki ızgarası: kenar boşlukları, sütunları ve aralarında duran.

### columns

> How many columns the grid has.
Izgaranın kaç sütunu olduğu.

### gutter

> What stands between two columns.
İki sütun arasındaki boşluk.

### margin

> What stands between the page's content and the window's sides.
Sayfanın içeriği ile pencerenin yanları arasındaki boşluk.

### maxContentWidth

> The widest the page's content is, or nil for as wide as the window.
Sayfanın içeriğinin en fazla genişliği; pencere kadar geniş olması için nil.

> The widest the page's content is, or nil for as wide as the window: a line of text that runs across a large screen is hard to read.
Sayfanın içeriğinin en fazla genişliği; pencere kadar geniş olması için nil: büyük bir ekran boyunca uzanan bir satır zor okunur.

### scaled

> The grid with its margin and its gutter multiplied, as the density multiplies them.
Izgaranın, kenar boşluğu ve sütun arası, yoğunluğun çarptığı gibi çarpılmış hâli.

### scaled factor

> What they are multiplied by.
Neyle çarpıldıkları.

### spanWidth

> How wide a part is that spans some of the columns.
Birkaç sütuna yayılan bir parçanın ne kadar geniş olduğu.

### spanWidth available

> The room all the columns share.
Bütün sütunların paylaştığı yer.

### spanWidth span

> How many of them the part spans.
Parçanın kaç sütuna yayıldığı.

## PantrixLayouts

> The page's grid at each width of a window.
Bir pencerenin her genişliğinde sayfanın ızgarası.

> Makes the grids of `compact`, `medium`, `expanded`, `large` and `extraLarge` windows: Pantrix's own but for the ones that are given, the last one `large`'s.
`compact`, `medium`, `expanded`, `large` ve `extraLarge` pencerelerin ızgaralarını kurar: verilenlerin dışındakiler Pantrix'in kendisininkidir, sonuncusu ise `large`'ınki.

### compact

> The grid of a narrow window.
Dar bir pencerenin ızgarası.

### medium

> The grid of a medium one.
Orta bir pencerenin ızgarası.

### expanded

> The grid of an expanded one.
Geniş bir pencerenin ızgarası.

### large

> The grid of a large one.
Büyük bir pencerenin ızgarası.

### extraLarge

> The grid of an extra large one.
Çok büyük bir pencerenin ızgarası.

### forWidth

> The grid of a width.
Bir genişliğin ızgarası.

### scaled

> The grids with their margins and gutters multiplied, as the density multiplies them.
Izgaraların, kenar boşlukları ve sütun araları, yoğunluğun çarptığı gibi çarpılmış hâli.

## View.maxContentWidth

> Keeps a page's content as narrow as the theme's grid has it in a wide window, and gives the rest of the room to its side.
Geniş bir pencerede sayfanın içeriğini temanın ızgarasının söylediği kadar dar tutar ve yerin geri kalanını içeriğin yanına bırakır.

### alignment

> Where the content stands in the room.
İçeriğin yerin neresinde durduğu.

## PantrixWindowPosture

> How the screen is folded: its folds, or none.
Ekranın nasıl katlandığı: kat yerleri ya da hiçbiri.

### folds

> The folds the window lies over.
Pencerenin üstünde durduğu kat yerleri.

### flat

> No fold.
Kat yeri yok.

### isBook

> Whether the screen is held half open like a book.
Ekranın kitap gibi yarı açık tutulup tutulmadığı.

### isTabletop

> Whether the screen stands half open on a table.
Ekranın masada yarı açık durup durmadığı.

### separatingFold

> The fold that makes two areas of the window, or nil.
Pencereyi iki alana ayıran kat yeri; yoksa nil.

## PantrixWindowFold

> A fold of the screen the window lies over.
Pencerenin üstünde durduğu, ekranın bir kat yeri.

### bounds

> The fold itself, in the window.
Kat yerinin kendisi, pencerede.

### clearance

> The room to leave around it: `bounds` unless given.
Çevresinde boş bırakılacak yer; verilmezse `bounds`.

### isHalfOpened

> Whether the screen is held half open.
Ekranın yarı açık tutulup tutulmadığı.

### isOccluding

> Whether the fold hides what is drawn under it.
Kat yerinin altına çizileni gizleyip gizlemediği.

### isSeparating

> Whether the fold makes two areas of the window.
Kat yerinin pencereyi iki alana ayırıp ayırmadığı.

### orientation

> Which way it runs.
Hangi yönde uzandığı.

### bounds

> The fold itself, in the window, in points.
Kat yerinin kendisi, pencerede, punto cinsinden.

### clearance

> The room the system asks an app to leave around the fold: its bounds, or more.
Sistemin bir uygulamadan kat yerinin çevresinde boş bırakmasını istediği yer: kat yerinin sınırları ya da daha fazlası.

## PantrixWindowVerticalBar

> The column the system keeps along one side of the window for its bars, on the outer screen of a folding iPhone.
Sistemin, katlanan bir iPhone'un dış ekranında, pencerenin bir yanı boyunca kendi bar'ları için ayırdığı sütun.

### barBounds

> Where an app's own bars stand in it.
Uygulamanın kendi bar'larının sütunun neresinde durduğu.

### bounds

> The column, in the window.
Sütun, pencerede.

> The column, in the window, in points.
Sütun, pencerede, punto cinsinden.

### barBounds

> Where an app's own bars stand in it: under the status bar and above the home indicator.
Uygulamanın kendi bar'larının sütunun neresinde durduğu: durum çubuğunun altında, ana ekran göstergesinin üstünde.

## PantrixVerticalBarReader

> Gives its content the column the system keeps for its bars, measured from its own corner, where it reaches into it.
İçeriğine, sistemin kendi bar'ları için ayırdığı sütunu, içeriğin uzandığı yerde, kendi köşesinden ölçülmüş olarak verir.

### content

> Draws by the column: nil where the system keeps none, or where it is beside the content.
Sütuna göre çizer: sistemin sütun ayırmadığı ya da sütunun içeriğin yanında kaldığı yerde nil.
