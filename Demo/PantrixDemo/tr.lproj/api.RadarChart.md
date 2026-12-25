## PantrixRadarChart

> A radar chart: several measures of one thing set out on spokes about a middle, and joined into a web, so that its shape is read at a glance and two things are told apart by theirs. The skills of two people, a product against its rival, this year against the last.
Bir radar grafiği: bir şeyin birkaç ölçüsü bir ortanın çevresindeki kollara dizilir ve bir ağ olarak birleştirilir; böylece biçimi bir bakışta okunur ve iki şey biçimleriyle ayrılır. İki kişinin becerileri, bir ürün ile rakibi, bu yıl ile geçen yıl.

> The chart is given its `series`, and each of them carries its own rows: the spoke a row stands on and its value there. The chart sets out every spoke any of them names, in the order they are first named, clockwise from twelve o'clock. All the spokes are read by one axis of values, which goes out from the middle: from nought, unless the axis says otherwise, to a round number over the most of the values.
Grafiğe `series` verilir ve her biri kendi satırlarını taşır: bir satırın durduğu kol ve oradaki değeri. Grafik, serilerinden herhangi birinin adını verdiği her kolu, ilk verildikleri sırayla, saat on ikiden başlayıp saat yönünde dizer. Bütün kollar, ortadan dışarı giden tek bir değer ekseniyle okunur: eksen başka söylemedikçe sıfırdan, değerlerin en büyüğünün üstündeki yuvarlak bir sayıya.

> Around the webs stand the parts a chart with places has, each given by what describes it and taken away by nil: the two axes, the `legend`, which lists the series and takes one out of the chart when its entry is pressed, and the `tooltip`, which shows the values at the spoke that is pointed at.
Ağların çevresinde yerleri olan bir grafiğin parçaları durur; her biri kendisini tarif eden değerle verilir, nil ile kaldırılır: iki eksen, serileri listeleyen ve kaydına basılınca seriyi grafikten çıkaran `legend`, bir de gösterilen koldaki değerleri gösteren `tooltip`.

> A pointer over the chart points at the spoke nearest it; a finger does by a tap, and a tap on the spoke it points at lets go of it. With the keyboard the chart is one stop: the arrows go from spoke to spoke round the chart, and past the last to the first again, Home and End to the first and the last, and Escape lets go. Where the tooltip tells the series apart, the arrows up and down go from one series' value to the next. A press, Return or the space bar on a spoke calls `onSelect`.
Grafiğin üstündeki imleç kendisine en yakın kolu gösterir; parmak dokunarak gösterir, gösterdiği kola yeniden dokununca bırakır. Klavyede grafik tek duraktır: oklar grafiğin çevresinde koldan kola gider, sonuncudan sonra yine ilkine döner; Home ve End ilk ve son kola gider, Escape bırakır. Tooltip serileri ayırıyorsa yukarı ve aşağı oklar bir serinin değerinden ötekine geçer. Bir kolun üstünde bir basış, Return ya da boşluk `onSelect`'i çağırır.

> To a screen reader the chart is its `accessibilityLabel`, then each spoke with the values the series have there; the legend's entries are switches.
Ekran okuyucu için grafik `accessibilityLabel`'ıdır, ardından serilerin oradaki değerleriyle her kol; lejantın kayıtları birer anahtardır.

> The chart fills the room it is given, and in a page that scrolls is as tall as the chart's style says, a legend above or under it adding its own. The web is the largest that has room in what the legend leaves, with the spokes' names about it. It turns the same way in a language read from the right.
Grafik kendisine verilen yeri doldurur; kayan bir sayfada grafik stilinin söylediği kadar yüksektir ve üstündeki ya da altındaki lejant kendi yüksekliğini ekler. Ağ, çevresinde kolların adlarıyla, lejanttan kalan yere sığan en büyüğüdür. Sağdan sola okunan dilde de aynı yöne döner.

### grid

> Whether a ring goes straight from spoke to spoke, as a web, or round.
Bir halkanın koldan kola, bir ağ gibi, düz mü yoksa yuvarlak mı gittiği.

### onSelect

> Called with the value that is pressed: the one pointed at, or of the series nearest the press where the spoke's values are pointed at together.
Basılan değerle çağrılır: gösterilen değer ya da, kolun değerleri birlikte gösteriliyorsa, basışa en yakın serinin değeri.

### tagKey

> The chart's automation key: the chart is `RadarChart_<tagKey>`, and inside it are its plot `Plot`, a spoke of it `Point_<number>` counted from one, the legend's entry of a series `Legend_<series' key>` and the tooltip `Tooltip`.
Grafiğin otomasyon anahtarı: grafik `RadarChart_<tagKey>`, içinde de çizim alanı `Plot`, birden sayılan bir kolu `Point_<number>`, bir serinin lejant kaydı `Legend_<series' key>` ve tooltip `Tooltip` olur.

### tooltip

> What is shown for the spoke that is pointed at. Nil shows none.
Gösterilen kol için gösterilen. Nil ise hiç gösterilmez.

