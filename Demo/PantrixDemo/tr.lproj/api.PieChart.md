## PantrixPieChart

> A pie chart: the parts of a whole as the slices of a disc, each as much of the turn as its value is of their sum. With a `hole` in its middle it is a ring, a donut, which has room in the hole for a total or a title.
Bir pasta grafiği: bir bütünün parçaları, bir dairenin dilimleri olarak; her biri, değerinin toplamdaki payı kadar dönüş tutar. Ortasında bir `hole` olunca bir halkadır: oyuğunda bir toplam ya da bir başlık için yer vardır.

> The pie is given its `slices`, each with a key, a name and a value. They lie in the order they are given, or the order `sort` says, clockwise from `startAngle`, and take a whole turn or the `sweepAngle` it is given: half of one for a half pie. Each is in the theme's chart colour for its place unless it names its own. A slice whose value is no number, or is not over nought, has no part of the pie, and keeps its place in the legend. Where the pie is given `others`, its smallest slices are gathered into one, last.
Pastaya `slices` verilir; her birinin bir anahtarı, bir adı ve bir değeri vardır. Verildikleri sırayla ya da `sort`'un söylediği sırayla, `startAngle`'dan başlayıp saat yönünde dizilir ve bütün bir dönüşü ya da verilen `sweepAngle`'ı tutarlar: yarım pasta için dönüşün yarısını. Her biri, kendi rengini söylemedikçe, yerine düşen tema grafik rengindedir. Değeri sayı olmayan ya da sıfırı aşmayan dilimin pastada payı yoktur, lejanttaki yeri durur. Pastaya `others` verilince en küçük dilimleri sonda tek bir dilimde toplanır.

> Around the pie stand the parts a chart with axes has, each given by what describes it and taken away by nil: the `legend`, which lists the slices and takes one out of the pie when its entry is pressed, and the `tooltip`, which shows the value of the slice that is pointed at and its share of the whole.
Pastanın çevresinde eksenli bir grafiğin parçaları durur; her biri kendisini tarif eden değerle verilir, nil ile kaldırılır: dilimleri listeleyen ve kaydına basılınca dilimi pastadan çıkaran `legend`, bir de gösterilen dilimin değerini ve bütündeki payını gösteren `tooltip`.

> A pointer over a slice points at it; a finger does by a tap, and a tap on the slice it points at lets go of it. With the keyboard the pie is one stop: the arrows go from slice to slice round the pie, and past the last to the first again, Home and End to the first and the last, and Escape lets go. The slice stands out past the pie's rim. A press, Return or the space bar on it calls `onSelect`.
Bir dilimin üstündeki imleç onu gösterir; parmak dokunarak gösterir, gösterdiği dilime yeniden dokununca bırakır. Klavyede pasta tek duraktır: oklar pastanın çevresinde dilimden dilime gider, sonuncudan sonra yine ilkine döner; Home ve End ilk ve son dilime gider, Escape bırakır. Gösterilen dilim pastanın kenarından dışarı taşar. Üstünde bir basış, Return ya da boşluk `onSelect`'i çağırır.

> To a screen reader the pie is its `accessibilityLabel`, then each slice with its value and its share, in the slices' order; the legend's entries are switches.
Ekran okuyucu için pasta `accessibilityLabel`'ıdır, ardından dilimlerin sırasıyla, değeri ve payıyla her dilim; lejantın kayıtları birer anahtardır.

> The chart fills the room it is given, and in a page that scrolls is as tall as the chart's style says, a legend above or under it adding its own. The pie is the largest that has room in what the legend leaves, in the middle of it: of a half pie, the half that is drawn. Where its labels are written outside it, it keeps room for them at its sides, and where that room would leave it less than half as large, it writes on its slices only. The pie turns the same way in a language read from the right; its legend and its tooltip follow the reading direction.
Grafik kendisine verilen yeri doldurur; kayan bir sayfada grafik stilinin söylediği kadar yüksektir ve üstündeki ya da altındaki lejant kendi yüksekliğini ekler. Pasta, lejanttan kalan yere sığan en büyüğüdür ve o yerin ortasındadır; yarım pastada bu, çizilen yarıdır. Etiketleri dışına yazılıyorsa iki yanında onlara yer açar; o yer onu yarısından küçük bırakacaksa yalnızca dilimlerinin üstüne yazar. Pasta sağdan sola okunan dilde de aynı yöne döner; lejantı ve tooltip'i okuma yönüne uyar.

### accessibilityLabel

> What the pie shows, in a few words, for a screen reader. Left out, the chart is announced by the names of its slices.
Pastanın ne gösterdiği, birkaç sözcükle, ekran okuyucu için. Verilmezse grafik dilimlerinin adlarıyla duyurulur.

### center

> What stands in the hole of a ring: a total, a title. It has the largest box the hole holds, of a half ring in the half that is drawn. A whole pie has no place for it.
Halkanın oyuğunda duran: bir toplam, bir başlık. Oyuğa sığan en büyük kutu onundur; yarım halkada çizilen yarının oyuğundaki. Tam pastada ona yer yoktur.

