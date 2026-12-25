## PantrixScatterChart

> A scatter chart: points set out by two values, one along the chart and one up it, to show how the two go together. With a third value for the size of each point it is a bubble chart.
Bir saçılım grafiği: iki değere göre dizilmiş noktalar, biri grafik boyunca, öteki yukarı doğru; ikisinin birlikte nasıl gittiğini gösterir. Her noktanın büyüklüğü için üçüncü bir değerle bir balon grafiği olur.

> The chart is given its `series`, and each of them carries its own rows: where a row stands along the chart, where up it, and, for bubbles, how large it is. Both of its axes are of values: each goes from a round number under the least of its values to one over the most, and marks round values between. A chart with bubbles keeps room at the ends of its axes for the largest of them, so that none is cut by the plot's edge.
Grafiğe `series` verilir ve her biri kendi satırlarını taşır: bir satırın grafik boyunca nerede, yukarı doğru nerede durduğu ve, balonlar için, ne kadar büyük olduğu. İki ekseni de değer eksenidir: her biri değerlerinin en küçüğünün altındaki yuvarlak bir sayıdan en büyüğünün üstündekine gider ve aradaki yuvarlak değerleri işaretler. Balonlu grafik, eksenlerinin uçlarında en büyük balona yer bırakır; böylece hiçbiri çizim alanının kenarında kesilmez.

> Around the points stand the parts a chart with places has, each given by what describes it and taken away by nil: the two axes, the `legend`, which lists the series and takes one out of the chart when its entry is pressed, and the `tooltip`, which shows the values of the point that is pointed at. A line at a value of either axis, and a band between two, are drawn with the points for them to be read by; a mark's `x` is here a value of the axis along the chart.
Noktaların çevresinde yerleri olan bir grafiğin parçaları durur; her biri kendisini tarif eden değerle verilir, nil ile kaldırılır: iki eksen, serileri listeleyen ve kaydına basılınca seriyi grafikten çıkaran `legend`, bir de gösterilen noktanın değerlerini gösteren `tooltip`. İki eksenden birinin bir değerinde bir çizgi ve iki değeri arasında bir bant, noktalar onlara göre okunsun diye noktalarla birlikte çizilir; bir işaretin `x`'i burada grafik boyunca uzanan eksenin bir değeridir.

> A pointer over a point, or near it, points at it; a finger does by a tap, and a tap on the point it points at lets go of it. Where points lie on one another, the smallest under the pointer is the one pointed at. With the keyboard the chart is one stop: the arrows along the chart go from point to point of a series, as they stand along the chart, the arrows up and down go to the series before and after, Home and End to the series' first point and its last, and Escape lets go. A press, Return or the space bar on a point calls `onSelect`.
Bir noktanın üstündeki ya da yakınındaki imleç onu gösterir; parmak dokunarak gösterir, gösterdiği noktaya yeniden dokununca bırakır. Noktalar üst üste duruyorsa imlecin altındakilerin en küçüğü gösterilir. Klavyede grafik tek duraktır: grafik boyunca giden oklar bir serinin noktaları arasında, grafik boyunca durdukları sırayla gider; yukarı ve aşağı oklar önceki ve sonraki seriye, Home ve End serinin ilk ve son noktasına gider, Escape bırakır. Bir noktanın üstünde bir basış, Return ya da boşluk `onSelect`'i çağırır.

> To a screen reader the chart is its `accessibilityLabel`, then each point with what it is called and its values, series by series; the legend's entries are switches. A chart of more than two hundred points is told by its label alone. Looked at closer, the chart says which part of it is in view, and what is out of view is not read.
Ekran okuyucu için grafik `accessibilityLabel`'ıdır, ardından seri seri, adı ve değerleriyle her nokta; lejantın kayıtları birer anahtardır. İki yüzden çok noktası olan grafik yalnızca etiketiyle anlatılır. Yakından bakılan grafik hangi kısmının göründüğünü söyler; görünmeyen okunmaz.

> The chart fills the room it is given, and in a page that scrolls its plot is as tall as the chart's style says, a legend above or under it adding its own. In a language read from the right the values along the chart run from the right, and those up it are written at the right.
Grafik kendisine verilen yeri doldurur; kayan bir sayfada çizim alanı grafik stilinin söylediği kadar yüksektir ve üstündeki ya da altındaki lejant kendi yüksekliğini ekler. Sağdan sola okunan dilde grafik boyunca uzanan değerler sağdan başlar, yukarı doğru olanlar sağda yazılır.

### marks

> The lines and the bands drawn in the plot besides the points.
Çizim alanına noktaların yanı sıra çizilen çizgiler ve bantlar.

### onSelect

