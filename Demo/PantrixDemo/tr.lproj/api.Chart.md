## PantrixChart

> A chart of values along a run of places: lines and filled areas through the values each series has at each place, and bars up to them, with an axis of the places under them and an axis of the values beside them.
Bir dizi yer boyunca değerlerin grafiği: her serinin her yerdeki değerinden geçen çizgiler ve dolgulu alanlar, o değerlere çıkan çubuklar; altlarında yerlerin, yanlarında değerlerin ekseniyle.

> The chart is given its `series`, and each of them carries its own rows: what the series is drawn from, where a row stands and what its value is. The chart sets out every place any of them names, in the order they are first named. Series of different kinds are drawn in one chart, a line over bars, and need not be read from the same rows. The series that name the same `stack` stand on one another.
Grafiğe `series`'i verilir ve her seri kendi satırlarını taşır: serinin neyden çizildiğini, bir satırın nerede durduğunu ve değerinin ne olduğunu. Grafik, serilerden herhangi birinin adını verdiği her yeri ilk verildiği sırayla dizer. Farklı türden seriler aynı grafikte çizilir, çubukların üstünde bir çizgi gibi, ve aynı satırlardan okunmaları gerekmez. Aynı `stack` adını veren seriler üst üste durur.

> Around the series stand the chart's parts, each given by what describes it and taken away by nil: the axes, the `legend` and the `tooltip`. Left as they are, the axes write the places and round values with lines across the chart at them, the legend lists the series from the second on, and the tooltip shows the values at the place that is pointed at.
Serilerin çevresinde grafiğin parçaları durur; her biri kendisini tarif eden değerle verilir, nil ile kaldırılır: eksenler, `legend` ve `tooltip`. Oldukları gibi bırakılınca eksenler yerleri ve yuvarlak değerleri yazar, değerlerde grafik boyunca çizgiler olur; lejant ikinci seriden itibaren serileri listeler; tooltip gösterilen yerdeki değerleri gösterir.

> Where every place of the chart is a `Date`, the places are set out by time: in the order of time, as far from each other as their moments are, and the axis is marked at round moments; see `PantrixChartTime`. Numbers are names like any other unless the axis of places is `numeric`.
Her yeri bir `Date` olan grafikte yerler zamana göre dizilir: zaman sırasıyla, anları birbirinden ne kadar uzaksa o kadar aralıklı; eksen de yuvarlak anlara işaretlenir, bkz. `PantrixChartTime`. Sayılar da her ad gibidir, yerlerin ekseni `numeric` olmadıkça.

> A pointer over the chart points at the place nearest it; a finger does by a tap, or drawn along the chart, and a tap on the place it points at lets go of it. With the keyboard the chart is one stop: the arrows along the chart go from place to place, Home and End to the first and the last, and Escape lets go. Where the tooltip tells the series apart, the arrows up and down go from one series' value to the next. A press, Return or the space bar on a place calls `onSelect`.
Grafiğin üstündeki işaretçi en yakın yeri gösterir; parmak dokunarak ya da grafik boyunca sürüklenerek gösterir, gösterdiği yere bir dokunuş onu bırakır. Klavyeyle grafik tek duraktır: grafik boyunca oklar yerden yere, Home ve End ilk ve son yere gider, Escape bırakır. Tooltip serileri ayırıyorsa yukarı ve aşağı oklar bir serinin değerinden ötekine geçer. Bir yerde basış, Return ya da boşluk `onSelect`'i çağırır.

> To a screen reader the chart is its `accessibilityLabel`, then each place with the values the series have there; the legend's entries are switches. A chart of more than two hundred places is told by its label alone.
Ekran okuyucuya grafik önce `accessibilityLabel`'ıdır, sonra serilerin oradaki değerleriyle her yer; lejantın kayıtları birer anahtardır. İki yüzden çok yeri olan grafik yalnızca açıklamasıyla anlatılır.

> The chart fills the room it is given. In a page that scrolls, which gives it no height, its plot is as tall as the chart's style says and a legend above or under it adds its own. In a language read from the right the places run from the right and the values are written at the right.
Grafik verilen yeri doldurur. Ona yükseklik vermeyen, kayan bir sayfada çizim alanı grafiğin stilinin söylediği kadar yüksektir, üstündeki ya da altındaki lejant kendi yüksekliğini ekler. Sağdan okunan bir dilde yerler sağdan başlar ve değerler sağda yazılır.

### accessibilityLabel

> What the chart shows, in a few words, for a screen reader. Left out, the chart is announced by the names of its series.
Grafiğin ne gösterdiği, birkaç sözle, ekran okuyucu için. Verilmezse grafik serilerinin adlarıyla duyurulur.

### colors

> This chart's own colours, in place of the theme's.
Bu grafiğin kendi renkleri, temanınkilerin yerine.

### decimation

> How a line with more points in view than the plot has room for is drawn through fewer of them. Nil draws every point.
Görünen noktaları çizim alanının yer bulduğundan çok olan bir çizginin, onların daha azından nasıl çizildiği. Nil her noktayı çizer.

### empty

> What the chart shows in its plot while it has no value to draw, in the place of the theme's words for it.
Çizecek değeri yokken grafiğin, temanın bunun için olan sözünün yerine çizim alanında gösterdiği şey.

### export

> What lets the reader take the chart out of the app as a file, or nil for no such button.
Okuyucunun grafiği uygulamadan bir dosya olarak çıkarmasını sağlayan şey; böyle bir düğme olmasın diye nil.

### legend

> Where the names of the series stand. Nil shows none.
Serilerin adlarının durduğu yer. Nil hiç göstermez.

### marks

> The lines and the bands drawn in the plot besides the series.
Serilerin yanında çizim alanına çizilen çizgiler ve bantlar.

### onSelect

> Called with the value that is pressed: the one pointed at, or of the series nearest the press where the place's values are pointed at together.
Basılan değerle çağrılır: gösterilen değerle ya da yerin değerleri birlikte gösteriliyorsa basışa en yakın serinin değeriyle.

### orientation

> Which way the places go: along the chart's foot, as columns, or down its side, as horizontal bars, each name written across in the room of a line.
Yerlerin hangi yöne gittiği: grafiğin altı boyunca, dikey çubuklar olarak, ya da yanından aşağı, yatay çubuklar olarak; her ad bir satırlık yerde yatay yazılır.

### secondYAxis

> The second axis of the values, at the chart's other side: drawn where a series, or a mark at a value, is read by it, and not otherwise.
Değerlerin ikinci ekseni, grafiğin öbür yanında: bir seri ya da bir değerdeki bir işaret onunla okunuyorsa çizilir, yoksa çizilmez.

### series

> The series, in the order they are drawn and listed: a later one is drawn over an earlier. Their keys tell them apart.
Seriler, çizildikleri ve listelendikleri sırayla: sonraki, öncekinin üstüne çizilir. Onları anahtarları ayırır.

### stacking

> How the series of a stack stand on one another: as their values, or as their shares of the stack.
Bir yığının serilerinin üst üste nasıl durduğu: değerleri olarak ya da yığındaki payları olarak.

### state

> What the reader has hidden and what they point at: the chart's own where none is given.
Okuyucunun gizledikleri ve gösterdiği yer: verilmezse grafiğin kendisininki.

### style

> This chart's own changes to the theme's `PantrixChartStyle`.
Bu grafiğin, temanın `PantrixChartStyle`'ında yaptığı değişiklikler.

### tagKey

> The chart's automation key: the chart is `Chart_<tagKey>`, and inside it are its plot `Plot`, a place of it `Point_<number>` counted from one, the legend's entry of a series `Legend_<series' key>` and the tooltip `Tooltip`.
Grafiğin otomasyon anahtarı: grafik `Chart_<tagKey>` olur; içinde çizim alanı `Plot`, bir yeri birden sayılarak `Point_<number>`, bir serinin lejant kaydı `Legend_<series' key>`, tooltip `Tooltip` olur.

### tooltip

> What is shown for the place that is pointed at. Nil shows none.
Gösterilen yer için görünen şey. Nil hiç göstermez.

### xAxis

> The axis of the places, under the chart, or beside it in a horizontal chart. Nil draws nothing of it.
Yerlerin ekseni, grafiğin altında, yatay grafikte yanında. Nil ondan hiçbir şey çizmez.

### yAxis

> The axis of the values, beside the chart, or under it in a horizontal chart. Nil draws nothing of it.
Değerlerin ekseni, grafiğin yanında, yatay grafikte altında. Nil ondan hiçbir şey çizmez.

### zoom

> What lets the reader look closer at a part of the places and move along the rest. Nil shows all the places and no more.
Okuyucunun yerlerin bir kısmına yakından bakmasını ve geri kalanı boyunca kaydırmasını sağlayan şey. Nil bütün yerleri gösterir, başka bir şey yapmaz.

## PantrixChartSeries

> One run of values in a `PantrixChart`: what is drawn for it, and the rows it is read from.
Bir `PantrixChart`'taki bir değer dizisi: onun için ne çizildiği ve hangi satırlardan okunduğu.

> A series carries its own rows. Two series of one chart may be read from one list or from two, and need not stand at the same places: the chart sets out every place any of them names, in the order they are first named, and a series has no value where it names none.
Bir seri kendi satırlarını taşır. Bir grafiğin iki serisi aynı listeden ya da iki ayrı listeden okunabilir ve aynı yerlerde durmaları gerekmez: grafik, herhangi birinin adını verdiği her yeri ilk verildiği sırayla dizer; bir serinin adını vermediği yerde değeri yoktur.

> The kinds of series are the kinds of mark a chart draws: a `PantrixLineSeries`, which is an area too where it is filled, a `PantrixBarSeries`, a `PantrixRangeSeries` of two values at a place, a `PantrixWaterfallSeries` of steps, and a `PantrixCandlestickSeries` of four values at a place. Kinds mix in one chart. A chart draws these alone: a type of an app's own is none of them.
Seri türleri, bir grafiğin çizdiği işaret türleridir: dolgulu olduğunda bir alan da olan `PantrixLineSeries`, `PantrixBarSeries`, bir yerde iki değeri olan `PantrixRangeSeries`, adımlardan oluşan `PantrixWaterfallSeries` ve bir yerde dört değeri olan `PantrixCandlestickSeries`. Türler aynı grafikte karışır. Bir grafik yalnızca bunları çizer: uygulamanın kendi türü bunlardan biri olmaz.

### key

> What tells the series from the others of its chart, and stays the same while its values change: what the legend keeps a hidden series by, what a selection names, and what an event reports. Written as a test tag's key is, in small letters and digits.
Seriyi grafiğinin öteki serilerinden ayıran ve değerleri değişirken aynı kalan şey: lejantın gizlenen seriyi onunla tuttuğu, bir seçimin adını verdiği, bir olayın bildirdiği. Bir test etiketinin anahtarı gibi küçük harflerle ve rakamlarla yazılır.

### color

> The colour the series is drawn in. Nil, it is the theme's chart colour for its place among the series of the chart.
Serinin çizildiği renk. Nil ise temanın, serinin grafiğin serileri arasındaki yerine düşen grafik rengidir.

### stack

> What the series is stacked with. The series of a chart that name the same stack stand on one another at each place, in the order they are given. A value under nought goes down from nought. Nil, a series stands on nought by itself. A stack is of the series of one axis.
Serinin neyle yığıldığı. Bir grafiğin aynı yığının adını veren serileri her yerde, verildikleri sırayla üst üste durur. Sıfırın altındaki bir değer sıfırdan aşağı iner. Nil ise seri sıfırın üstünde tek başına durur. Bir yığın tek bir eksenin serilerinden oluşur.

### axis

> Which of the chart's axes of values the series is read by. A series on the second is set out by a scale of its own, written at the chart's other side: for values of another kind than the first axis', a share beside an amount.
Serinin, grafiğin değer eksenlerinden hangisiyle okunduğu. İkinci eksendeki seri, grafiğin öbür yanında yazılan kendi ölçeğiyle dizilir: ilk ekseninkinden başka türden değerler için, bir miktarın yanında bir pay gibi.

### labels

> The series' values written at its marks, or nil for none.
Serinin işaretlerinin yanına yazılan değerleri, hiçbiri için nil.

## PantrixLineSeries

> A series drawn as a line through its points, and as an area where the room under the line is filled.
Noktalarından geçen bir çizgi olarak, çizginin altı doldurulduğunda bir alan olarak çizilen seri.

> `x` says where a row stands along the chart: a name, a day, anything that is equal to itself; the chart writes it with its axis' `label`, and as it writes itself where that is left out. Where every row of the chart gives a moment, a `Date`, the places are set out by time: see `PantrixChartTime`. `y` is the row's value, and nil where it has none: what the line does there is `missing`'s to say. A value that is no number, or has no end, is taken as none.
`x` bir satırın grafik boyunca nerede durduğunu söyler: bir ad, bir gün, kendisine eşit olan herhangi bir şey; grafik onu ekseninin `label`'ıyla, o verilmezse kendini yazdığı gibi yazar. Grafiğin her satırı bir an, bir `Date` verdiğinde yerler zamana göre dizilir: bkz. `PantrixChartTime`. `y` satırın değeridir, değeri yoksa nil'dir: çizginin orada ne yaptığını `missing` söyler. Sayı olmayan ya da sonu olmayan bir değer yok sayılır.