### empty

> What the chart shows while it has no value to draw, in the place of the theme's words for it.
Çizecek değeri yokken grafiğin, temanın bunun için yazdığı sözün yerine gösterdiği.

### export

> What lets the reader take the chart out of the app as a file, or nil for no such button. What stands in the hole is not in the file.
Okuyucunun grafiği uygulamanın dışına bir dosya olarak çıkarmasını sağlayan şey; böyle bir düğme olmaması için nil. Oyukta duran dosyada yoktur.

### hole

> How much of the pie's radius is cut out of its middle: nought for a whole pie, and six tenths for a ring with room to write in. No more than nine tenths.
Pastanın yarıçapının ne kadarının ortasından oyulduğu: tam pasta için sıfır, içine yazı sığan bir halka için onda altı. En çok onda dokuz.

### labels

> What is written about the slices: each slice's share of the whole, or its value as the labels' `format` writes it. On a slice it is written in black or white, whichever reads on the slice; outside it, the slice's name comes before it, with a line in the slice's colour leading to it. Their `position` says where: `outside` outside every slice, `auto` on each slice that holds its words and outside the others, and any other on the slices only, where a slice too small to hold its words has none. Nil writes nothing.
Dilimler hakkında yazılan: her dilimin bütündeki payı ya da, etiketlerin `format`'ının yazdığı gibi, değeri. Dilimin üstünde siyahla ya da beyazla, orada hangisi okunuyorsa onunla yazılır; dışında, önünde dilimin adı durur ve dilimin renginde bir çizgi yazıya gider. Yerini `position`'ları söyler: `outside` her dilimin dışına, `auto` yazısı sığan her dilimin üstüne ve ötekilerin dışına, başka bir yer ise yalnızca dilimlerin üstüne yazar ve orada yazısı sığmayacak kadar küçük dilimin etiketi olmaz. Nil ise hiçbir şey yazılmaz.

### legend

> Where the names of the slices stand. Nil shows none.
Dilimlerin adlarının durduğu yer. Nil ise hiç gösterilmez.

### onSelect

> Called with the slice that is pressed: its key as the point's `series` and its `x`, its name, its value, and what the pie writes for it.
Basılan dilimle çağrılır: noktanın `series`'i ve `x`'i olarak anahtarı, adı, değeri ve pastanın onun için yazdığı.

### others

> How the smallest slices are gathered into one. Nil gathers none.
En küçük dilimlerin tek bir dilimde nasıl toplandığı. Nil ise hiçbiri toplanmaz.

### slices

> The slices, in the order they lie in the pie where `sort` keeps it. Their keys tell them apart.
Dilimler, `sort` sıralarını koruduğunda pastada durdukları sırayla. Anahtarları onları birbirinden ayırır.

### sort

> The order the slices lie in: as given, the largest first or the smallest first.
Dilimlerin dizildiği sıra: verildikleri gibi, en büyüğü önce ya da en küçüğü önce.

### startAngle

> Where the first slice begins, in degrees clockwise from twelve o'clock: 270 begins at nine o'clock.
İlk dilimin başladığı yer, saat on ikiden saat yönünde derece olarak: 270 saat dokuzdan başlar.

### state

> What the reader has hidden and what they point at: the chart's own where none is given. A slice is hidden by its key, and pointed at by a selection whose `x` is its key.
Okuyucunun gizlediği ve gösterdiği; verilmezse grafiğin kendisininki. Bir dilim anahtarıyla gizlenir ve `x`'i o anahtar olan bir seçimle gösterilir.

### sweepAngle

> How many degrees the slices take together: a whole turn, 360, or 180 for a half pie, from over nought up to a whole turn.
Dilimlerin birlikte kaç derece tuttuğu: bütün bir dönüş için 360, yarım pasta için 180; sıfırın üstünden bütün bir dönüşe kadar.

### tagKey

> The chart's automation key: the chart is `PieChart_<tagKey>`, and inside it are the pie `Plot`, a slice `Slice_<number>` counted from one, the legend's entry of a slice `Legend_<slice's key>` and the tooltip `Tooltip`.
Grafiğin otomasyon anahtarı: grafik `PieChart_<tagKey>`, içinde de pasta `Plot`, birden sayılan bir dilim `Slice_<number>`, bir dilimin lejant kaydı `Legend_<slice's key>` ve tooltip `Tooltip` olur.

### tooltip

> What is shown for the slice that is pointed at: its value, as the tooltip's `format` writes it or in the theme's language, and its share of the whole. Nil shows none. Whether it is `shared` and whether it has a `crosshair` say nothing to a pie.
Gösterilen dilim için gösterilen: tooltip'in `format`'ının yazdığı gibi ya da temanın diliyle değeri, bir de bütündeki payı. Nil ise hiç gösterilmez. `shared` olup olmadığı ve bir `crosshair`'i olup olmadığı pastaya bir şey söylemez.