### xAxis

> The spokes: whether their names are written about the chart (`labels`), how a name is written (`label`), and whether the spokes are drawn (`line`). Nil draws nothing of them.
Kollar: adlarının grafiğin çevresine yazılıp yazılmadığı (`labels`), bir adın nasıl yazıldığı (`label`) ve kolların çizilip çizilmediği (`line`). Nil ise onlardan hiçbir şey çizilmez.

### yAxis

> The axis of the values, out from the chart's middle: its ends, about how many values it marks, how a value is written, whether the marked values are written (`labels`) and whether a ring is drawn at each (`grid`). It starts at nought unless `startFromZero` or `min` says otherwise. Nil draws nothing of it.
Değerlerin ekseni, grafiğin ortasından dışarı: uçları, yaklaşık kaç değer işaretlediği, bir değerin nasıl yazıldığı, işaretli değerlerin yazılıp yazılmadığı (`labels`) ve her birinde bir halka çizilip çizilmediği (`grid`). `startFromZero` ya da `min` başka söylemedikçe sıfırdan başlar. Nil ise ondan hiçbir şey çizilmez.

## PantrixRadarSeries

> One web of a radar chart: the rows it is read from, the spoke each of them stands on and its value there.
Bir radar grafiğinin bir ağı: okunduğu satırlar, her birinin durduğu kol ve oradaki değeri.

> `x` says which spoke a row stands on: a name, or anything else that is equal to itself; the chart writes it with its axis' `label`, and as it writes itself where that is left out. `y` is the row's value there, and nil where it has none: the web goes from the value before it straight to the one after. A value that is no number, or has no end, is taken as none.
`x` bir satırın hangi kolda durduğunu söyler: bir ad ya da kendisine eşit olan başka bir şey; grafik onu ekseninin `label`'ıyla, o verilmemişse kendini yazdığı gibi yazar. `y` satırın oradaki değeridir, yoksa nil: ağ, ondan önceki değerden dümdüz sonrakine gider. Sayı olmayan ya da sonu olmayan bir değer yok sayılır.

### dash

> Whether its outline is drawn whole, in dashes or in dots: what a target is told from what was measured by. Nil, whole, and where the chart's patterns are on, its turn among the chart's series.
Çizgisinin kesintisiz mi, kesik mi, noktalı mı çizildiği: bir hedefi ölçülenden ayıran budur. Nil ise kesintisiz; grafiğin desenleri açıksa grafiğin serileri arasındaki sırasına göre.

### fillOpacity

> How much of its colour the web is filled with, where it is filled. At a fifth, webs that lie over each other show through each other; more sets a web apart from the rest. Every fill still lies under every outline.
Ağ doluysa, renginin ne kadarıyla doldurulduğu. Beşte birde üst üste gelen ağlar birbirinin içinden görünür; daha çoğu bir ağı ötekilerden ayırır. Her dolgu yine her çizginin altında durur.

### filled

> Whether the web is filled with a share of its colour, or is its outline alone.
Ağın renginin bir payıyla mı dolu olduğu, yoksa yalnızca çizgisinden mi oluştuğu.

### marker

> What marks each of its values. Shapes tell series apart where colours alone would not.
Değerlerinin her birini neyin işaretlediği. Biçimler, renklerin tek başına ayıramayacağı serileri ayırır.

### pattern

> The texture its fill is hatched with besides its colour, where it is filled. Nil, none, and where the chart's patterns are on, its turn among the chart's series.
Ağ doluysa dolgusunun, renginin yanı sıra tarandığı desen. Nil ise desen yoktur; grafiğin desenleri açıksa grafiğin serileri arasındaki sırasına düşen desendir.

### x

> The spoke a row stands on.
Bir satırın durduğu kol.

### marker

> What marks each of its values.
Değerlerinin her birini neyin işaretlediği.

### dash

> Whether its outline is drawn whole, in dashes or in dots, or nil for the chart's way.
Çizgisinin kesintisiz mi, kesik mi, noktalı mı çizildiği; grafiğe bırakmak için nil.

### pattern

> The texture its fill is hatched with besides its colour, or nil for the chart's way.
Dolgusunun, renginin yanı sıra tarandığı desen; grafiğe bırakmak için nil.

### fillOpacity

> How much of its colour the web is filled with, where it is filled: nought to one.
Ağ doluysa, renginin ne kadarıyla doldurulduğu: sıfırdan bire.

## PantrixRadialGrid

> How the rings of a round chart are drawn, a `PantrixRadarChart`'s or a `PantrixPolarChart`'s: the lines that mark its values about its middle.
Yuvarlak bir grafiğin, bir `PantrixRadarChart`'ın ya da bir `PantrixPolarChart`'ın halkalarının nasıl çizildiği: ortasının çevresinde değerlerini işaretleyen çizgiler.

### polygon

> Straight from one spoke to the next: a web.
Bir koldan sonrakine düz: bir ağ.

### circle

> Round.
Yuvarlak.