### axis

> Which of the chart's axes of values the series is read by.
Serinin, grafiğin değer eksenlerinden hangisiyle okunduğu.

### color

> The colour the series is drawn in, or nil for the theme's.
Serinin çizildiği renk, temanınki için nil.

### curve

> How the line goes from a point to the next.
Çizginin bir noktadan sonrakine nasıl gittiği.

### dash

> Whether the line is drawn whole, in dashes or in dots, or nil for the chart's way.
Çizginin kesintisiz mi, kesik mi, noktalı mı çizildiği; grafiğe bırakmak için nil.

### data

> The rows, in the order the line goes through them.
Satırlar, çizginin onlardan geçtiği sırayla.

### fill

> What the room between the line and nought is filled with.
Çizgiyle sıfırın arasının neyle doldurulduğu.

### key

> What tells the series from the others of its chart.
Seriyi grafiğinin öteki serilerinden ayıran şey.

### labels

> The series' values written over its points, or nil for none.
Serinin noktalarının üstüne yazılan değerleri, hiçbiri için nil.

### marker

> What marks each point.
Her noktayı neyin işaretlediği.

### missing

> What the line does where a row has no value.
Bir satırın değeri olmadığında çizginin ne yaptığı.

### name

> What the series is called.
Serinin adı.

### pattern

> The texture its fill is drawn with, or nil for the chart's way.
Dolgusunun çizildiği desen; grafiğe bırakmak için nil.

### stack

> What the series is stacked with, or nil for a series by itself.
Serinin neyle yığıldığı, tek başına bir seri için nil.

### x

> Where a row stands along the chart.
Bir satırın grafik boyunca nerede durduğu.

### y

> A row's value, or nil where it has none.
Bir satırın değeri, yoksa nil.

### key

> What tells the series from the others of its chart, and stays the same while its values change.
Seriyi grafiğinin öteki serilerinden ayıran ve değerleri değişirken aynı kalan şey.

### color

> The colour the series is drawn in, or nil for the theme's chart colour for its place.
Serinin çizildiği renk; temanın, serinin yerine düşen grafik rengi için nil.

### fill

> What the room between the line and nought is filled with: nothing, for a line.
Çizgiyle sıfırın arasının neyle doldurulduğu: bir çizgi için hiçbir şeyle.

### marker

> What marks each point. A point with none before it and none after is always marked: a line through one point has nothing to show. Where the chart's patterns are on, a line that marks its points with none has a mark in turn from the fourth line of its chart on.
Her noktayı neyin işaretlediği. Öncesinde de sonrasında da nokta olmayan bir nokta her zaman işaretlenir: tek bir noktadan geçen çizginin gösterecek bir şeyi yoktur. Grafiğin desenleri açıksa, noktalarını hiçbir şeyle işaretlemeyen çizgi, grafiğinin dördüncü çizgisinden başlayarak sırayla bir işaret alır.

### dash

> Whether the line is drawn whole, in dashes or in dots: a way to tell a series by more than its colour, and what a forecast or a target is told from what was measured by. Nil, it is drawn whole, and where the chart's patterns are on, as its place among the chart's series says.
Çizginin kesintisiz mi, kesik mi, noktalı mı çizildiği: bir seriyi renginden fazlasıyla ayırmanın bir yolu ve bir tahmini ya da bir hedefi ölçülenden ayıran şey. Nil ise kesintisiz çizilir; grafiğin desenleri açıksa, grafiğin serileri arasındaki yerinin söylediği gibi.

### stack

> What the series is stacked with, or nil for a series that stands by itself.
Serinin neyle yığıldığı, tek başına duran bir seri için nil.

### labels

> The values written at the series' marks, or nil for none.
Serinin işaretlerinin yanına yazılan değerler, hiçbiri için nil.

### pattern

> The texture the room between the line and nought is filled with besides its colour, where it is filled. Nil, none, and where the chart's patterns are on, its turn by its place among the chart's series.
Çizgiyle sıfırın arası doluysa, oranın renginin yanında doldurulduğu desen. Nil ise hiçbiri; grafiğin desenleri açıksa, grafiğin serileri arasındaki yerine göre sırasındaki.

## PantrixBarSeries

> A series drawn as a bar at each of its places, from nought to its value.
Yerlerinin her birinde, sıfırdan değerine kadar bir çubuk olarak çizilen seri.

> The bars of a chart's series stand side by side at a place, each in its series' colour, and the series that name the same `stack` share one bar there, each on top of the one before it. A bar goes up from nought for a value over it and down for one under it; a row with no value has no bar.
Bir grafiğin serilerinin çubukları bir yerde yan yana durur, her biri serisinin renginde; aynı `stack` adını veren seriler orada tek bir çubuğu paylaşır, her biri bir öncekinin üstünde. Çubuk, sıfırın üstündeki bir değer için sıfırdan yukarı, altındaki için aşağı gider; değeri olmayan satırın çubuğu yoktur.

> A chart that has bars gives each place a band of its width, and a line of the same chart goes through the middles of the bands. Its axis of values starts at nought unless the axis says otherwise: a bar's length is read as an amount.
Çubuğu olan bir grafik her yere genişliğinden bir bant verir ve aynı grafiğin bir çizgisi bantların ortasından geçer. Değer ekseni, eksen başka söylemedikçe sıfırdan başlar: bir çubuğun uzunluğu miktar olarak okunur.

> A series `behind` the others takes no bar of its own at a place: its bar is as wide as all of the place's bars side by side, and is drawn before every series that is not behind, the volume of a day under its candle.
Ötekilerin arkasında (`behind`) duran seri bir yerde kendine ait bir çubuk almaz: çubuğu o yerin yan yana duran bütün çubukları kadar geniştir ve arkada olmayan her seriden önce çizilir; bir günün mumunun altındaki hacmi gibi.

### behind

> Whether the series' bars stand behind those of the other series, as wide as all of them.
Serinin çubuklarının, öteki serilerinkilerin arkasında, hepsi kadar geniş durup durmadığı.

### data

> The rows.
Satırlar.

### labels

> The series' values written at the ends of its bars, and inside the bars of a stack, or nil for none.
Serinin, çubuklarının ucuna ve bir yığının çubuklarının içine yazılan değerleri, hiçbiri için nil.

### pattern

> The texture the bars are drawn with, or nil for the chart's way.
Çubukların çizildiği desen; grafiğe bırakmak için nil.

### x

> Where a row stands along the chart: a name, a day, anything that is equal to itself.
Bir satırın grafik boyunca nerede durduğu: bir ad, bir gün, kendisine eşit olan herhangi bir şey.

### behind

> Whether the series' bars stand behind those of the other series, as wide as all of them, rather than beside them. A series behind is in no `stack`.
Serinin çubuklarının, öteki serilerinkilerin yanında değil arkasında, hepsi kadar geniş durup durmadığı. Arkada duran bir seri hiçbir `stack`'te değildir.

### pattern

> The texture the bars are drawn with besides their colour. Nil, none, and where the chart's patterns are on, its turn by its place among the chart's series.
Çubukların, renklerinin yanında çizildiği desen. Nil ise hiçbiri; grafiğin desenleri açıksa, grafiğin serileri arasındaki yerine göre sırasındaki.

## PantrixChartAxis

> An axis of a `PantrixChart`: what is written along it, the lines drawn from it, and, for an axis of values, how far it goes.
Bir `PantrixChart`'ın bir ekseni: boyunca ne yazıldığı, ondan çizilen çizgiler ve, değerlerin ekseni için, nereye kadar gittiği.

> A chart has an axis along which its series stand, the places their rows name, and an axis of the values they have there; a chart whose series are of two kinds of value, an amount and a share of it, has a second axis of values at its other side. Each takes what applies to it and leaves the rest: the places have no least and no most, the values no `label`.
Bir grafiğin, serilerinin boyunca durduğu bir ekseni vardır, satırlarının adını verdiği yerler; bir de orada taşıdıkları değerlerin ekseni. Serileri iki türden değer taşıyan grafiğin, bir miktar ve onun bir payı, öbür yanında ikinci bir değer ekseni vardır. Her eksen kendisine uyanı alır, gerisini bırakır: yerlerin en azı ve en çoğu yoktur, değerlerin de `label`'ı.

> Nil in the place of an axis draws nothing of it: no labels, no line, no grid. The series are set out by it all the same.
Bir eksenin yerine verilen nil ondan hiçbir şey çizmez: ne yazı, ne çizgi, ne kılavuz çizgisi. Seriler yine ona göre dizilir.

### format

> How a value of the axis is written.
Eksenin bir değerinin nasıl yazıldığı.

### grid

> Whether a line is drawn across the chart at each of the axis' marks, or nil for the chart's way.
Eksenin her işaretinde grafik boyunca bir çizgi çizilip çizilmediği; grafiğe bırakmak için nil.

### label

> How a place is written.
Bir yerin nasıl yazıldığı.

### labels

> Whether the places, or the values at the grid's lines, are written.
Yerlerin ya da kılavuz çizgilerindeki değerlerin yazılıp yazılmadığı.

### line

> Whether a line is drawn along the axis, or nil for the chart's way.
Eksen boyunca bir çizgi çizilip çizilmediği; grafiğe bırakmak için nil.

### max

> The most the axis shows.
Eksenin gösterdiği en çok değer.

### min

> The least value the axis shows.
Eksenin gösterdiği en az değer.

### numeric

> Whether places that are numbers stand where their numbers are.
Sayı olan yerlerin, sayılarının olduğu yerde durup durmadığı.

### placeLabel

> How a place is written where its name is more than its words.
Adı sözlerinden fazlası olan bir yerin nasıl yazıldığı.

### startFromZero

> Whether an axis of values takes nought in, or nil for the chart's way.
Bir değer ekseninin sıfırı içine alıp almadığı; grafiğe bırakmak için nil.

### ticks

> About how many values are marked, or nought for as many as have room.
Yaklaşık kaç değerin işaretlendiği; yeri olduğu kadarı için sıfır.

### time

> How places that are moments are written, and by which clock.
An olan yerlerin nasıl yazıldığı ve hangi saatle okunduğu.

### title

> What the axis measures, written beside it.
Eksenin neyi ölçtüğü, yanına yazılır.

### values

> The values marked, in the place of round steps.
Yuvarlak adımların yerine işaretlenen değerler.

### title

> What the axis measures, written beside it: under the places, and turned along the side of the values.
Eksenin neyi ölçtüğü, yanına yazılır: yerlerin altına ve değerlerin yanı boyunca döndürülerek.

### labels

> Whether the places, or the values at the grid's lines, are written. Where the places do not all have room, every second, or third, is written, and the same ones as the chart's width changes little.
Yerlerin ya da kılavuz çizgilerindeki değerlerin yazılıp yazılmadığı. Yerlerin hepsine yer olmadığında her ikincisi ya da üçüncüsü yazılır; grafiğin genişliği az değiştiğinde yine aynıları.

### line

> Whether a line is drawn along the axis. Left out, the places have one, under them, and the values have none.
Eksen boyunca bir çizgi çizilip çizilmediği. Verilmezse yerlerin altında bir çizgi vardır, değerlerin yoktur.

### grid

> Whether a line is drawn across the chart at each of the axis' marks. Left out, the values have them and the places do not; a second axis of values has them where the first axis is not drawn, at its own marks.
Eksenin her işaretinde grafik boyunca bir çizgi çizilip çizilmediği. Verilmezse değerlerin çizgileri vardır, yerlerin yoktur; ikinci bir değer ekseninin, ilk eksen çizilmediğinde, kendi işaretlerinde vardır.

### ticks

> About how many values are marked along an axis of values. They stand at round numbers, and no nearer each other than that many would: there may be fewer. Nought marks as many as have room.
Bir değer ekseni boyunca yaklaşık kaç değerin işaretlendiği. Yuvarlak sayılarda dururlar ve birbirlerine o kadarının duracağından yakın olmazlar: daha az olabilirler. Sıfır, yeri olduğu kadarını işaretler.

### values

> The values marked along an axis of values, in the place of round steps: `[0, 6, 12, 18, 24]` for the hours of a day. Those that lie between the axis' ends are marked; an end that is not named goes as far as the farthest of them and of the values the axis shows. A `numeric` axis of places marks the places it is given in the same way.
Bir değer ekseni boyunca, yuvarlak adımların yerine işaretlenen değerler: bir günün saatleri için `[0, 6, 12, 18, 24]`. Eksenin uçları arasında kalanlar işaretlenir; verilmeyen bir uç, bunların ve eksenin gösterdiği değerlerin en uzağına kadar gider. `numeric` bir yer ekseni de verilen yerleri aynı yolla işaretler.

### min

> The least value the axis shows. Left out, it is a round number under the least of the values, or nought where `startFromZero` says so.
Eksenin gösterdiği en az değer. Verilmezse değerlerin en azının altındaki yuvarlak bir sayıdır, `startFromZero` öyle diyorsa sıfırdır.

### max

> The most the axis shows. Left out, it is a round number over the most of the values.
Eksenin gösterdiği en çok değer. Verilmezse değerlerin en çoğunun üstündeki yuvarlak bir sayıdır.

### startFromZero

