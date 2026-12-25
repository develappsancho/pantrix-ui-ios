## PantrixGauge

> A gauge: one reading on a scale, as how far round an arc it reaches. A speed, a load, a share of a quota: a value that is read against the least and the most it can be.
Bir gösterge: bir ölçekte tek bir ölçüm, bir yayın ne kadarına ulaştığıyla. Bir hız, bir yük, bir kotanın payı: olabileceği en aza ve en çoğa göre okunan bir değer.

> The scale runs clockwise round three quarters of a turn, from `min` at the lower left to `max` at the lower right, with both written under its ends. The `value` fills the arc from where the scale begins up to itself, and is written in the middle of the gauge; a value past an end of the scale stands at that end, and is written as it is.
Ölçek, turun dörtte üçü boyunca saat yönünde döner: sol altta `min`'den sağ altta `max`'e; ikisi de uçlarının altına yazılır. `value`, yayı ölçeğin başından kendisine kadar doldurur ve göstergenin ortasına yazılır; ölçeğin bir ucunu aşan değer o uçta durur ve olduğu gibi yazılır.

> `segments` give stretches of the scale a colour and a name. The arc is then drawn in the colour of the segment the value has reached, over the segments themselves in a faint shade of their own colours. With `needle` a hand points at the value from the middle of the gauge, as on a dial, and the value is written under it, between the arc's two ends. A gauge with a needle and segments shows the segments in their full colours and no filled arc: the hand is read against them.
`segments`, ölçeğin parçalarına bir renk ve bir ad verir. Yay o zaman değerin ulaştığı aralığın renginde, kendi renklerinin soluk bir tonundaki aralıkların üstüne çizilir. `needle` ile göstergenin ortasından değere, bir kadrandaki gibi, bir ibre uzanır ve değer onun altına, yayın iki ucunun arasına yazılır. Hem ibresi hem aralıkları olan gösterge aralıkları tam renkleriyle gösterir, yayı doldurmaz: ibre onlara göre okunur.

> To a screen reader the gauge is one thing: its `accessibilityLabel`, then the value as it is written, and the name of the segment it is in where the segment has one.
Ekran okuyucu için gösterge tek bir şeydir: `accessibilityLabel`'ı, ardından yazıldığı gibi değer ve, adı varsa, içinde olduğu aralığın adı.

> The gauge fills the room it is given, and in a page that scrolls is as tall as the chart's style says; the arc is the largest that has room in that, in the middle of it. A change of the value moves the arc and the hand to it, unless the system asks for less motion. The scale runs the same way in a language read from the right: a dial is no line of text.
Gösterge kendisine verilen yeri doldurur, kayan bir sayfada grafik stilinin söylediği kadar yüksektir; yay bu yere sığan en büyük yaydır ve yerin ortasındadır. Değer değişince yay ve ibre yeni değere gider; sistem daha az hareket istiyorsa gitmez. Ölçek sağdan sola okunan dilde de aynı yöne döner: bir kadran bir yazı satırı değildir.

### accessibilityLabel

> What the gauge measures, in a few words, for a screen reader.
Göstergenin neyi ölçtüğü, birkaç sözcükle, ekran okuyucu için.

### center

> What stands in the gauge in place of the reading as it is written: the reading with a unit under it, an icon. It has the room the arc leaves in its middle, or the room between the arc's two ends where the gauge has a needle.
Göstergede, yazıldığı gibi ölçümün yerinde duran: altında birimiyle ölçüm, bir ikon. Yayın ortasında bıraktığı yer onundur; göstergenin ibresi varsa yayın iki ucunun arasındaki yer.

### colors

> This gauge's own colours, in place of the theme's.
Bu göstergenin kendi renkleri, temanınkilerin yerine.

### export

> What lets the reader take the chart out of the app as a file, or nil for no such button. What stands in the `center` is not in the file; the reading the gauge writes there of itself is.
Okuyucunun grafiği uygulamanın dışına bir dosya olarak çıkarmasını sağlayan şey; böyle bir düğme olmaması için nil. `center`'da duran dosyada yoktur; göstergenin oraya kendi yazdığı ölçüm vardır.