> Called with the point that is pressed: its `x` is its place among its series' rows, counted from nought, its `label` what it is called, and its `value` its value up the chart.
Basılan noktayla çağrılır: `x`'i serisinin satırları arasındaki sıfırdan sayılan yeri, `label`'ı adı, `value`'su yukarı doğru değeridir.

### series

> The series, in the order they are listed. Their keys tell them apart.
Seriler, listelendikleri sırayla. Anahtarları onları birbirinden ayırır.

### sizes

> What the bubbles' sizes measure: what a size is called in the tooltip and to a screen reader, how one is written, and which the largest bubble stands for. Nil leaves all three to the chart.
Balonların büyüklüklerinin neyi ölçtüğü: bir büyüklüğün tooltip'te ve ekran okuyucuda ne diye anıldığı, nasıl yazıldığı ve en büyük balonun hangisini karşıladığı. Nil ise üçü de grafiğe bırakılır.

### state

> What the reader has hidden, what they point at and the parts in view: the chart's own where none is given. A point is pointed at by a selection whose `x` is its place among its series' rows, counted from nought, and whose `series` is its series' key.
Okuyucunun gizlediği, gösterdiği ve görünen kısımlar; verilmezse grafiğin kendisininki. Bir nokta, `x`'i serisinin satırları arasındaki sıfırdan sayılan yeri, `series`'i serisinin anahtarı olan bir seçimle gösterilir.

### tagKey

> The chart's automation key: the chart is `ScatterChart_<tagKey>`, and inside it are its plot `Plot`, a point `Point_<series' key>_<number>`, the number being its row's counted from one, the legend's entry of a series `Legend_<series' key>` and the tooltip `Tooltip`.
Grafiğin otomasyon anahtarı: grafik `ScatterChart_<tagKey>`, içinde de çizim alanı `Plot`, sayısı satırının birden sayılan yeri olan bir nokta `Point_<series' key>_<number>`, bir serinin lejant kaydı `Legend_<series' key>` ve tooltip `Tooltip` olur.

### tooltip

> What is shown for the point that is pointed at: its heading is what the point is called, and under it a row for each of its values. Its `crosshair` is a line across the plot and one up it through the point, and its `format` writes the value up the chart; `shared` is not read. Nil shows none.
Gösterilen nokta için gösterilen: başlığı noktanın adıdır, altında değerlerinin her biri için bir satır vardır. `crosshair`'i noktadan geçen, çizim alanı boyunca bir ve yukarı doğru bir çizgidir; `format`'ı yukarı doğru değeri yazar; `shared` okunmaz. Nil ise hiç gösterilmez.

### xAxis

> The axis of the values along the chart, under it. Its title is what those values are called in the tooltip and to a screen reader. Nil draws nothing of it.
Grafik boyunca uzanan değerlerin ekseni, grafiğin altında. Başlığı, o değerlerin tooltip'te ve ekran okuyucuda ne diye anıldığıdır. Nil ise ondan hiçbir şey çizilmez.

### yAxis

> The axis of the values up the chart, beside it. Nil draws nothing of it.
Yukarı doğru değerlerin ekseni, grafiğin yanında. Nil ise ondan hiçbir şey çizilmez.

### zoom

> What lets the reader look closer at a part of the chart's values, across it and up it alike, and move what is in view every way. Both axes are marked anew for the values in view, and what lies past the plot's edges is cut off. A scatter chart has no navigator: its `navigator` is not read, nor is its `fitValues`. Nil shows all the chart's values and no more.
Okuyucunun grafiğin değerlerinin bir kısmına, yatayda ve dikeyde birlikte, yakından bakmasını ve görüneni her yöne taşımasını sağlayan şey. İki eksen görünen değerler için yeniden işaretlenir, çizim alanının kenarlarını aşan kesilir. Saçılım grafiğinin gezgin şeridi yoktur: `navigator`'ı okunmaz, `fitValues`'u da. Nil ise yalnızca grafiğin değerlerinin tamamı gösterilir.

## PantrixScatterSeries

> One group of points in a scatter chart: the rows it is read from, where each of them stands along the chart and up it, and, for bubbles, how large each is.
Bir saçılım grafiğindeki bir nokta grubu: okunduğu satırlar, her birinin grafik boyunca ve yukarı doğru nerede durduğu ve, balonlar için, ne kadar büyük olduğu.

> `x` and `y` are numbers, and a row stands where the two put it. A row that has no number for either, or one with no end, has no point. With `size` each point is a bubble: its area is as much of the largest bubble's as its size is of the largest size in the chart, so that a value twice another's is twice its area. `label` is what a point is called, a country, a product: the heading of its tooltip, and what a screen reader says of it.
`x` ve `y` sayıdır ve bir satır ikisinin koyduğu yerde durur. İkisinden biri için sayısı olmayan ya da sayısının sonu olmayan satırın noktası yoktur. `size` ile her nokta bir balondur: alanı, büyüklüğünün grafikteki en büyük büyüklüğe oranı kadar, en büyük balonun alanından pay alır; böylece bir başkasının iki katı olan değer iki katı alandır. `label` bir noktanın adıdır, bir ülke, bir ürün: tooltip'inin başlığı ve ekran okuyucunun onun için söylediği.