> Whether an axis of values starts at nought though every value is far over it, or ends there though every value is under it. Left out, it does where a series is filled or has bars, since their height is read as an amount, and does not for lines alone, whose rise and fall is what is read.
Bir değer ekseninin, her değer sıfırın çok üstünde olsa da orada başlayıp başlamadığı ya da her değer altında olsa da orada bitip bitmediği. Verilmezse bir seri dolguluysa ya da çubukluysa başlar, çünkü yükseklikleri miktar olarak okunur; yalnızca çizgiler varsa başlamaz, çünkü onlarda okunan iniş ve çıkıştır.

### format

> How a value of the axis is written: beside the axis, in the tooltip and to a screen reader. Left out, beside the axis a value is written short from ten thousand on, and everywhere else in full, in the theme's language.
Eksenin bir değerinin nasıl yazıldığı: eksenin yanında, tooltip'te ve ekran okuyucuya. Verilmezse eksenin yanında bir değer on binden itibaren kısa yazılır, başka her yerde tam, temanın diliyle.

### label

> How a place is written, given what a series' `x` gave for it: under the chart, as the tooltip's heading and to a screen reader. Left out, it is written as it writes itself, and a whole number in the theme's digits. In a chart whose places are moments it says how a place is written in the tooltip and to a screen reader, and the axis' marks are `time`'s to write.
Bir yerin, bir serinin `x`'inin onun için verdiğine göre nasıl yazıldığı: grafiğin altında, tooltip'in başlığı olarak ve ekran okuyucuya. Verilmezse kendini yazdığı gibi yazılır, tam sayıysa temanın rakamlarıyla. Yerleri an olan bir grafikte bir yerin tooltip'te ve ekran okuyucuya nasıl yazıldığını söyler; eksenin işaretlerini `time` yazar.

### time

> For a chart whose places are moments, every one a `Date`: how they are written and by which clock. Left out, in the theme's language and by the screen's `pantrixClock`.
Yerleri an, her biri bir `Date` olan bir grafik için: nasıl yazıldıkları ve hangi saatle okundukları. Verilmezse temanın diliyle ve ekranın `pantrixClock`'uyla.

### numeric

> Whether an axis of places whose places are all numbers sets them out by their numbers: in their order, as far apart as they are, with the axis marked at round numbers; and a mark of the chart at any number between them. Left out, numbers are names like any other, at even steps in the order the rows name them: years, the numbers of the weeks.
Yerlerinin hepsi sayı olan bir yer ekseninin onları sayılarına göre dizip dizmediği: sıralarıyla, birbirlerinden ne kadar uzaklarsa o kadar aralıklı; eksen yuvarlak sayılara işaretlenir, grafiğin bir işareti de aralarındaki herhangi bir sayıda durur. Verilmezse sayılar da her ad gibidir, satırların adlarını verdiği sırayla eşit aralıklarla dizilir: yıllar, haftaların numaraları.

### placeLabel

> How a place is written where its name is more than its words: a colour or a weight of its own, and a second line under it. It is read in the place of `label`. The tooltip's heading and a screen reader say both lines, and nothing of the colour.
Adı sözlerinden fazlası olan bir yerin nasıl yazıldığı: kendi rengi ya da kalınlığı ve altında ikinci bir satır. `label`'ın yerine okunur. Tooltip'in başlığı ve ekran okuyucu iki satırı da söyler, renkten bir şey söylemez.

## PantrixChartPlaceLabel

> How one place of a chart's axis of places is written, where its name is more than its words: what a `PantrixChartAxis`' `placeLabel` gives for each place.
Bir grafiğin yer ekseninin, adı sözlerinden fazlası olan bir yerinin nasıl yazıldığı: bir `PantrixChartAxis`'in `placeLabel`'ının her yer için verdiği şey.

### color

> What both lines are written in, or nil for the axis' own colour.
İki satırın da yazıldığı renk, eksenin kendi rengi için nil.

### secondLine

> What is written under the name, or nil for a name of one line.
Adın altına yazılan şey, tek satırlık bir ad için nil.

### text

> The place's name, as the axis writes it.
Yerin adı, eksenin yazdığı gibi.

### weight

> How heavy both lines are written, or nil for the axis' own weight.
İki satırın ne kadar kalın yazıldığı, eksenin kendi kalınlığı için nil.

### text

> The place's name, as the axis writes it: the line nearest the plot.
Yerin adı, eksenin yazdığı gibi: çizim alanına en yakın satır.

### secondLine

> What is written under the name, in a smaller type: a day's number with the name of its weekday under it, a month with its year. Where the names are turned, or written beside a turned plot, it follows the name on its line.
Adın altına daha küçük bir yazıyla yazılan şey: altında haftanın gününün adıyla bir günün numarası, yılıyla bir ay. Adlar eğik yazıldığında ya da yatay bir grafiğin yanına yazıldığında adın ardından aynı satırda gelir.

### color

> What both lines are written in, or nil for the axis' own colour. A colour that reads on the chart's ground is the caller's to choose.
İki satırın da yazıldığı renk, eksenin kendi rengi için nil. Grafiğin zemininde okunan bir renk seçmek çağıranın işidir.

### weight

> How heavy both lines are written, or nil for the axis' own weight. The axis makes room for a heavier name.
İki satırın ne kadar kalın yazıldığı, eksenin kendi kalınlığı için nil. Eksen daha kalın bir ada yer açar.

## PantrixChartYAxis

> Which of a chart's axes of values a series, or a mark at a value, is read by.
Bir serinin ya da bir değerdeki bir işaretin, grafiğin değer eksenlerinden hangisiyle okunduğu.

### first

> The chart's axis of values, written where lines start: its `yAxis`.
Grafiğin değer ekseni, satırların başladığı yanda yazılır: `yAxis`'i.

### second

> The chart's second axis of values, written at its other side: its `secondYAxis`.
Grafiğin ikinci değer ekseni, öbür yanında yazılır: `secondYAxis`'i.

## PantrixChartTime

> How a chart whose places are moments writes them, and by which clock: what its axis of places is given as its `time`.
Yerleri an olan bir grafiğin onları nasıl yazdığı ve hangi saatle okuduğu: yer eksenine `time`'ı olarak verilen şey.

> A chart's places are moments where every one of them is a `Date`. Such a chart sets its places out where their moments are, in the order of time, whatever the order of its rows: two days apart are twice as far from each other as one, and a day with no row is a gap. Its axis is marked at round moments, each hour, each day, each month, as many as have room, and each mark is written by what it counts in.
Bir grafiğin yerleri, her biri bir `Date` olduğunda andır. Böyle bir grafik yerlerini, satırlarının sırası ne olursa olsun, zaman sırasıyla anlarının olduğu yere dizer: arası iki gün olanlar, arası bir gün olanların iki katı uzaktır, satırı olmayan bir gün de bir boşluktur. Ekseni yuvarlak anlara işaretlenir, her saate, her güne, her aya, yeri olduğu kadarına; her işaret de neyle sayılıyorsa onunla yazılır.

> Nothing needs to be given: left out, moments are written in the theme's language and read by the screen's `pantrixClock`, the device's unless a test or a preview gives another.
Hiçbir şey vermek gerekmez: verilmezse anlar temanın diliyle yazılır ve ekranın `pantrixClock`'uyla okunur; bir test ya da önizleme başkasını vermedikçe cihazınkiyle.

> A market is open on some days and not on others, and a chart of its prices has gaps where it is closed. Places that are `gapless` stand at even steps instead, one after another in the order of time as names would, and the axis is marked at the first place of each round stretch of time, each day, each week, each month, as many as have room.
Bir borsa bazı günler açık, bazı günler kapalıdır ve fiyatlarının grafiğinde kapalı olduğu yerler boşluk olur. `gapless` olan yerler bunun yerine, adların duracağı gibi, zaman sırasıyla art arda eşit aralıklarla durur; eksen de her yuvarlak zaman diliminin, her günün, her haftanın, her ayın ilk yerine, yeri olduğu kadarına işaretlenir.

### format

> How a moment is written to a unit, or nil for the theme's way.
Bir anın bir birime kadar nasıl yazıldığı, temanınki için nil.

### gapless

> Whether the places stand at even steps.
Yerlerin eşit aralıklarla durup durmadığı.

### offset

> How far the chart's clock is ahead of UTC at a moment, in seconds, or nil for the screen's clock.
Grafiğin saatinin bir anda UTC'den kaç saniye ileride olduğu, ekranın saati için nil.

### format

> How a moment is written, given the moment and what it is written to: a mark of the axis to the unit its marks are apart by, and a place, in the tooltip and to a screen reader, to the finest unit the chart's places are told apart by. Left out, a mark is written short, an hour as `14:00`, a day as `Oct 13`, a month by its name and a January by its year, and a place in full, all in the theme's language.
Bir anın, kendisine ve neye kadar yazıldığına göre nasıl yazıldığı: eksenin bir işareti, işaretlerin arasındaki birime kadar; bir yer de, tooltip'te ve ekran okuyucuya, grafiğin yerlerini birbirinden ayıran en ince birime kadar. Verilmezse bir işaret kısa yazılır, bir saat `14:00`, bir gün `Oct 13`, bir ay adıyla, bir ocak yılıyla; bir yer ise tam yazılır; hepsi temanın diliyle.

### offset

> How far the clock the chart is read by is ahead of UTC at a moment, in seconds: what says which day a moment belongs to, and where a day starts. Left out, it is the screen's clock. For rows that are days of UTC it is `{ _ in 0 }`.
Grafiğin okunduğu saatin bir anda UTC'den kaç saniye ileride olduğu: bir anın hangi güne ait olduğunu ve bir günün nerede başladığını söyleyen şey. Verilmezse ekranın saatidir. Satırları UTC günleri olan veri için `{ _ in 0 }`'dır.

### gapless

> Whether the places stand at even steps, with no gap for the time between two of them where the rows have none: the days a market is closed. A mark of the chart at a moment between two places stands between them; one before the first place or after the last is not drawn.
Yerlerin, satırların bir şey taşımadığı aradaki zaman için boşluk bırakmadan eşit aralıklarla durup durmadığı: bir borsanın kapalı olduğu günler. Grafiğin, iki yer arasındaki bir andaki işareti aralarında durur; ilk yerden önceki ya da son yerden sonraki işaret çizilmez.

## PantrixChartTimeUnit

> What a chart's axis of time counts in, where it writes a moment: from the finest to the coarsest.
Bir grafiğin zaman ekseninin, bir anı yazarken neyle saydığı: en inceden en kabaya.

### second

> Seconds, the finest unit the axis counts in.
Saniyeler, eksenin saydığı en ince birim.

### day

> Days.
Günler.

### month

> Months.
Aylar.

### year

> Years, the coarsest unit the axis counts in.
Yıllar, eksenin saydığı en kaba birim.

## PantrixChartMark

> Something a `PantrixChart` draws in its plot besides its series, for them to be read by: a line at a value or at a place, or a band between two.
Bir `PantrixChart`'ın, serilerinin yanında, onlara göre okunsunlar diye çizim alanına çizdiği şey: bir değerde ya da bir yerde bir çizgi ya da ikisinin arasında bir bant.

> A mark at a value is drawn against the axis of values it names, and that axis goes far enough to show it. A mark at a place that no series of the chart names is not drawn. A mark that has a label is said to a screen reader after the chart's description, with the value or the place it stands at.
Bir değerdeki işaret, adını verdiği değer eksenine göre çizilir ve o eksen onu gösterecek kadar uzar. Grafiğin hiçbir serisinin adını vermediği bir yerdeki işaret çizilmez. Etiketi olan işaret, ekran okuyucuya grafiğin açıklamasından sonra, durduğu değerle ya da yerle söylenir.

> In a chart whose places are moments, each a `Date`, a mark at a place stands at any moment, whether a row names it or not: the hour of a release, the days of a holiday. The axis of time goes as far as a mark that stands before the rows or after them; one whose places stand at even steps does not, and a mark past its rows is not drawn. On a numeric axis of places a mark stands at any number in the same way.
Yerleri an, her biri bir `Date` olan bir grafikte bir yerdeki işaret, bir satır o anın adını versin ya da vermesin, herhangi bir anda durur: bir sürümün saati, bir tatilin günleri. Zaman ekseni, satırlardan önce ya da sonra duran bir işarete kadar uzar; yerleri eşit aralıklarla duran eksen uzamaz ve satırlarının dışındaki işaret çizilmez. Sayılara göre dizilen bir yer ekseninde de bir işaret aynı yolla herhangi bir sayıda durur.

> A scatter chart draws them too. Both of its axes are of values: a mark at a place stands there at a value of the axis along the chart.
Bir saçılım grafiği de onları çizer. Onun iki ekseni de değer eksenidir: bir yerdeki işaret orada, grafik boyunca uzanan eksenin bir değerinde durur.

### label

> What is written at the mark, and said of it to a screen reader. Nil, the mark has no words.
İşaretin yanına yazılan ve ekran okuyucuya onun için söylenen şey. Nil ise işaretin sözü yoktur.

### color

> The colour the mark is drawn in. Nil, it is the colour the axes are written in.
İşaretin çizildiği renk. Nil ise eksenlerin yazıldığı renktir.

### axis