### format

> How a value is written: the reading, and the two ends of the scale. Left out, they are written as numbers in the theme's language.
Bir değerin nasıl yazıldığı: ölçümün ve ölçeğin iki ucunun. Verilmezse temanın diliyle sayı olarak yazılırlar.

### max

> Where the scale ends: more than `min`.
Ölçeğin bittiği yer: `min`'den büyük.

### min

> Where the scale begins.
Ölçeğin başladığı yer.

### needle

> Whether a hand points at the value.
Değeri bir ibrenin gösterip göstermediği.

### segments

> The stretches of the scale that have a colour and a name, in the order they lie along it. None, and the arc is drawn in the first of the chart's colours.
Ölçeğin bir rengi ve bir adı olan parçaları, ölçek boyunca durdukları sırayla. Hiç yoksa yay grafiğin renklerinin ilkiyle çizilir.

### style

> This gauge's own changes to the theme's `PantrixChartStyle`.
Bu göstergenin, temanın `PantrixChartStyle`'ında yaptığı değişiklikler.

### tagKey

> The gauge's automation key: the gauge is `Gauge_<tagKey>`.
Göstergenin otomasyon anahtarı: gösterge `Gauge_<tagKey>` olur.

### value

> The reading. Nil, and what is no number, is no reading: the gauge shows its scale and nothing on it.
Ölçüm. Nil ya da sayı olmayan bir şey ölçüm değildir: gösterge ölçeğini gösterir, üstünde hiçbir şey göstermez.

## PantrixGaugeSegment

> A stretch of a gauge's scale that has a colour and a name of its own: the range in which a reading is fine, the one in which it is high.
Bir göstergenin ölçeğinin, kendi rengi ve adı olan bir parçası: ölçümün iyi olduğu aralık, yüksek olduğu aralık.

> The segments of a gauge are given in the order they lie along its scale: the first begins where the scale does, and each of the others where the one before it ends.
Bir göstergenin aralıkları, ölçeği boyunca durdukları sırayla verilir: ilki ölçeğin başladığı yerden başlar, ötekilerin her biri bir öncekinin bittiği yerden.

### color

> The colour the segment is drawn in, or nil for the theme's chart colour of its place.
Aralığın çizildiği renk; yerine düşen tema grafik rengi için nil.

### name

> What a reading in the segment is called, or nil for nothing.
Aralıktaki bir ölçümün adı; adı yoksa nil.

### pattern

> The texture the segment is drawn with besides its colour, or nil for the gauge's way.
Aralığın, renginin yanı sıra çizildiği desen; göstergeye bırakmak için nil.

### upTo

> Where the segment ends.
Aralığın bittiği yer.

> Where the segment ends: a reading up to this value, the value itself with it, is the segment's.
Aralığın bittiği yer: bu değere kadar olan ölçüm, değerin kendisi de içinde, bu aralığındır.

### color

> The colour the segment is drawn in. Left out, it is the theme's chart colour for its place among the segments.
Aralığın çizildiği renk. Verilmezse aralıklar arasındaki yerine düşen tema grafik rengidir.

### pattern

> The texture the segment is drawn with besides its colour, and the filled arc while it reaches into the segment. Left out, none, and where the gauge's patterns are on (`PantrixChartStyle.patterns`), its turn by its place among the segments: none for the first.
Aralığın ve, ona ulaştığı sürece, dolan yayın renginin yanı sıra çizildiği desen. Verilmezse desen yoktur; göstergenin desenleri açıksa (`PantrixChartStyle.patterns`) aralıklar arasındaki yerine göre sırası gelen desendir: ilkinin deseni olmaz.

### name

> What a reading in the segment is called, which a screen reader says after the reading: "Normal", "High". Left out, the reading is said by itself.
Bu aralıktaki bir değerin adı; ekran okuyucu onu değerin ardından söyler: "Normal", "Yüksek". Verilmezse yalnız değer söylenir.
