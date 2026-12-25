## PantrixPolarChart

> A polar chart: bars set out round a middle, each as long from the middle out as its value: a rose. It suits what comes round again, the hours of a day, the months of a year, the points of a compass, and what is to be compared at a glance by how far each reaches.
Bir polar grafik: bir ortanın çevresine dizilmiş çubuklar, her biri ortadan dışarı değeri kadar uzun: bir gül. Dönüp gelen şeylere yakışır, günün saatleri, yılın ayları, pusulanın yönleri; ve hangisinin ne kadar uzandığı bir bakışta karşılaştırılacak olana.

> The chart is given its `series`, and each of them carries its own rows: the sector a row stands in and its value there. The chart sets out every sector any of them names, in the order they are first named, clockwise from twelve o'clock, each an equal part of the turn. The bars of several series stand side by side in a sector, and the series that name the same `stack` share one bar there. One axis of values goes out from the middle: from nought, unless the axis says otherwise, to a round number over the most of the values. Its rings are round, as the ends of the bars are that are read against them; with a `grid` of polygons they are straight from one sector's side to the next, and so are the bars' ends. With a `hole` the bars start from a ring, and the shortest of them still shows.
Grafiğe `series` verilir ve her biri kendi satırlarını taşır: bir satırın durduğu dilim ve oradaki değeri. Grafik, serilerinden herhangi birinin adını verdiği her dilimi, ilk verildikleri sırayla, saat on ikiden başlayıp saat yönünde dizer; her biri turun eşit bir parçasıdır. Birkaç serinin çubukları bir dilimde yan yana durur, aynı `stack`'in adını veren seriler orada tek bir çubuğu paylaşır. Ortadan dışarı tek bir değer ekseni gider: eksen başka söylemedikçe sıfırdan, değerlerin en büyüğünün üstündeki yuvarlak bir sayıya. Halkaları yuvarlaktır, onlara göre okunan çubukların uçları gibi; çokgenlerden bir `grid` ile bir dilimin kenarından ötekine düz giderler, çubukların uçları da öyle. Bir `hole` ile çubuklar bir halkadan başlar ve en kısası da görünür.

> Around the bars stand the parts a chart with places has, each given by what describes it and taken away by nil: the two axes, the `legend`, which lists the series and takes one out of the chart when its entry is pressed, and the `tooltip`, which shows the values in the sector that is pointed at.
Çubukların çevresinde yerleri olan bir grafiğin parçaları durur; her biri kendisini tarif eden değerle verilir, nil ile kaldırılır: iki eksen, serileri listeleyen ve kaydına basılınca seriyi grafikten çıkaran `legend`, bir de gösterilen dilimdeki değerleri gösteren `tooltip`.

> A pointer over a sector points at it; a finger does by a tap, and a tap on the sector it points at lets go of it. With the keyboard the chart is one stop: the arrows go from sector to sector round the chart, and past the last to the first again, Home and End to the first and the last, and Escape lets go. Where the tooltip tells the series apart, the arrows up and down go from one series' bar to the next. A press, Return or the space bar on a sector calls `onSelect`.
Bir dilimin üstündeki imleç onu gösterir; parmak dokunarak gösterir, gösterdiği dilime yeniden dokununca bırakır. Klavyede grafik tek duraktır: oklar grafiğin çevresinde dilimden dilime gider, sonuncudan sonra yine ilkine döner; Home ve End ilk ve son dilime gider, Escape bırakır. Tooltip serileri ayırıyorsa yukarı ve aşağı oklar bir serinin çubuğundan ötekine geçer. Bir dilimin üstünde bir basış, Return ya da boşluk `onSelect`'i çağırır.

> To a screen reader the chart is its `accessibilityLabel`, then each sector with the values the series have there; the legend's entries are switches.
Ekran okuyucu için grafik `accessibilityLabel`'ıdır, ardından serilerin oradaki değerleriyle her dilim; lejantın kayıtları birer anahtardır.

> The chart fills the room it is given, and in a page that scrolls is as tall as the chart's style says, a legend above or under it adding its own. The rose is the largest that has room in what the legend leaves, with the sectors' names about it. It turns the same way in a language read from the right.
Grafik kendisine verilen yeri doldurur; kayan bir sayfada grafik stilinin söylediği kadar yüksektir ve üstündeki ya da altındaki lejant kendi yüksekliğini ekler. Gül, çevresinde dilimlerin adlarıyla, lejanttan kalan yere sığan en büyüğüdür. Sağdan sola okunan dilde de aynı yöne döner.

### grid