## PantrixPieSlice

> A slice of a pie chart: one of the parts of the whole the pie shows.
Bir pasta grafiğinin dilimi: pastanın gösterdiği bütünün parçalarından biri.

### color

> The colour the slice is drawn in, or nil for the theme's chart colour of its place.
Dilimin çizildiği renk; yerine düşen tema grafik rengi için nil.

### key

> What tells the slice from the others of its pie.
Dilimi pastasının öteki dilimlerinden ayıran.

### name

> What the slice is called.
Dilimin adı.

### pattern

> The texture the slice is drawn with besides its colour, or nil for the chart's way.
Dilimin, renginin yanı sıra çizildiği desen; grafiğe bırakmak için nil.

### value

> How much the slice is of the whole, or nil for none.
Dilimin bütünün ne kadarı olduğu; payı yoksa nil.

### key

> What tells the slice from the others of its pie, and stays the same while its value changes: what the legend keeps a hidden slice by, what a selection names, and what an event reports. Written as a test tag's key is, in small letters and digits.
Dilimi pastasının öteki dilimlerinden ayıran ve değeri değişirken aynı kalan: lejantın gizlenen dilimi onunla tuttuğu, bir seçimin adını verdiği ve bir olayın bildirdiği anahtar. Bir test etiketinin anahtarı gibi, küçük harflerle ve rakamlarla yazılır.

### value

> How much the slice is of the whole. A slice whose value is no number, or is not over nought, has no part of the pie: a share of a whole is no less than nothing.
Dilimin bütünün ne kadarı olduğu. Değeri sayı olmayan ya da sıfırı aşmayan dilimin pastada payı yoktur: bir bütünün payı hiçten az olmaz.

### color

> The colour the slice is drawn in. Left out, it is the theme's chart colour for its place among the slices.
Dilimin çizildiği renk. Verilmezse dilimler arasındaki yerine düşen tema grafik rengidir.

### pattern

> The texture the slice is drawn with besides its colour. Left out, none, and where the chart's patterns are on (`PantrixChartStyle.patterns`), its turn by its place among the slices: none for the first.
Dilimin, renginin yanı sıra çizildiği desen. Verilmezse desen yoktur; grafiğin desenleri açıksa (`PantrixChartStyle.patterns`) dilimler arasındaki yerine göre sırası gelen desendir: ilkinin deseni olmaz.

### name

> What the slice is called: in the legend, in the tooltip and to a screen reader.
Dilimin adı: lejantta, tooltip'te ve ekran okuyucuya.

## PantrixPieSort

> The order a pie's slices lie in, from where they begin.
Bir pastanın dilimlerinin, başladıkları yerden itibaren dizildiği sıra.

### given

> As they are given.
Verildikleri gibi.

### descending

> The largest first.
En büyüğü önce.

### ascending

> The smallest first.
En küçüğü önce.

## PantrixPieOthers

> How a pie gathers its smallest slices into one, so that a crowd of slivers is read as one slice: every slice that is less of the whole than `share` goes into a slice after all the others, which the tooltip and a screen reader open into the slices it holds. A single slice that small keeps its own place.
Bir pastanın en küçük dilimlerini tek bir dilimde nasıl topladığı; böylece bir yığın ince dilim tek bir dilim olarak okunur: bütünün `share`'inden azı olan her dilim, ötekilerin hepsinden sonra gelen bir dilime girer; tooltip ve ekran okuyucu o dilimi içindekilere açar. O kadar küçük olan tek bir dilim kendi yerini korur.

> The gathered slice's key is `others`: a pie that gathers keeps that key for it, and refuses a slice of its own that has it. Its legend's entry takes the gathered slices out together.
Toplanan dilimin anahtarı `others`'tır: dilim toplayan bir pasta bu anahtarı ona ayırır ve kendi dilimlerinden birinde kabul etmez. Lejanttaki kaydı toplanan dilimleri birlikte çıkarır.

### color

> The gathered slice's colour, or nil for the theme's chart colour for its place.
Toplanan dilimin rengi; yerine düşen tema grafik rengi için nil.

### name

> What the gathered slice is called, or nil for the theme's word for it.
Toplanan dilimin adı; temanın onun için olan sözcüğü için nil.

### share

> How much of the whole a slice is at the least to stand on its own, from nought to one.
Bir dilimin kendi başına durması için bütünün en az ne kadarı olması gerektiği, sıfırdan bire.

> How much of the whole a slice is at the least to stand on its own, from nought, where none is gathered, to one.
Bir dilimin kendi başına durması için bütünün en az ne kadarı olması gerektiği: hiçbirinin toplanmadığı sıfırdan bire.

### color

> The gathered slice's colour, or nil for the theme's chart colour for its place: the last.
Toplanan dilimin rengi; yerine, yani sona düşen tema grafik rengi için nil.