> Which of the chart's axes of values the mark's values are read by. A mark at a place has no use for it.
İşaretin değerlerinin, grafiğin değer eksenlerinden hangisiyle okunduğu. Bir yerdeki işaretin bununla işi yoktur.

### labelPosition

> Where the label is written along the mark.
Etiketin işaret boyunca nereye yazıldığı.

### inFront

> Whether the mark is drawn over the series, and not behind them. Its label is written over the series either way, on a plate of the tooltip's colour.
İşaretin serilerin arkasına değil üstüne çizilip çizilmediği. Etiketi her iki durumda da serilerin üstüne, tooltip renginde bir zemine yazılır.

## PantrixChartReferenceLine

> A line through the plot: across it at a value, or up it at a place, one of the two.
Çizim alanından geçen bir çizgi: bir değerde boydan boya ya da bir yerde yukarı doğru; ikisinden biri.

> It is drawn over the series unless it says otherwise, as wide as the style's `markLineWidth`. Its label is written over a line across the plot, or under it where it is too near the plot's top, and beside a line up the plot; at its end unless it says otherwise.
Başka söylenmedikçe serilerin üstüne, stilin `markLineWidth`'i kadar kalın çizilir. Etiketi, çizim alanı boyunca uzanan bir çizginin üstüne, alanın tepesine çok yakınsa altına yazılır; yukarı doğru bir çizginin yanına. Başka söylenmedikçe çizginin sonundadır.

### axis

> Which of the chart's axes of values the value is read by.
Değerin, grafiğin değer eksenlerinden hangisiyle okunduğu.

### color

> The colour of the line, or nil for the colour the axes are written in.
Çizginin rengi, eksenlerin yazıldığı renk için nil.

### dash

> Whether the line is drawn whole, in dashes or in dots.
Çizginin kesintisiz mi, kesik mi, noktalı mı çizildiği.

### inFront

> Whether the line is drawn over the series.
Çizginin serilerin üstüne çizilip çizilmediği.

### label

> What is written at the line, or nil for no words.
Çizginin yanına yazılan şey, söz olmasın diye nil.

### labelPosition

> Where the label is written along the line.
Etiketin çizgi boyunca nereye yazıldığı.

### x

> The place the line stands at, or nil for a line at a value.
Çizginin durduğu yer, bir değerdeki çizgi için nil.

### y

> The value the line stands at, or nil for a line at a place.
Çizginin durduğu değer, bir yerdeki çizgi için nil.

> The value the line stands at.
Çizginin durduğu değer.

### x

> The place the line stands at: what a series' `x` gives for that place.
Çizginin durduğu yer: bir serinin `x`'inin o yer için verdiği şey.

### label

> What is written at the mark, and said of it to a screen reader.
İşaretin yanına yazılan ve ekran okuyucuya onun için söylenen şey.

### color

> The colour the mark is drawn in, or nil for the colour the axes are written in.
İşaretin çizildiği renk, eksenlerin yazıldığı renk için nil.

### axis

> Which of the chart's axes of values the mark's values are read by.
İşaretin değerlerinin, grafiğin değer eksenlerinden hangisiyle okunduğu.

### inFront

> Whether the mark is drawn over the series, and not behind them.
İşaretin serilerin arkasına değil üstüne çizilip çizilmediği.

## PantrixChartMarkLabelPosition

> Where a `PantrixChartMark`'s label is written along it.
Bir `PantrixChartMark`'ın etiketinin işaret boyunca nereye yazıldığı.

> Along a line across the plot, and along any band, it goes as lines go: from the side lines start at to the side they end at. Along a line up the plot it goes as values go, from the line's foot to its top.
Çizim alanı boyunca uzanan bir çizgide ve her bantta satırların gittiği yöne gider: satırların başladığı yandan bittiği yana. Yukarı doğru bir çizgide değerlerin gittiği yöne, çizginin dibinden tepesine gider.

### start

> At the side lines start at, or at the foot of a line up the plot.
Satırların başladığı yanda ya da yukarı doğru bir çizginin dibinde.

### center

> Half-way along.
Yolun yarısında.

### end

> At the side lines end at, or at the top of a line up the plot.
Satırların bittiği yanda ya da yukarı doğru bir çizginin tepesinde.

## PantrixChartStacking

> How the series of a stack stand on one another in a `PantrixChart`: as their values, or as their shares of what the stack comes to at each place.
Bir `PantrixChart`'ta bir yığının serilerinin üst üste nasıl durduğu: değerleri olarak ya da yığının her yerdeki toplamından aldıkları paylar olarak.

### normal

> As their values: a stack is as tall as its series' values come to.
Değerleri olarak: bir yığın, serilerinin değerlerinin toplamı kadar yüksektir.

### percent

> As their shares: every stack is as tall as every other, a hundred percent, and each series takes its share of it. The axis the stacks are read by writes shares, where it writes nothing of its own; the tooltip writes a value with its share after it, and a label the share. A series in no stack is drawn as its values all the same: read it by the second axis.
Payları olarak: her yığın ötekiler kadar, yüzde yüz yüksektir ve her seri ondan payını alır. Yığınların okunduğu eksen, kendi yazımı yoksa pay yazar; tooltip bir değeri ardından payıyla, etiket payı yazar. Hiçbir yığında olmayan bir seri yine değerleri olarak çizilir: onu ikinci eksenle oku.

## PantrixChartReferenceBand

> A band of the plot, shaded: across it between two values, or up it between two places, one of the two.
Çizim alanının gölgelenmiş bir bandı: iki değerin arasında boydan boya ya da iki yerin arasında yukarı doğru; ikisinden biri.

> A band with one end goes from it to the end of the axis: `y1` alone up to the axis' top and `y2` alone from its foot, `x1` alone on to the last place and `x2` alone from the first. Between two places of a chart with bars it takes in the bars of both.
Tek ucu olan bant oradan eksenin sonuna gider: yalnızca `y1` eksenin tepesine kadar, yalnızca `y2` dibinden başlayarak, yalnızca `x1` son yere kadar, yalnızca `x2` ilk yerden başlayarak. Çubuğu olan bir grafiğin iki yeri arasında ikisinin de çubuklarını içine alır.

> It is drawn behind the series unless it says otherwise, in a tint of its colour, as much of it as the style's `markBandOpacity` says. Its label is written inside it at its top.
Başka söylenmedikçe serilerin arkasına, renginin bir tonunda, stilin `markBandOpacity`'sinin söylediği kadarıyla çizilir. Etiketi içine, tepesine yazılır.

### axis

> Which of the chart's axes of values the values are read by.
Değerlerin, grafiğin değer eksenlerinden hangisiyle okunduğu.

### color

> The colour the band is a tint of, or nil for the colour the axes are written in.
Bandın bir tonu olduğu renk, eksenlerin yazıldığı renk için nil.

### inFront

> Whether the band is drawn over the series.
Bandın serilerin üstüne çizilip çizilmediği.

### label

> What is written in the band, or nil for no words.
Bandın içine yazılan şey, söz olmasın diye nil.

### labelPosition

> Where the label is written along the band.
Etiketin bant boyunca nereye yazıldığı.

### x1

> The place the band starts at, or nil for the first.
Bandın başladığı yer, ilk yer için nil.

### x2

> The place it ends at, or nil for the last.
Bittiği yer, son yer için nil.

### y1

> The value the band starts at, or nil for the axis' foot.
Bandın başladığı değer, eksenin dibi için nil.

### y2

> The value it ends at, or nil for the axis' top.
Bittiği değer, eksenin tepesi için nil.

### y1

> The value the band starts at.
Bandın başladığı değer.

### y2

> The value it ends at.
Bittiği değer.

### x1

> The place the band starts at: what a series' `x` gives for that place.
Bandın başladığı yer: bir serinin `x`'inin o yer için verdiği şey.

### x2

> The place it ends at.
Bittiği yer.

## PantrixChartDataLabels

> The values of a series written in the chart, each at its mark: over a point of a line, at the end of a bar, and inside a bar of a stack, in the one of black and white that reads better on the bar's colour.
Bir serinin grafiğe yazılan değerleri, her biri işaretinin yanında: bir çizginin noktasının üstünde, bir çubuğun ucunda ve bir yığının çubuğunun içinde; orada siyahla beyazdan, çubuğun renginin üstünde daha iyi okunanıyla.

> A value has its label where the label has room. Placed by itself, one that would stand on another, or reach out of the chart, is written under its point instead, or inside the end of its bar; where it has no room there either it is left out, as is one that a bar is too small to hold. Placed where its `position` says, it has no other place. The tooltip and the screen reader still have the value. A chart of more than two hundred places writes none.
Bir değerin etiketi, etiketin yeri olduğunda yazılır. Kendi yerini bulan bir etiket, bir başkasının üstüne gelecekse ya da grafikten taşacaksa noktasının altına ya da çubuğunun ucunun içine yazılır; orada da yeri yoksa atlanır, bir çubuğun tutamayacağı kadar büyük olan da öyle. `position`'ının söylediği yere yazılanın başka yeri yoktur. Değer tooltip'te ve ekran okuyucuda yine vardır. İki yüzden çok yeri olan bir grafik hiçbirini yazmaz.

> A line the chart draws to read the values by, through a label, is covered where the label is.
Grafiğin, değerler okunsun diye çizdiği bir çizgi bir etiketin içinden geçiyorsa etiketin olduğu yerde örtülür.

> Its `position`, its `total` and its `priority` are of a chart with axes: a pie and a heatmap write their labels where they do.
`position`'ı, `total`'ı ve `priority`'si eksenli bir grafiğindir: pasta ve ısı haritası etiketlerini kendi yerlerine yazar.

### format

> How a value is written, or nil for the axis' way.
Bir değerin nasıl yazıldığı; eksene bırakmak için nil.

### position

> Where on its bar a value is written.
Bir değerin, çubuğunun neresine yazıldığı.

### priority

> Which of the series' values has its label first where two would stand on each other.
Üst üste gelecek iki etiketten serinin hangi değerininkinin önce yazıldığı.

### total

> Whether what a stack of the series comes to at each place is written past its end.
Serinin bir yığınının her yerdeki toplamının, yığının ucunun ötesine yazılıp yazılmadığı.

### format

> How a value is written. Left out, it is written as the axis the series is read by writes its values, and where that says nothing in the theme's language, short from ten thousand on. In a stack that stands as shares, it is given a value's share, and left out the share is written as a share of a hundred.
Bir değerin nasıl yazıldığı. Verilmezse serinin okunduğu eksenin değerlerini yazdığı gibi, o da bir şey söylemiyorsa temanın diliyle, on binden itibaren kısa yazılır. Paylar olarak duran bir yığında ona bir değerin payı verilir; verilmezse pay yüzde olarak yazılır.

### position

> Where on its bar a value is written. A point of a line has its label over it, or under it where it has no room over it, whatever this says.
Bir değerin, çubuğunun neresine yazıldığı. Bir çizginin noktasının etiketi, bu ne derse desin, noktanın üstünde, orada yeri yoksa altındadır.

### total

> Whether what a stack of the series comes to at each place is written past its end: over the stack where it comes to nought or more, and under it where it comes to less. One series of the stack asking for it is enough.
Serinin bir yığınının her yerdeki toplamının, yığının ucunun ötesine yazılıp yazılmadığı: toplam sıfır ya da üstündeyse yığının üstüne, altındaysa altına. Yığının bir serisinin istemesi yeter.

### priority

> Which of the series' values has its label first where two would stand on each other. What a stack comes to is written before the values of any series.
Üst üste gelecek iki etiketten serinin hangi değerininkinin önce yazıldığı. Bir yığının toplamı her serinin değerlerinden önce yazılır.

## PantrixChartDataLabelPosition

> Where on its bar a value's label is written. Along a bar, the end is where its value is, and the start where the bar stands: on nought, on the bar of its stack before it, at the lower value of a range.
Bir değerin etiketinin, çubuğunun neresine yazıldığı. Bir çubuk boyunca uç, değerinin olduğu yer, baş ise çubuğun durduğu yerdir: sıfır, yığınındaki bir önceki çubuk, bir aralığın alt değeri.

### auto

> Where it has room: past the end of a bar that stands by itself, or inside that end where it has none there; in the middle of a bar of a stack.
Yeri olan yerde: tek başına duran bir çubuğun ucunun ötesinde, orada yeri yoksa o ucun içinde; bir yığının çubuğunun ortasında.

### outside

> Past the end of the bar. In a stack, where the bar of the next value stands, it is written inside the end of its own bar instead.
Çubuğun ucunun ötesinde. Bir yığında, bir sonraki değerin çubuğunun durduğu yerde, onun yerine kendi çubuğunun ucunun içine yazılır.

### insideEnd

> Inside the bar, at its end.
Çubuğun içinde, ucunda.

### center

> In the middle of the bar.
Çubuğun ortasında.

### insideStart

> Inside the bar, at its start.
Çubuğun içinde, başında.

## PantrixChartLegend

> A chart's legend: where the names of its series stand, each beside a sample of how the series is drawn.
Bir grafiğin lejantı: serilerinin adlarının, her biri serinin nasıl çizildiğini gösteren bir örneğin yanında durduğu yer.