> How the rings are drawn: round, or straight from one side of a sector to the next, a web, whose bars end straight on its lines and are read against them. A chart of fewer than three sectors has round rings either way.
Halkaların nasıl çizildiği: yuvarlak ya da bir dilimin bir kenarından ötekine düz, bir ağ gibi; ağda çubuklar onun çizgilerinde düz biter ve onlara göre okunur. Üçten az dilimi olan grafiğin halkaları iki durumda da yuvarlaktır.

### hole

> How much of the chart's radius is cut out of its middle: nought for bars that start at the middle. No more than nine tenths.
Grafiğin yarıçapının ne kadarının ortasından oyulduğu: ortadan başlayan çubuklar için sıfır. En çok onda dokuz.

### onSelect

> Called with the value that is pressed: the one pointed at, or of the series nearest the press where the sector's values are pointed at together.
Basılan değerle çağrılır: gösterilen değer ya da, dilimin değerleri birlikte gösteriliyorsa, basışa en yakın serinin değeri.

### series

> The series, in the order they are drawn and listed. Their keys tell them apart.
Seriler, çizildikleri ve listelendikleri sırayla. Anahtarları onları birbirinden ayırır.

### tagKey

> The chart's automation key: the chart is `PolarChart_<tagKey>`, and inside it are its plot `Plot`, a sector of it `Point_<number>` counted from one, the legend's entry of a series `Legend_<series' key>` and the tooltip `Tooltip`.
Grafiğin otomasyon anahtarı: grafik `PolarChart_<tagKey>`, içinde de çizim alanı `Plot`, birden sayılan bir dilimi `Point_<number>`, bir serinin lejant kaydı `Legend_<series' key>` ve tooltip `Tooltip` olur.

### tooltip

> What is shown for the sector that is pointed at. Nil shows none.
Gösterilen dilim için gösterilen. Nil ise hiç gösterilmez.

### xAxis

> The sectors: whether their names are written about the chart (`labels`), how a name is written (`label`), and whether a line is drawn between one sector and the next (`line`). Nil draws nothing of them.
Dilimler: adlarının grafiğin çevresine yazılıp yazılmadığı (`labels`), bir adın nasıl yazıldığı (`label`) ve bir dilim ile sonraki arasına bir çizgi çizilip çizilmediği (`line`). Nil ise onlardan hiçbir şey çizilmez.

## PantrixPolarSeries

> One series of bars in a polar chart: the rows it is read from, the sector each of them stands in and its value there.
Bir polar grafiğin bir çubuk serisi: okunduğu satırlar, her birinin durduğu dilim ve oradaki değeri.

> `x` says which sector a row stands in: a name, a month, anything that is equal to itself; the chart writes it with its axis' `label`, and as it writes itself where that is left out. `y` is the row's value, and nil where it has none: a row with no value has no bar. A value that is no number, or has no end, is taken as none.
`x` bir satırın hangi dilimde durduğunu söyler: bir ad, bir ay, kendisine eşit olan herhangi bir şey; grafik onu ekseninin `label`'ıyla, o verilmemişse kendini yazdığı gibi yazar. `y` satırın değeridir, yoksa nil: değeri olmayan satırın çubuğu yoktur. Sayı olmayan ya da sonu olmayan bir değer yok sayılır.

### fillOpacity

> How much of its colour its bars are filled with, all of it unless told. Less lets the rings behind its bars show through them; the legend and the tooltip keep the whole colour.
Çubuklarının, renginin ne kadarıyla doldurulduğu; söylenmedikçe tamamıyla. Daha azıyla arkalarındaki halkalar çubukların içinden görünür; lejant ve tooltip rengin tamamını korur.

### pattern

> The texture its bars are drawn with besides its colour. Nil, none, and where the chart's patterns are on, its turn by its place among the chart's series.
Çubuklarının, renginin yanı sıra çizildiği desen. Nil ise desen yoktur; grafiğin desenleri açıksa grafiğin serileri arasındaki yerine göre sırası gelen desendir.

### stack

> What the series is stacked with. The series that name the same stack share one bar in each sector, each further out than the one before it. Nil, a series has a bar of its own beside the others'.
Serinin neyle yığıldığı. Aynı yığının adını veren seriler her dilimde tek bir çubuğu paylaşır, her biri bir öncekinin dışında. Nil ise serinin ötekilerinkinin yanında kendi çubuğu olur.

### x

> The sector a row stands in.
Bir satırın durduğu dilim.

### stack

> What the series is stacked with, or nil for a bar of its own beside the others'.
Serinin neyle yığıldığı; ötekilerinkinin yanında kendi çubuğu olması için nil.

### pattern

> The texture its bars are drawn with besides its colour, or nil for the chart's way.
Çubuklarının, renginin yanı sıra çizildiği desen; grafiğe bırakmak için nil.

### fillOpacity

> How much of its colour its bars are filled with: nought to one.
Çubuklarının, renginin ne kadarıyla doldurulduğu: sıfırdan bire.