### label

> What a row's point is called. Left out, a point goes by its series' name.
Bir satırın noktasının adı. Verilmezse nokta serisinin adıyla anılır.

### marker

> What a point of the series is drawn as. Shapes tell series apart where colours alone would not. A bubble is a circle whatever this says. Nil, a circle, and where the chart's patterns are on (`PantrixChartStyle.patterns`), a circle, a square, a diamond or a triangle by its place.
Serinin bir noktasının ne olarak çizildiği. Biçimler, renklerin tek başına ayıramayacağı serileri ayırır. Balon, burada ne denirse densin dairedir. Nil ise daire; grafiğin desenleri açıksa (`PantrixChartStyle.patterns`) yerine göre daire, kare, baklava ya da üçgen.

### pattern

> The texture its bubbles are drawn with besides their colour. Nil, none, and where the chart's patterns are on, its turn by its place among the chart's series. A point that is a mark has none.
Balonlarının, renklerinin yanı sıra çizildiği desen. Nil ise desen yoktur; grafiğin desenleri açıksa grafiğin serileri arasındaki yerine göre sırası gelen desendir. İşaret olan bir noktanın deseni olmaz.

### size

> How large a row's point is, for a chart of bubbles. Left out, the series' points are marks of one size. A row whose size is no number, or is not over nought, is the smallest bubble.
Balonlu bir grafik için, bir satırın noktasının ne kadar büyük olduğu. Verilmezse serinin noktaları tek boyda işaretlerdir. Büyüklüğü sayı olmayan ya da sıfırı aşmayan satır en küçük balondur.

### x

> Where a row stands along the chart, or nil for nowhere.
Bir satırın grafik boyunca nerede durduğu; hiçbir yerde durmaması için nil.

### y

> Where it stands up the chart.
Yukarı doğru nerede durduğu.

### key

> What tells the series from the others of its chart, and stays the same while its rows change: what the legend keeps a hidden series by, what a selection names, and what an event reports. Written as a test tag's key is, in small letters and digits.
Seriyi grafiğinin öteki serilerinden ayıran ve satırları değişirken aynı kalan: lejantın gizlenen seriyi onunla tuttuğu, bir seçimin adını verdiği ve bir olayın bildirdiği anahtar. Bir test etiketinin anahtarı gibi, küçük harflerle ve rakamlarla yazılır.

### marker

> What a point of the series is drawn as, or nil for the chart's way. A bubble is a circle whatever this says.
Serinin bir noktasının ne olarak çizildiği; grafiğe bırakmak için nil. Balon, burada ne denirse densin dairedir.

### pattern

> The texture its bubbles are drawn with besides their colour, or nil for the chart's way.
Balonlarının, renklerinin yanı sıra çizildiği desen; grafiğe bırakmak için nil.

## PantrixBubbleSizes

> What the sizes of a scatter chart's bubbles measure, a third value of each point beside the two it stands at.
Bir saçılım grafiğinin balonlarının büyüklüklerinin neyi ölçtüğü: her noktanın, durduğu iki değerin yanında üçüncü bir değeri.

> A bubble's area goes by its value, from nought: one of twice the value is twice as large, and not twice as wide.
Bir balonun alanı, sıfırdan başlayarak değerine göredir: değeri iki katı olan iki kat büyüktür, iki kat geniş değil.

### format

> How a size is written, or nil for the theme's way.
Bir büyüklüğün nasıl yazıldığı; temanın yazımı için nil.

### max

> The value the largest bubble stands for, or nil for the largest in the chart.
En büyük balonun karşıladığı değer; grafikteki en büyüğü için nil.

### title

> What a size is called, or nil for `z`.
Bir büyüklüğün ne diye anıldığı; `z` için nil.

> What a size is called in the tooltip and to a screen reader. Left out, `z`.
Bir büyüklüğün tooltip'te ve ekran okuyucuda ne diye anıldığı. Verilmezse `z`.

### format

> How a size is written. Left out, as a number is in the theme's language.
Bir büyüklüğün nasıl yazıldığı. Verilmezse temanın dilinde bir sayı gibi.

### max

> The value the largest bubble stands for. Left out, it is the largest in the chart: two charts given one can be read against each other.
En büyük balonun karşıladığı değer. Verilmezse grafikteki en büyüğüdür: aynısı verilen iki grafik birbirine göre okunabilir.