> A chart of one series has no legend: what the one line is belongs in the words around the chart. `always` gives it one all the same.
Tek serili bir grafiğin lejantı yoktur: o tek çizginin ne olduğu grafiğin çevresindeki sözlere aittir. `always` yine de ona bir lejant verir.

> An entry is a switch for its series. Pressed, it takes the series out of the chart, and the chart is drawn for the series that are left; pressed again, it brings the series back. The entry stays, drawn faint, so that what was taken out can be brought back. A screen reader hears each entry as a switch, with the series' name and whether it is on.
Bir kayıt, serisinin anahtarıdır. Basılınca seriyi grafikten çıkarır ve grafik kalan seriler için çizilir; yeniden basılınca seriyi geri getirir. Kayıt soluk çizilerek yerinde kalır, çıkarılan böylece geri getirilebilir. Ekran okuyucu her kaydı bir anahtar olarak, serinin adıyla ve açık olup olmadığıyla duyar.

### alignment

> Where in the room it has the legend stands.
Lejantın, kendisine ayrılan yerin neresinde durduğu.

### always

> Whether a chart of one series has a legend too.
Tek serili bir grafiğin de lejantının olup olmadığı.

### position

> Which side of the chart the legend stands on.
Lejantın grafiğin hangi yanında durduğu.

### toggles

> Whether pressing an entry takes its series out of the chart and brings it back.
Bir kayda basmanın serisini grafikten çıkarıp geri getirip getirmediği.

### position

> Which side of the chart the legend stands on. Above and under it the entries stand in a row, on as many lines as they need; beside it they stand under each other.
Lejantın grafiğin hangi yanında durduğu. Üstünde ve altında kayıtlar gerektiği kadar çok satırda yan yana durur; yanında alt alta dururlar.

### alignment

> Where in the room it has the legend stands: along the chart's width above and under it, and from the chart's top beside it.
Lejantın, kendisine ayrılan yerin neresinde durduğu: üstte ve altta grafiğin genişliği boyunca, yanda grafiğin tepesinden başlayarak.

## PantrixChartLegendPosition

> Which side of a chart its legend stands on.
Lejantın, bir grafiğin hangi yanında durduğu.

### top

> Over the chart.
Grafiğin üstünde.

### bottom

> Under the chart: where a legend stands unless told.
Grafiğin altında: başka söylenmedikçe bir lejantın durduğu yer.

### start

> Where lines start: the left of the chart, and the right in a language read from the right.
Satırların başladığı yanda: grafiğin solunda, sağdan okunan bir dilde sağında.

### end

> Where lines end.
Satırların bittiği yanda.

## PantrixChartLegendAlignment

> Where a legend stands in the room it has along its side of the chart.
Bir lejantın, grafiğin kendi yanında ona ayrılan yerin neresinde durduğu.

### start

> At the start of its side: the left, and the right in a language read from the right.
Yanının başında: solda, sağdan okunan bir dilde sağda.

### center

> In the middle of its side: where it stands unless told.
Yanının ortasında: başka söylenmedikçe durduğu yer.

### end

> At the end of its side.
Yanının sonunda.

## PantrixChartTooltip

> A chart's tooltip: the values at the place that is pointed at, on a small card beside it.
Bir grafiğin tooltip'i: gösterilen yerdeki değerler, yerin yanındaki küçük bir kartta.

> It comes up under a pointer, where a finger touches the chart or is drawn along it, and at the place the arrow keys have gone to. It goes when the pointer leaves, at a second touch on the place, and at Escape. It stands inside the chart, beside the place and on the side that has room for it. In a chart too narrow to have room on either side it stands over the place, at the end of the plot that the place's values are not at. It takes no press: what is under it is pressed as if it were not there.
İşaretçinin altında, parmağın grafiğe dokunduğu ya da grafik boyunca sürüklendiği yerde ve ok tuşlarının gittiği yerde açılır. İşaretçi ayrılınca, yere ikinci kez dokununca ve Escape ile kapanır. Grafiğin içinde, yerin yanında, kendisine yer olan yanda durur. İki yanında da yeri olmayacak kadar dar bir grafikte yerin üstünde, çizim alanının o yerin değerlerinin olmadığı ucunda durur. Basış almaz: altındakine, o orada yokmuş gibi basılır.

> A tooltip that pins stays where a place is pressed: a press on another place moves it there, and a close at its head, Escape and a second touch on the place close it. A place the screen sets as the chart state's `selection`, or the keys go to, is held the same way.
Sabitlenen bir tooltip basılan yerde kalır: başka bir yere basmak onu oraya taşır; başındaki kapatma düğmesi, Escape ve yere ikinci bir dokunuş onu kapatır. Ekranın grafiğin durumunda `selection` olarak verdiği ya da tuşların gittiği yer de böyle tutulur.

> Nil in its place shows none. The place pointed at is still marked, and still told to the chart's state.
Yerine verilen nil hiç göstermez. Gösterilen yer yine işaretlenir ve yine grafiğin durumuna söylenir.

### content

> The card's own content, in the place of the heading and the rows: given the values at the place, the one pointed at where the series are told apart. The card around it stays the chart's. Written with its name, `PantrixChartTooltip(content: { … })`: a closure alone after the call is `format`.
Kartın, başlığın ve satırların yerine kendi içeriği: yerdeki değerleri alır, seriler ayrılıyorsa gösterileni. Çevresindeki kart grafiğin kalır. Adıyla yazılır, `PantrixChartTooltip(content: { … })`: çağrının ardından tek başına gelen bir closure `format`'tır.

### crosshair

> Whether the place is marked across the chart.
Yerin grafik boyunca işaretlenip işaretlenmediği.

### format

> How a value is written in the tooltip and to a screen reader, or nil for the axis' way.
Bir değerin tooltip'te ve ekran okuyucuya nasıl yazıldığı; eksene bırakmak için nil.

### pin

> Whether a press holds the tooltip open until the reader closes it.
Bir basışın tooltip'i, okuyucu onu kapatana kadar açık tutup tutmadığı.

### shared

> Whether the tooltip is of the place, with the value every series has there, or of the one series nearest the pointer.
Tooltip'in, her serinin oradaki değeriyle yerin mi, yoksa işaretçiye en yakın tek serinin mi olduğu.

> Whether the tooltip is of the place, with the value every series has there, or of the one series nearest the pointer. Together is how a chart is read at a place, and under a finger it asks for no aim; apart suits a chart whose series are read each on its own.
Tooltip'in, her serinin oradaki değeriyle yerin mi, yoksa işaretçiye en yakın tek serinin mi olduğu. Birlikte, bir grafiğin bir yerde nasıl okunduğudur ve parmağın nişan almasını istemez; ayrı ayrı, serileri tek tek okunan bir grafiğe uyar.

### crosshair

> Whether the place is marked across the chart: by a line through it, and in a chart with bars by a shade over its band.
Yerin grafik boyunca işaretlenip işaretlenmediği: içinden geçen bir çizgiyle, çubuğu olan bir grafikte bandının üstündeki bir gölgeyle.

### format

> How a value is written in the tooltip and to a screen reader, where that is not how the axis writes it. Left out, the axis' `format` writes them, and the theme's language where the axis has none.
Bir değerin tooltip'te ve ekran okuyucuya, eksenin yazdığı gibi yazılmayacaksa nasıl yazıldığı. Verilmezse eksenin `format`'ı yazar, eksenin de yoksa temanın dili.

### pin

> Whether a press holds the tooltip open, with a close at its head, until the reader closes it or presses another place.
Bir basışın tooltip'i, başında bir kapatma düğmesiyle, okuyucu onu kapatana ya da başka bir yere basana kadar açık tutup tutmadığı.

## PantrixChartZoom

> What lets a reader look closer at a part of a chart: given to a chart as its `zoom`, it lets them bring a part of the chart's places into view, as wide as the chart, and move along the rest.
Okuyucunun bir grafiğin bir kısmına yakından bakmasını sağlayan şey: bir grafiğe `zoom`'u olarak verilir, okuyucu da grafiğin yerlerinin bir kısmını grafik genişliğinde görünüme getirir ve geri kalanı boyunca kaydırır.

> The part in view is kept in the chart's `PantrixChartState`, as its `window`: a screen reads it there, and sets it with `zoom(to:)` and `resetZoom()`. Two charts given one state show the same part of their places. A Gantt chart given a zoom looks closer at its time the same way, and a scatter chart at its two values, the part up its side kept as the state's `valueWindow`; neither has a navigator.
Görünen kısım grafiğin `PantrixChartState`'inde, `window`'u olarak tutulur: ekran onu oradan okur, `zoom(to:)` ve `resetZoom()` ile söyler. Aynı durumu alan iki grafik yerlerinin aynı kısmını gösterir. Yakınlaştırma verilen bir Gantt grafiği zamanına aynı yolla yakından bakar, bir saçılım grafiği de iki değerine; dikeydeki kısım durumun `valueWindow`'unda tutulur. İkisinin de gezgin şeridi yoktur.

> With fingers: two moved apart look closer about the point between them, and two moved along the chart take the places with them. One finger points at a place, as in any chart.
Parmakla: birbirinden uzaklaşan iki parmak aralarındaki noktanın çevresinde yakınlaştırır, grafik boyunca birlikte kayan iki parmak yerleri de götürür. Tek parmak her grafikteki gibi bir yeri gösterir.

> With a pointer: a trackpad's pinch looks closer about the place under the pointer, and so does a wheel turned while Command or Control is held; a wheel turned along the places moves along them, and so does a drag, while a part of them is in view. Any other turn is left to the page.
İşaretçiyle: izleme dörtgeninde iki parmağı açmak işaretçinin altındaki yere yakınlaşır, Command ya da Control basılıyken çevrilen tekerlek de; yerler boyunca çevrilen tekerlek yerler boyunca kaydırır, yerlerin bir kısmı görünürken sürüklemek de. Başka her çevirme sayfaya bırakılır.

> With the keyboard, on the chart: plus looks closer and minus further off, about the place that is pointed at, nought shows all the places again, and the arrows bring the place they go to into view.
Klavyeyle, grafiğin üstünde: artı yakınlaştırır, eksi uzaklaştırır, ikisi de gösterilen yerin çevresinde; sıfır bütün yerleri yeniden gösterir, oklar gittikleri yeri görünüme getirir.

> With the `buttons`, for whoever has none of those, or would rather not drag: back and on along the places, further off, closer, and all the places again.
Düğmelerle (`buttons`), bunların hiçbiri olmayan ya da sürüklemek istemeyen için: yerler boyunca geri ve ileri, uzaklaştır, yakınlaştır ve yeniden bütün yerler.

> With the `navigator`, a strip under the chart, or beside one whose places go down its side, that all the places lie on: the part in view is marked on it, dragged along it, and made wider and narrower by its two ends.
Gezgin şeridiyle (`navigator`), grafiğin altında, yerleri yanından aşağı giden grafikte ise yanında, bütün yerlerin üstünde durduğu bir şerit: görünen kısım onun üstünde işaretlidir, şerit boyunca sürüklenir ve iki ucundan genişletilip daraltılır.

> The axes of values stay as all the values have them, so that they hold still while the reader moves along the places; where the chart is to fit its values, they are made again for the values in view as it is looked at closer.
Değer eksenleri bütün değerlerin gerektirdiği gibi kalır, okuyucu yerler boyunca kaydırırken böylece oynamazlar; grafik değerlerine oturacaksa, yakından bakıldıkça görünen değerlere göre yeniden kurulurlar.

### buttons

> Whether the chart has its row of buttons.
Grafiğin düğme satırı olup olmadığı.

### closest

> How many times closer than all its places the chart may be looked at, at the most.
Grafiğe, bütün yerlerine göre en çok kaç kat yakından bakılabileceği.

### fitValues

> Whether the axes of values are made for the places in view.
Değer eksenlerinin görünen yerlere göre kurulup kurulmadığı.

### navigator

> Whether the chart has the strip that all its places lie on.
Grafiğin, bütün yerlerinin üstünde durduğu şeridi olup olmadığı.

### closest

> How many times closer than all its places the chart may be looked at, at the most: twenty shows a twentieth of them. One or more.
Grafiğe, bütün yerlerine göre en çok kaç kat yakından bakılabileceği: yirmi, yerlerin yirmide birini gösterir. Bir ya da daha çok.

### buttons

> Whether the chart has its row of buttons, above its plot at the side lines end at.
Grafiğin, çizim alanının üstünde, satırların bittiği yanda düğme satırı olup olmadığı.

### navigator

> Whether the chart has the strip under its plot, or beside it where its places go down its side. It is as tall, or as wide, as the chart's style says, its `navigatorHeight`.
Grafiğin, çizim alanının altında, yerleri yanından aşağı giden grafikte ise yanında şeridi olup olmadığı. Grafiğin stilinin söylediği kadar, `navigatorHeight`'ı kadar yüksek ya da geniştir.

### fitValues

> Whether the axes of values are made for the values of the places in view, and the marks, while a part of the places is in view: as an axis is made for all of them, from nought where it takes nought in and between the ends it is given where it has them.
Yerlerin bir kısmı görünürken değer eksenlerinin, görünen yerlerin değerlerine ve işaretlere göre kurulup kurulmadığı: bütün yerler için kurulan bir eksen gibi, sıfırı içine alan eksende sıfırdan, uçları verilmiş eksende o uçlar arasında.

