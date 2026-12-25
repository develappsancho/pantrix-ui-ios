## PantrixLineChart

> Lines through the values of rows, each series named by what it reads from a row.
Satırların değerlerinden geçen çizgiler; her seri, bir satırdan okuduğuyla adlandırılır.

> It is a `PantrixChart` of lines, and is pointed at, read and looked at closer as that is. Lines read from other rows, or a line over bars, are a `PantrixChart`'s.
Çizgilerden oluşan bir `PantrixChart`'tır; yerlerini göstermek, okumak ve yakından bakmak onda olduğu gibidir. Başka satırlardan okunan çizgiler ya da çubukların üstünde bir çizgi bir `PantrixChart`'ın işidir.

### accessibilityLabel

> What the chart shows, in a few words, for a screen reader. Left out, it is the names of its series.
Grafiğin ne gösterdiği, birkaç sözcükle, ekran okuyucu için. Verilmezse serilerinin adlarıdır.

### curve

> How the lines go from a point to the next.
Çizgilerin bir noktadan ötekine nasıl gittiği.

### data

> The rows, in the order the chart has them.
Satırlar, grafikteki sıralarıyla.

### labels

> The values written at their marks, or nil for none.
İşaretlerinin yanına yazılan değerler; yazılmamaları için nil.

### missing

> What a line does where a row has no value.
Değeri olmayan bir satırda çizginin ne yaptığı.

### onSelect

> Called with the value that is pressed.
Basılan değerle çağrılır.

### secondYAxis

> The second axis of the values, drawn where a value is read by it.
Değerlerin ikinci ekseni; bir değer onunla okunuyorsa çizilir.

### tagKey

> The chart's automation key: it is a `PantrixChart`'s, `Chart_<tagKey>`.
Grafiğin otomasyon anahtarı: bir `PantrixChart`'ınkidir, `Chart_<tagKey>`.

### values

> The series, each by what it reads from a row.
Seriler, her biri bir satırdan okuduğuyla.

### xAxis

> The axis of the places. Nil draws nothing of it.
Yerlerin ekseni. Nil ise ondan hiçbir şey çizilmez.

### yAxis

> The axis of the values. Nil draws nothing of it.
Değerlerin ekseni. Nil ise ondan hiçbir şey çizilmez.

### zoom

> What lets the reader look closer at a part of the places, or nil for all of them and no more.
Okuyucunun yerlerin bir kısmına yakından bakmasını sağlayan şey; yalnızca yerlerin tamamını göstermek için nil.

## PantrixChartValue

> One value of the rows a chart is read from, as a series of it: for the charts that take their rows once and name each series by what it reads from a row.
Bir grafiğin okunduğu satırların bir değeri, onun bir serisi olarak: satırlarını bir kez alan ve her seriyi bir satırdan okuduğuyla adlandıran grafikler için.

### dash

> Whether its line is drawn whole, in dashes or in dots, or nil for the chart's way.
Çizgisinin kesintisiz mi, kesik mi, noktalı mı çizildiği; grafiğe bırakmak için nil.

### marker

> What marks each of its points.
Noktalarının her birini neyin işaretlediği.

### pattern

> The texture its fills are drawn with, or nil for the chart's way.
Dolgularının çizildiği desen; grafiğe bırakmak için nil.

### color

> The colour the series is drawn in, or nil for the theme's chart colour for its place among the chart's series.
Serinin çizildiği renk; grafiğin serileri arasındaki yerine düşen tema grafik rengi için nil.

### dash

> Whether its line is drawn whole, in dashes or in dots, or nil for the chart's way. A bar has no line.
Çizgisinin kesintisiz mi, kesik mi, noktalı mı çizildiği; grafiğe bırakmak için nil. Bir çubuğun çizgisi yoktur.

### marker

> What marks each of its points. A bar has none.
Noktalarının her birini neyin işaretlediği. Bir çubuğun işareti yoktur.

### pattern

> The texture its bars, or the room under its line where that is filled, are drawn with, or nil for the chart's way.
Çubuklarının ya da, doluysa, çizgisinin altının çizildiği desen; grafiğe bırakmak için nil.

## PantrixChartDataLabelPriority

> Which values of a series have their labels first where a chart has no room for all of them: what is written first keeps its place, and what would stand on it goes elsewhere or is left out.
Grafikte hepsine yer yoksa bir serinin hangi değerlerinin etiketlerinin önce yazılacağı: önce yazılan yerini korur, onun üstüne gelecek olan başka yere geçer ya da atlanır.

> The series of a chart that ask for the largest are written together, whichever of them a value is of, then those that ask for the latest, and after them the series that ask for neither, one after another as they are given.
Bir grafiğin en büyüğü isteyen serileri, bir değer hangisinin olursa olsun, birlikte yazılır; ardından en sonuncuyu isteyenler, onlardan sonra da ikisini de istemeyenler, verildikleri sırayla birbiri ardına.

### inOrder

> The values as they come: series by series, and in each from its first place to its last.
Değerler geldikleri sırayla: seri seri, her seride ilk yerinden son yerine.

### largest

> The value furthest from nought first: what a chart is read for where its peaks matter. Of two series that are read by different axes, the one that goes further along its own axis.
Önce sıfırdan en uzak değer: zirvelerin önemli olduğu yerde bir grafik bunun için okunur. Farklı eksenlerle okunan iki seriden, kendi ekseninde daha ileri giden.

### latest

> The value at the last place first: what a chart is read for where the present matters.
Önce son yerin değeri: bugünün önemli olduğu yerde bir grafik bunun için okunur.