## PantrixChartDecimation

> What a chart does with a line, or with the band of a range, that has more points in view than it can draw apart: given to a chart as its `decimation`, it draws the line, or both lines of the band, through some of them, straight from one to the next, and the points have no marks. A chart given none draws every point, as many as there are.
Görünen noktaları ayrı ayrı çizilemeyecek kadar çok olan bir çizgiye ya da bir aralığın bandına grafiğin ne yaptığı: bir grafiğe `decimation`'ı olarak verilince çizgiyi ya da bandın iki çizgisini, noktaların bir kısmından, birinden ötekine düz olarak geçirir ve noktaların işaretleri olmaz. Verilmeyen grafik her noktayı, kaç tane olursa olsun, çizer.

### algorithm

> Which of the points are kept.
Noktalardan hangilerinin tutulduğu.

### threshold

> How many places of a line may be in view before it is thinned, or nil for twice as many as the plot is points wide.
Seyreltilmeden önce bir çizginin en çok kaç yerinin görünebileceği; çizim alanının punto olarak genişliğinin iki katı için nil.

> How many places of a line may be in view before it is thinned. Left out, twice as many as the plot is points wide.
Seyreltilmeden önce bir çizginin en çok kaç yerinin görünebileceği. Verilmezse çizim alanının punto olarak genişliğinin iki katı.

## PantrixChartDecimationAlgorithm

> How a line with more points in view than its plot has room for is drawn through fewer of them.
Görünen noktaları çizim alanının yer bulduğundan çok olan bir çizginin, onların daha azından nasıl çizildiği.

### minMax

> Of the values that stand in one column of the plot, a point wide, the first, the highest, the lowest and the last: the line goes as high and as low there as the whole line would, its peaks and its dips among them.
Çizim alanının bir punto genişliğindeki bir kolonunda duran değerlerden ilki, en yükseği, en düşüğü ve sonuncusu: çizgi orada, tepeleri ve çukurlarıyla birlikte, bütün çizginin çıkacağı kadar yükseğe çıkar, ineceği kadar aşağı iner.

### lttb

> As many values as the plot is points wide, each the one of its share of the values that makes the largest triangle with the one kept before it and the share after it (Largest-Triangle-Three-Buckets, Steinarsson, 2013): the line keeps its shape with a value to a point, though a peak between two kept ones is cut off.
Çizim alanı kaç punto genişse o kadar değer; her biri, değerlerden payına düşenler içinde, kendinden önce tutulanla ve sonraki payla en büyük üçgeni kuran (Largest-Triangle-Three-Buckets, Steinarsson, 2013): çizgi punto başına bir değerle şeklini korur, ama tutulan iki değer arasındaki bir tepe kesilir.

## PantrixChartPattern

> A texture a chart's fill is drawn with besides its colour: what tells two series apart for a reader who cannot tell their colours apart, on a screen, in the legend, in the tooltip and in a file the chart is exported as.
Bir grafiğin dolgusunun renginin yanında çizildiği bir desen: renklerini ayırt edemeyen bir okuyucu için iki seriyi birbirinden ayıran şey; ekranda, lejantta, tooltip'te ve grafiğin dışa aktarıldığı dosyada.

> The texture is cut into the fill in the colour of what the chart stands on, as grooves are: a bar stays its colour, with lines or dots across it.
Desen dolgunun içine, grafiğin üstünde durduğu şeyin renginde, oluk gibi oyulur: bir çubuk kendi renginde kalır, üstünde çizgiler ya da noktalar olur.

> Where a chart's style turns patterns on (`PantrixChartStyle.patterns`), each series, slice or tile that names none takes one in turn: the first none, and the next ones in the order these are declared, from `diagonal`. One that names a pattern has it, whether the chart's patterns are on or off; `none` keeps a fill plain.
Bir grafiğin stili desenleri açtığında (`PantrixChartStyle.patterns`), desen söylemeyen her seri, dilim ya da karo sırayla birini alır: ilki hiçbirini, sonrakiler `diagonal`'dan başlayarak burada bildirildikleri sırayla. Desen söyleyen, grafiğin desenleri açık da olsa kapalı da olsa onu alır; `none` bir dolguyu düz bırakır.

### none

> No texture: the fill is its colour alone.
Desen yok: dolgu yalnızca renginden ibarettir.

### diagonal

> Lines that rise from the left, a slash's way.
Soldan yükselen çizgiler, bir bölü işareti yönünde.

### dots

> Dots in rows, every other row set half a step along.
Sıra sıra noktalar, her ikinci sıra yarım adım kaydırılmış.

### horizontalLines

> Lines across.
Yatay çizgiler.

### crosshatch

> Lines that rise from the left and lines that fall, crossing.
Soldan yükselen ve soldan alçalan çizgiler, kesişerek.

### diagonalReverse

> Lines that fall from the left, a backslash's way.
Soldan alçalan çizgiler, bir ters bölü işareti yönünde.

### verticalLines

> Lines up and down.
Dikey çizgiler.

### grid

> Lines across and lines up and down.
Yatay çizgiler ve dikey çizgiler.

### zigzag

> Rows of zigzags.
Sıra sıra zikzaklar.

## PantrixChartExport

> What lets a reader take a chart out of the app as a file: given to a chart as its `export`, it puts a button among the chart's own, which makes the file and hands it to `onExport`.
Okuyucunun bir grafiği uygulamadan bir dosya olarak çıkarmasını sağlayan şey: bir grafiğe `export`'u olarak verilince grafiğin kendi düğmelerinin arasına bir düğme koyar; düğme dosyayı üretir ve `onExport`'a verir.

> The chart makes the file and does nothing with it: where a file goes is the app's to say. The environment's `pantrixFileSaver` hands it to the reader to keep.
Grafik dosyayı üretir ve onunla bir şey yapmaz: bir dosyanın nereye gideceğini uygulama söyler. Ortamın `pantrixFileSaver`'ı onu, saklaması için okuyucuya verir.

> The file shows the chart as it is on the screen, with what the reader has done to it: the series they have taken out are out, and of a chart that is looked at closer it shows the part in view. The place that is pointed at and its tooltip are not in it, nor are the chart's buttons; the legend stands under the plot.
Dosya grafiği ekrandaki hâliyle, okuyucunun ona yaptıklarıyla gösterir: çıkardığı seriler çıkmıştır, yakından bakılan grafiğin görünen kısmı vardır. Gösterilen yer ve tooltip'i dosyada yoktur, grafiğin düğmeleri de; lejant çizim alanının altında durur.

### background

> What the file's picture stands on, or nil for the theme's `background`.
Dosyadaki resmin üstünde durduğu şey, temanın `background`'u için nil.

### fileName

> What the file is called, without the ending its kind adds.
Dosyanın adı, türünün eklediği uzantı olmadan.

### formats

> The kinds of file the reader chooses from, in the order they are offered.
Okuyucunun aralarından seçtiği dosya türleri, sunuldukları sırayla.

### onExport

> Handed the file once it is made.
Dosya üretilince ona verilir.

### padding

> The room the picture leaves around the chart on every side.
Resmin grafiğin çevresinde, her yanda bıraktığı boşluk.

### scale

> How many pixels a PNG has to each point of the chart.
Bir PNG'nin, grafiğin her puntosu için kaç pikseli olduğu.

### formats

> The kinds of file the reader chooses from, in the order they are offered. One kind alone is made at the press of the button, with no choice to make.
Okuyucunun aralarından seçtiği dosya türleri, sunuldukları sırayla. Tek bir tür, seçim yapılmadan, düğmeye basılınca üretilir.

### scale

> How many pixels a PNG has to each point of the chart. An SVG and a PDF are sharp at any size.
Bir PNG'nin, grafiğin her puntosu için kaç pikseli olduğu. Bir SVG ve bir PDF her boyutta keskindir.

### background

> What the file's picture stands on. Nil, the theme's `background`: a chart has no fill of its own. `.clear` leaves the picture with nothing under it.
Dosyadaki resmin üstünde durduğu şey. Nil ise temanın `background`'u: bir grafiğin kendi dolgusu yoktur. `.clear` resmin altında hiçbir şey bırakmaz.

### padding

> The room the picture leaves around the chart on every side, in its `background`.
Resmin grafiğin çevresinde, her yanda, `background`'unda bıraktığı boşluk.

## PantrixChartExportFormat

> A kind of file a chart is taken out of the app as.
Bir grafiğin uygulamadan çıkarıldığı dosya türü.

### png

> A picture of pixels: what every app shows, and no sharper than it was made.
Piksellerden bir resim: her uygulamanın gösterdiği, üretildiğinden daha keskin olmayan şey.

### svg

> A picture of lines and shapes, sharp at any size: what a browser and a drawing program open.
Çizgilerden ve şekillerden bir resim, her boyutta keskin: bir tarayıcının ve bir çizim programının açtığı şey.

### pdf

> A page of lines and shapes, sharp at any size: what is printed and put into a report.
Çizgilerden ve şekillerden bir sayfa, her boyutta keskin: yazdırılan ve bir rapora konan şey.

## PantrixChartExportFile

> A chart as a file.
Dosya olarak bir grafik.

### format

> Its kind.
Türü.

### mimeType

> Its type as the web names types.
Web'in türleri adlandırdığı gibi türü.

### name

> The file's name, with the ending of its kind.
Dosyanın adı, türünün uzantısıyla.

### mimeType

> Its type as the web names types: `image/png`, `image/svg+xml` or `application/pdf`.
Web'in türleri adlandırdığı gibi türü: `image/png`, `image/svg+xml` ya da `application/pdf`.

### data

> What is in it. An SVG is text, in UTF-8.
İçindekiler. Bir SVG, UTF-8 ile yazılmış metindir.

### name

> The file's name, with the ending of its kind: `revenue.svg`.
Dosyanın adı, türünün uzantısıyla: `revenue.svg`.

## PantrixChartState

> What a reader has done to a chart: the series they have put out of sight from its legend, and the place a pointer, a finger or the keys are on.
Bir okuyucunun bir grafiğe yaptıkları: lejantından gözden çıkardığı seriler ve işaretçinin, parmağın ya da tuşların üstünde olduğu yer.

> A chart keeps one for itself. A screen that wants to know either, or to say them, makes its own and gives it to the chart. Two charts given the same state are one to their reader: a series hidden in the one is hidden in the other, and the place pointed at in the one is marked in both, where both have it.
Bir grafik kendisi için bir tane tutar. İkisinden birini bilmek ya da söylemek isteyen ekran kendisininkini kurar ve grafiğe verir. Aynı durumu alan iki grafik okuyucusu için tektir: birinde gizlenen seri ötekinde de gizlidir, birinde gösterilen yer, ikisinde de varsa, ikisinde de işaretlenir.

> A chart with axes that is given a `zoom` keeps the part of its places that is in view here too, as `window`: two such charts given the same state are looked at closer together. A Gantt chart keeps the part of its time there, and a scatter chart the part of its values across in `window` and up its side in `valueWindow`.
`zoom` verilen eksenli bir grafik, yerlerinin görünen kısmını da burada, `window` olarak tutar: aynı durumu alan böyle iki grafiğe birlikte yakından bakılır. Bir Gantt grafiği zamanının kısmını orada, bir saçılım grafiği değerlerinin yataydaki kısmını `window`'da, dikeydeki kısmını `valueWindow`'da tutar.

> To a pie its slices are what its series are to a chart with axes: a slice is put out of sight by its key, and the slice that is pointed at is the selection whose `x` is that key.
Bir pasta için dilimleri, eksenli bir grafik için serileri neyse odur: bir dilim anahtarıyla gözden çıkarılır, gösterilen dilim de `x`'i o anahtar olan seçimdir.

> In a scatter chart the point that is pointed at is the selection whose `series` is the key of its series and whose `x` is its place among that series' rows, counted from nought.
Bir saçılım grafiğinde gösterilen nokta, `series`'i serisinin anahtarı, `x`'i de o serinin satırları arasında sıfırdan sayılan yeri olan seçimdir.

### hidden

> The keys of the series that are out of sight to begin with.
Baştan gözden çıkarılmış serilerin anahtarları.

> The keys of the series that are not drawn: what the legend's entries turn on and off.
Çizilmeyen serilerin anahtarları: lejantın kayıtlarının açıp kapattığı seriler.

### selection

> The place that is pointed at, and the tooltip is shown for: nil while none is.
Gösterilen ve tooltip'i açılan yer: hiçbiri gösterilmiyorken nil.

> A pointer over the chart, a finger on it and the arrow keys set it; a pointer that leaves, and Escape, clear it. Where the chart's tooltip pins (`PantrixChartTooltip.pin`), a place pressed, gone to by the keys or set here by the screen stays, its tooltip open, until the reader closes it or presses another.
Grafiğin üstündeki işaretçi, üstündeki parmak ve ok tuşları onu belirler; ayrılan işaretçi ve Escape onu temizler. Grafiğin tooltip'i sabitleniyorsa (`PantrixChartTooltip.pin`), basılan, tuşlarla gidilen ya da ekranın burada verdiği yer, okuyucu onu kapatana ya da başka birine basana kadar tooltip'i açık durur.

### window

> The part of the chart's places that is in view, from a share of the way along them to another: `0...1`, the whole of them, unless the chart is looked at closer. A chart with axes that is given a `zoom` lets its reader change it; a screen changes it with `zoom(to:)` and `resetZoom()`.
Grafiğin yerlerinin görünen kısmı, yerler boyunca bir paydan ötekine: grafiğe yakından bakılmadıkça `0...1`, yani hepsi. `zoom` verilen eksenli bir grafik onu okuyucusuna değiştirtir; ekran `zoom(to:)` ve `resetZoom()` ile değiştirir.

### valueWindow

> The part of the chart's values that is in view up its side, from a share of the way up them to another: `0...1`, all of them, unless the chart is looked at closer. Only a scatter chart given a `zoom` looks closer at its values up its side; a screen changes the part with `zoomValues(to:)` and `resetZoom()`.
Grafiğin değerlerinin dikeyde görünen kısmı, değerler boyunca bir paydan ötekine: grafiğe yakından bakılmadıkça `0...1`, hepsi. Değerlerine dikeyde yakından bakan yalnızca `zoom` verilen bir saçılım grafiğidir; ekran kısmı `zoomValues(to:)` ve `resetZoom()` ile değiştirir.

### isZoomed

> Whether a part of the chart's places, or of its values, is in view, and not all of them.
Grafiğin yerlerinin ya da değerlerinin hepsinin değil, bir kısmının görünüp görünmediği.

### toggle

> Puts a series out of sight where it is drawn, and back where it is not.
Bir seriyi çiziliyorsa gözden çıkarır, çizilmiyorsa geri getirir.

### toggle series

> The series' key.
Serinin anahtarı.

### zoom

> Brings a part of the places into view: `zoom(to: 0.5...1)` shows the later half.
Yerlerin bir kısmını görünüme getirir: `zoom(to: 0.5...1)` sonraki yarıyı gösterir.

### zoom part

> The part's two ends, each a share of the way along the places from nought to one. They are kept within the whole, and a part narrower than a thousandth of it is widened to that.
Kısmın iki ucu, her biri yerler boyunca sıfırdan bire bir paydır. Bütünün içinde tutulurlar ve bütünün binde birinden dar bir kısım o kadara genişletilir.

### zoomValues

> Brings a part of the values up the chart's side into view: `zoomValues(to: 0...0.5)` shows the lower half.
Değerlerin dikeyde bir kısmını görünüme getirir: `zoomValues(to: 0...0.5)` alt yarıyı gösterir.

### zoomValues part

> The part's two ends, each a share of the way up the values, taken as `zoom(to:)` takes its two.
Kısmın iki ucu, her biri değerler boyunca yukarı doğru bir paydır; `zoom(to:)`'nun ikisi gibi alınırlar.

### resetZoom

> Shows all the places, and all the values, again.
Bütün yerleri ve bütün değerleri yeniden gösterir.

## PantrixChartSelection

> A place on a chart that is pointed at.
Bir grafikte gösterilen bir yer.

### series

> The key of the series that is pointed at there, or nil for every series together.
Orada gösterilen serinin anahtarı, bütün seriler birlikteyse nil.

### x

> The place, as the series' rows name it.
Yer, serilerin satırlarının adını verdiği gibi.

> The place, as the series' rows name it: what their `x` gave. In a pie, the key of the slice. In a scatter chart, the point's place among its series' rows, counted from nought. In a heatmap, the place among the chart's data of the datum that fills the cell, counted from nought. In a treemap, the key of the tile.
Yer, serilerin satırlarının adını verdiği gibi: `x`'lerinin verdiği şey. Bir pastada dilimin anahtarı. Bir saçılım grafiğinde noktanın, serisinin satırları arasında sıfırdan sayılan yeri. Bir ısı haritasında, hücreyi dolduran verinin grafiğin verisi içinde sıfırdan sayılan yeri. Bir ağaç haritasında karonun anahtarı.

### series

> The key of the series that is pointed at there, where the chart tells them apart, and nil where every series at the place is pointed at together, and in a pie.
Grafik serileri ayırıyorsa orada gösterilen serinin anahtarı; yerdeki bütün seriler birlikte gösteriliyorsa ve bir pastada nil.

## PantrixChartPoint

> A value of a chart, as it is handed to what a screen does with one: a press on it, a tooltip of the screen's own.
Bir grafiğin bir değeri, bir ekranın onunla yaptığı şeye verildiği gibi: üstüne bir basışa, ekranın kendi tooltip'ine.

> A slice of a pie is handed over as one too: its key is its `series` and its `x`, its name its `name` and its `label`, and its `text` its value with its share of the whole after it. So is a tile of a treemap.
Bir pastanın dilimi de böyle verilir: anahtarı `series`'i ve `x`'idir, adı `name`'i ve `label`'ıdır, `text`'i de ardında bütündeki payıyla değeridir. Bir ağaç haritasının karosu da öyledir.

> So is a point of a scatter chart: its `x` is its place among its series' rows, counted from nought, its `label` what the point is called, or its series' name where it is called nothing, and its `value` its value up the chart.
Bir saçılım grafiğinin noktası da öyledir: `x`'i serisinin satırları arasında sıfırdan sayılan yeri, `label`'ı noktanın adı ya da adı yoksa serisinin adı, `value`'su da grafikte yukarı doğru değeridir.

> So is a cell of a heatmap: its `x` is its datum's place among the chart's data, counted from nought, its `label` its column as the chart writes it and its `name` its row; it is of no series, and its `series` is empty.
Bir ısı haritasının hücresi de öyledir: `x`'i verisinin grafiğin verisi içinde sıfırdan sayılan yeri, `label`'ı grafiğin yazdığı gibi kolonu, `name`'i satırıdır; hiçbir serinin değildir ve `series`'i boştur.

> A range is handed over as its higher value, with its lower as `from`, and its `text` is the two with a dash between them. A step of a waterfall is what the step adds, with the level it starts from as `from`; its `text` has the step's sign. A total of a waterfall is what it comes to. A candle is handed over as its close, with its opening as `from` and the two ends of its wick as `high` and `low`; its `text` is the four, each called by what it is.
Bir aralık üst değeriyle verilir, alt değeri `from`'udur; `text`'i ikisini aralarında bir çizgiyle yazar. Bir şelalenin adımı eklediği miktardır, başladığı düzey `from`'udur; `text`'inde adımın işareti vardır. Bir şelalenin toplamı vardığı değerdir. Bir mum kapanışıyla verilir, açılışı `from`'u, fitilinin iki ucu `high`'ı ve `low`'udur; `text`'i dördünü, her birini adıyla yazar.

> What a stack comes to at a place, which a tooltip of the place writes after the stack's values, is handed to the tooltip's own content as one too: it is of no series, and its `series` is empty; its name is the theme's word for a total, its `value` the sum of the stack's values and its colour nil. In a stack that stands as shares, a value's `text` has its share after it.
Bir yığının bir yerdeki toplamı, yerin tooltip'inin yığının değerlerinden sonra yazdığı, tooltip'in kendi içeriğine de böyle verilir: hiçbir serinin değildir ve `series`'i boştur; adı temanın toplam için olan sözü, `value`'su yığının değerlerinin toplamı, rengi nil'dir. Paylar olarak duran bir yığında bir değerin `text`'inin ardında payı vardır.

### color

> The colour the series is drawn in, or nil.
Serinin çizildiği renk ya da nil.

### from

> Where the value's mark starts, or nil.
Değerin işaretinin başladığı yer ya da nil.

### high

> The highest a candle reached, or nil.
Bir mumun vardığı en yüksek değer ya da nil.

### label

> That place as the chart writes it.
O yer, grafiğin yazdığı gibi.

### low

> The lowest a candle reached, or nil.
Bir mumun vardığı en düşük değer ya da nil.

### name

> The name of that series.
O serinin adı.

### series

> The key of the series the value is of.
Değerin ait olduğu serinin anahtarı.

### text

> The value as the chart writes it.
Değer, grafiğin yazdığı gibi.

### x

> Where the value stands, as the series' rows name it.
Değerin durduğu yer, serilerin satırlarının adını verdiği gibi.

### color

> The colour the series is drawn in, and for a step of a waterfall the colour of the way it goes. Nil for what a stack comes to.
Serinin çizildiği renk, bir şelalenin adımında gittiği yönün rengi. Bir yığının toplamı için nil.

### from

> Where the value's mark starts, for a value that is drawn neither from nought nor on a stack: the lower value of a range, the level a step of a waterfall starts from, and the opening of a candle. Nil for any other value.
Değerin işaretinin başladığı yer, ne sıfırdan ne de bir yığının üstünden çizilen bir değer için: bir aralığın alt değeri, bir şelale adımının başladığı düzey, bir mumun açılışı. Başka her değer için nil.

### high

> The highest a candle reached. Nil for any other value.
Bir mumun vardığı en yüksek değer. Başka her değer için nil.

### low

> The lowest a candle reached. Nil for any other value.
Bir mumun vardığı en düşük değer. Başka her değer için nil.

## PantrixChartCurve

> How a line goes from one point to the next.
Bir çizginin bir noktadan sonrakine nasıl gittiği.

### linear

> Straight from point to point.
Noktadan noktaya düz.

### smooth

> Rounded through the points, and never past them: between two points the line stays between their values, so it shows no peak and no dip that the values do not have.
Noktalardan yumuşak geçer, onları hiç aşmaz: iki nokta arasında çizgi değerlerinin arasında kalır, değerlerin sahip olmadığı bir tepe ya da çukur göstermez.

### step

> Level at each point's value, and stepping to the next halfway between the two.
Her noktanın değerinde yatay; sonrakine ikisinin tam ortasında basamakla geçer.

### stepBefore

> Stepping to a point's value at the point before it: level before each point.
Bir noktanın değerine bir önceki noktada basamakla geçer: her noktadan önce yataydır.

### stepAfter

> Level after each point, until the next: a value that holds until it changes.
Her noktadan sonra, sonrakine kadar yatay: değişene kadar yerinde duran bir değer.

## PantrixChartFill

> What the room between a line and nought is filled with.
Bir çizgiyle sıfırın arasının neyle doldurulduğu.

### none

> Nothing: a line.
Hiçbir şey: bir çizgi.

### solid

> A soft tint of the series' colour, the same from the line down.
Serinin renginin yumuşak bir tonu, çizgiden aşağı her yerde aynı.

### gradient

> The series' colour, fading from the line down to nothing at nought.
Serinin rengi, çizgiden aşağı solarak sıfırda hiçe varır.

## PantrixChartDash

> Whether a line is drawn whole or broken.
Bir çizginin kesintisiz mi, kesik mi çizildiği.

### solid

> A whole line.
Kesintisiz bir çizgi.

### dashed

> A line of dashes.
Kesiklerden bir çizgi.

### dotted

> A line of dots.
Noktalardan bir çizgi.

## PantrixChartMarker

> What marks a point of a line. Shapes tell series apart where colours alone would not.
Bir çizginin bir noktasını neyin işaretlediği. Şekiller, yalnızca renklerin ayıramayacağı serileri ayırır.

### none

> No mark, but for a point that stands alone.
İşaret yok; yalnızca tek başına duran bir nokta işaretlenir.

### circle

> A round mark.
Yuvarlak bir işaret.

### square

> A square mark.
Kare bir işaret.

### diamond

> A square mark stood on one of its corners.
Köşelerinden birinin üstünde duran kare bir işaret.

### triangle

> A triangular mark.
Üçgen bir işaret.

## PantrixChartMissing

> What a line does at a row that has no value.
Değeri olmayan bir satırda bir çizginin ne yaptığı.

### gap

> The line stops before it and starts again after it.
Çizgi ondan önce durur ve ondan sonra yeniden başlar.

### connect

> The line goes on from the point before it to the point after it.
Çizgi ondan önceki noktadan sonraki noktaya sürer.

### zero

> The row is taken to have the value nought.
Satırın değeri sıfır sayılır.

## PantrixChartStyle

> A chart's geometry: how tall it is where nothing says, how thick its lines and how large its marks are, and the room between its parts; and whether its fills have textures besides their colours.
Bir grafiğin geometrisi: hiçbir şey söylemediğinde ne kadar yüksek olduğu, çizgilerinin ne kadar kalın, işaretlerinin ne kadar büyük olduğu ve parçalarının arasındaki boşluk; bir de dolgularının renklerinin yanında desenleri olup olmadığı.

> The rooms between the parts follow the density, the gaps between bars and between slices among them. The height, the widths of the lines, the sizes of the marks and the tooltip's corners and shadow do not: a chart's lines are as thick in a dense layout as in a roomy one.
Parçaların arasındaki boşluklar yoğunluğu izler, çubukların ve dilimlerin arasındakiler de. Yükseklik, çizgilerin kalınlıkları, işaretlerin boyutları ve tooltip'in köşeleriyle gölgesi izlemez: bir grafiğin çizgileri sıkışık bir düzende de ferah bir düzende de aynı kalınlıktadır.

> A style that sets what it is given of `height`, `lineWidth`, `markerSize`, `selectedMarkerSize`, `gridWidth`, `labelGap`, `tickSpacing`, `legendGap`, `legendItemGap`, `swatchSize`, `swatchGap`, `tooltipShape`, `tooltipHorizontalPadding`, `tooltipVerticalPadding`, `tooltipGap`, `tooltipElevation`, `barGap`, `barMaxWidth`, `barRadius`, `sliceGap`, `selectedSliceOffset`, `gaugeWidth`, `meterHeight`, `trackerHeight`, `bubbleMinSize`, `bubbleMaxSize`, `navigatorHeight`, `barBandShare`, `markLineWidth`, `markBandOpacity`, `patterns`, `nodeWidth`, `nodeGap`, `gridDash`, `areaOpacity` and `stackGap`.
Şunlardan verilenleri belirleyen bir stil: `height`, `lineWidth`, `markerSize`, `selectedMarkerSize`, `gridWidth`, `labelGap`, `tickSpacing`, `legendGap`, `legendItemGap`, `swatchSize`, `swatchGap`, `tooltipShape`, `tooltipHorizontalPadding`, `tooltipVerticalPadding`, `tooltipGap`, `tooltipElevation`, `barGap`, `barMaxWidth`, `barRadius`, `sliceGap`, `selectedSliceOffset`, `gaugeWidth`, `meterHeight`, `trackerHeight`, `bubbleMinSize`, `bubbleMaxSize`, `navigatorHeight`, `barBandShare`, `markLineWidth`, `markBandOpacity`, `patterns`, `nodeWidth`, `nodeGap`, `gridDash`, `areaOpacity` ve `stackGap`.

### height

> How tall a chart's plot is, with its axes, where nothing tells the chart its height. A legend above or under the plot adds its own.
Hiçbir şey grafiğe yüksekliğini söylemediğinde çizim alanının, eksenleriyle birlikte, ne kadar yüksek olduğu. Çizim alanının üstündeki ya da altındaki bir lejant kendi yüksekliğini ekler.

### lineWidth

> The width of a series' line.
Bir serinin çizgisinin kalınlığı.

### markerSize

> The width and height of the mark on a point.
Bir noktadaki işaretin genişliği ve yüksekliği.

### selectedMarkerSize

> The same of the mark on the point that is pointed at.
Aynısı, gösterilen noktadaki işaret için.

### gridWidth

> The width of the grid's lines, of the lines along the axes and of the line that marks the place pointed at. Zero draws none.
Kılavuz çizgilerinin, eksenler boyunca çizilen çizgilerin ve gösterilen yeri işaretleyen çizginin kalınlığı. Sıfır hiçbirini çizmez.

### labelGap

> Between the plot and what is written beside it and under it, and between that and an axis' title.
Çizim alanıyla yanına ve altına yazılanın arası, onunla bir eksenin başlığının arası da.

### tickSpacing

> The least room between two values marked along the axis of values: what decides how many are marked where the axis does not say.
Değerlerin ekseni boyunca işaretlenen iki değerin arasındaki en az boşluk: eksen söylemediğinde kaç tanesinin işaretleneceğine karar veren şey.

### legendGap

> Between the legend and the chart it stands beside.
Lejantla yanında durduğu grafiğin arası.

### legendItemGap

> Between one entry of the legend and the next.
Lejantın bir kaydıyla sonrakinin arası.

### swatchSize

> How wide the sample of a series is in the legend and in the tooltip: a short run of its line, or a patch of its fill.
Bir serinin lejanttaki ve tooltip'teki örneğinin ne kadar geniş olduğu: çizgisinin kısa bir parçası ya da dolgusunun bir yaması.

### swatchGap

> Between that sample and the name after it.
O örnekle ardındaki adın arası.

### tooltipShape

> The tooltip's corners: a step of the brand's shape scale, or a fixed shape.
Tooltip'in köşeleri: markanın şekil ölçeğinin bir basamağı ya da sabit bir şekil.

### tooltipHorizontalPadding

> Between the tooltip's sides and what it holds.
Tooltip'in yanlarıyla içindekilerin arası.

### tooltipVerticalPadding

> Between its top and bottom and what it holds, and between its heading and rows.
Üstü ve altıyla içindekilerin arası, başlığıyla satırlarının arası da.

### tooltipGap

> Between the place pointed at and the tooltip beside it.
Gösterilen yerle yanındaki tooltip'in arası.

### tooltipElevation

> The tooltip's shadow.
Tooltip'in gölgesi.

### barGap

> Between two bars that stand side by side at a place. Bars too thin for it stand closer.
Bir yerde yan yana duran iki çubuğun arası. Bunun için fazla ince olan çubuklar daha yakın durur.

### barMaxWidth

> The widest a bar is, however much room its place has: a chart of three places is not three slabs.
Bir çubuğun, yerinin ne kadar boşluğu olursa olsun, en çok ne kadar geniş olduğu: üç yerli bir grafik üç kalas değildir.

### barRadius

> How round the corners of a bar's end are, the end away from nought. A funnel's, a Sankey's, a Gantt's, a heatmap's and a treemap's tiles, a meter group's parts and a status tracker's blocks take it too.
Bir çubuğun ucunun, sıfırdan uzak ucunun, köşelerinin ne kadar yuvarlak olduğu. Bir huninin, bir Sankey'in, bir Gantt'ın, bir ısı haritasının ve bir ağaç haritasının karoları, bir ölçüm grubunun parçaları ve bir durum izleyicinin blokları da onu alır.

### sliceGap

> Between two slices of a pie that lie side by side. It parts a polar chart's, a gauge's and a meter group's parts and the tiles of a heatmap and a treemap too.
Bir pastanın yan yana duran iki diliminin arası. Bir polar grafiğin, bir göstergenin ve bir ölçüm grubunun parçalarını, bir ısı haritasının ve bir ağaç haritasının karolarını da ayırır.

### selectedSliceOffset

> How far the slice of a pie that is pointed at stands out past the pie's rim. The pie keeps this much room about itself.
Bir pastanın gösterilen diliminin, pastanın kenarından ne kadar dışarı taştığı. Pasta çevresinde bu kadar yer bırakır.

### gaugeWidth

> How thick the arc of a gauge is. An arc is no thicker than half its radius.
Bir göstergenin yayının ne kadar kalın olduğu. Bir yay, yarıçapının yarısından kalın olmaz.

### meterHeight

> How tall the bar of a meter group is.
Bir ölçüm grubunun çubuğunun ne kadar yüksek olduğu.

### trackerHeight

> How tall the blocks of a status tracker are.
Bir durum izleyicinin bloklarının ne kadar yüksek olduğu.

### bubbleMinSize

> How far across the smallest bubble of a scatter chart is: a point whose size is nothing is still a point.
Bir saçılım grafiğinin en küçük balonunun çapı: büyüklüğü hiç olmayan nokta da bir noktadır.

### bubbleMaxSize

> How far across its largest bubble is: the one whose size is the most of the chart's.
En büyük balonunun çapı: büyüklüğü grafiğin en büyüğü olanın.

### navigatorHeight

> How tall the strip under a chart's plot is, on which the part of the chart that is in view is marked and moved: how wide, beside a plot whose places go down its side.
Bir grafiğin çizim alanının altındaki, görünen kısmın üstünde işaretlenip kaydırıldığı şeridin ne kadar yüksek olduğu; yerleri yanından aşağı giden bir çizim alanının yanında ise ne kadar geniş olduğu.

### barBandShare

> How much of a place's band its bars take, more than nought and one at the most. Bars are no wider than `barMaxWidth` all the same.
Bir yerin çubuklarının bandının ne kadarını aldığı, sıfırdan çok ve en çok bir. Çubuklar yine de `barMaxWidth`'ten geniş olmaz.

### markLineWidth

> The width of a mark's line: a target, a limit, a day. Zero draws none, and the mark's words are written all the same.
Bir işaretin çizgisinin kalınlığı: bir hedefin, bir sınırın, bir günün. Sıfır çizgi çizmez, işaretin sözleri yine yazılır.

### markBandOpacity

> How much of its colour a mark's band is drawn in, from nought to one.
Bir işaretin bandının, renginin ne kadarıyla çizildiği, sıfırdan bire.

### patterns

> Whether the fills of a chart's series, slices and tiles are drawn with textures besides their colours, and its lines broken in turn: what tells them apart for a reader who cannot tell the colours apart. Left out, it is as iOS's Differentiate Without Color is set.
Bir grafiğin serilerinin, dilimlerinin ve karolarının dolgularının renklerinin yanında desenlerle, çizgilerinin de sırayla kesik çizilip çizilmediği: renkleri ayırt edemeyen bir okuyucu için onları ayıran şey. Verilmezse iOS'un "Renksiz Ayırt Et" ayarına uyar.

### nodeWidth

> How wide a node of a sankey is.
Bir Sankey düğümünün ne kadar geniş olduğu.

### nodeGap

> Between two nodes of a column of a sankey.
Bir Sankey kolonunun iki düğümünün arası.

### gridDash

> The dash the grid's lines are drawn in, or nil for whole lines.
Kılavuz çizgilerinin çizildiği kesik, kesintisiz çizgiler için nil.

### areaOpacity

> How much of a series' colour a gradient fill has at its line, from nought to one, where it is strongest. Left out, it is about a third.
Geçişli bir dolgunun, en güçlü olduğu yerde, çizgisinde serinin renginden ne kadar taşıdığı, sıfırdan bire. Verilmezse üçte bir kadardır.

### scaled

> The rooms follow the density. The lines, the marks and the corners do not.
Boşluklar yoğunluğu izler. Çizgiler, işaretler ve köşeler izlemez.

### stackGap

> Between two parts of a stack of bars, which lets the ground part two fills for a reader who cannot tell their colours apart: nought unless set, where the parts touch. It is taken from the part further from nought, a thin one gives less of itself, and the stack ends where it would.
Üst üste binmiş çubukların iki parçası arasındaki boşluk; renklerini ayıramayan bir okuyucu için iki dolguyu zeminle ayırır. Verilmezse sıfırdır, parçalar birbirine değer. Boşluk sıfırdan uzak olan parçadan alınır, ince bir parça kendinden daha az verir ve yığın yine biteceği yerde biter.

## PantrixChartColors

> What a chart is painted with, for a chart that does not take the theme's colours: a colour that is set is used, and one that is left out stays the theme's.
Temanın renklerini almayan bir grafik için, onun neyle boyandığı: verilen renk kullanılır, verilmeyen temanınki kalır.

> A chart has no fill of its own: it is drawn on what it stands on. On a fill, which gives what stands on it a colour, the words are written in that colour and the lines drawn in a share of it. The colours of the series are drawn as they are given wherever the chart stands, and on a fill it is the caller who knows which read there.
Bir grafiğin kendi dolgusu yoktur: üstünde durduğu şeyin üstüne çizilir. Üstünde durana bir renk veren bir dolguda sözler o renkle yazılır, çizgiler onun bir payıyla çizilir. Serilerin renkleri, grafik nerede durursa dursun verildikleri gibi çizilir; bir dolguda hangilerinin okunduğunu bilen çağırandır.

> Colours that set what they are given of `series`, `grid`, `axis`, `label`, `crosshair`, `tooltipContainer`, `tooltipBorder`, `tooltipText`, `tooltipLabel`, `rising` and `falling`.
`series`, `grid`, `axis`, `label`, `crosshair`, `tooltipContainer`, `tooltipBorder`, `tooltipText`, `tooltipLabel`, `rising` ve `falling`'den verilenleri belirleyen renkler.

### series

> The colours the series are drawn in, in the order they are handed out, for the series that name none of their own. Empty, they are the theme's chart colours.
Kendi rengini söylemeyen seriler için, serilerin çizildiği renkler, dağıtıldıkları sırayla. Boşsa temanın grafik renkleridir.

### grid

> The lines drawn across the chart at the marks of an axis: the theme's `divider`.
Bir eksenin işaretlerinde grafik boyunca çizilen çizgiler: temanın `divider`'ı.

### axis

> The line along an axis: the theme's `border`.
Bir eksen boyunca çizilen çizgi: temanın `border`'ı.

### label

> What is written beside the axes, and the names in the legend: the theme's `textSecondary`.
Eksenlerin yanına yazılanlar ve lejanttaki adlar: temanın `textSecondary`'si.

### crosshair

> The line that marks the place pointed at: the theme's `borderHover`.
Gösterilen yeri işaretleyen çizgi: temanın `borderHover`'ı.

### tooltipContainer

> The tooltip's fill: the theme's `surface`.
Tooltip'in dolgusu: temanın `surface`'i.

### tooltipBorder

> The tooltip's edge: the theme's `border`.
Tooltip'in kenarı: temanın `border`'ı.

### tooltipText

> The tooltip's heading and its values: the theme's `textPrimary`.
Tooltip'in başlığı ve değerleri: temanın `textPrimary`'si.

### tooltipLabel

> The names of the series in the tooltip: the theme's `textSecondary`.
Tooltip'teki seri adları: temanın `textSecondary`'si.

### rising

> What a value that goes up is drawn in, a step of a waterfall that adds: the theme's `success`.
Yukarı giden bir değerin, bir şelalenin ekleyen adımının çizildiği renk: temanın `success`'i.

### falling

> What a value that goes down is drawn in, a step of a waterfall that takes away: the theme's `danger`.
Aşağı giden bir değerin, bir şelalenin götüren adımının çizildiği renk: temanın `danger`'ı.
