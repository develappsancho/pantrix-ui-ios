## PantrixSparkline

> A sparkline: the run of a number in the room of a word, beside the number it belongs to. It has no axes, no legend and nothing to point at: it shows which way the number has gone, and a chart shows the rest.
Bir sparkline: bir sayının gidişi, bir sözcüğün yerinde; ait olduğu sayının yanında. Ekseni, lejantı ve gösterilecek bir yeri yoktur: sayının ne yöne gittiğini gösterir, gerisini bir grafik gösterir.

> The `values` are set out at even steps from where lines start to where they end. Its height goes from `min` up to `max`; where they are not given, a line and an area go from the least of the values to the most, so that the run fills the height it has, and bars from nought, or from the least of them where it is under nought. A `reference` line is taken in too. A value past an end that is given is cut off at the box's edge. A value that is nil, or no number, is a gap in a line and a place with no bar.
`values` satırın başından sonuna eşit adımlarla dizilir. Yüksekliği `min`'den `max`'e uzanır; bunlar verilmezse çizgi ve alan değerlerin en azından en çoğuna uzanır, böylece gidiş sahip olduğu yüksekliği doldurur; çubuklar ise sıfırdan, en az değer sıfırın altındaysa ondan. Bir `reference` çizgisi de hesaba katılır. Verilen bir ucu aşan değer kutunun kenarında kesilir. Nil olan ya da sayı olmayan değer çizgide bir boşluk, çubuklarda çubuğu olmayan bir yerdir.

> It is 96 points wide and 32 tall unless its `size` says otherwise, and is drawn in `color` or in the first of the theme's chart colours, as thick as the style's `lineWidth`. In a language read from the right its first value stands at the right.
`size`'ı başka söylemedikçe 96 punto genişliğinde ve 32 punto yüksekliğindedir; `color` ile ya da temanın grafik renklerinin ilkiyle, stilin `lineWidth`'i kalınlığında çizilir. Sağdan sola okunan dilde ilk değeri sağda durur.

> To a screen reader it is a picture with `accessibilityLabel` for its name; with none it is not there at all, which suits a sparkline beside a number that says the same.
Ekran okuyucu için adı `accessibilityLabel` olan bir resimdir; ad verilmezse hiç yoktur: aynı şeyi söyleyen bir sayının yanındaki sparkline için uygun olan budur.

### accessibilityLabel

> What the run is of, in a few words, for a screen reader. Nil leaves it out of what a screen reader reads.
Gidişin neyin gidişi olduğu, birkaç sözcükle, ekran okuyucu için. Nil ise ekran okuyucunun okuduklarının dışında kalır.

### color

> The colour it is drawn in, or nil for the first of the theme's chart colours.
Çizildiği renk; temanın grafik renklerinin ilki için nil.

### curve

> How a line or an area goes from one value to the next. Bars have none.
Çizginin ya da alanın bir değerden ötekine nasıl gittiği. Çubukların eğrisi yoktur.

### kind

> Whether the values are a line, an area or bars.
Değerlerin bir çizgi mi, bir alan mı, çubuklar mı olduğu.

### markLast

> Whether the last value is marked: a dot on a line or an area, as large as the style's `markerSize`, and on bars the last one in `color` and the rest in a quieter share of it. The last value is the last that is a number.
Son değerin işaretlenip işaretlenmediği: çizgide ya da alanda stilin `markerSize`'ı büyüklüğünde bir nokta; çubuklarda sonuncusu `color` ile, ötekiler onun daha soluk bir payıyla. Son değer, sayı olan son değerdir.

### max

> The value at its top, or nil for the largest of its values.
Tepesindeki değer; değerlerinin en büyüğü için nil.

### min

> The value at the sparkline's foot, or nil for the least of its values: less than `max`.
Sparkline'ın dibindeki değer; değerlerinin en azı için nil. `max`'ten küçüktür.

### reference

> A value a dashed line is drawn across the sparkline at, behind its values, in the colour charts write in: a target, or where the run began. Nil draws none.
Sparkline boyunca, değerlerinin arkasına, grafiklerin yazı renginde kesik bir çizginin çizildiği değer: bir hedef ya da gidişin başladığı yer. Nil ise çizgi çizilmez.

### size

> How large it is, or nil for as large as the room it is given.
Ne kadar büyük olduğu; kendisine verilen yer kadar büyük olması için nil.

### style

> The sizes it is drawn in over the theme's: the line's width (`lineWidth`), the gap between two bars (`barGap`), the mark of the last value (`markerSize`) and the reference line's width (`markLineWidth`).
Çizildiği, temanınkilerin üstüne konan ölçüler: çizginin kalınlığı (`lineWidth`), iki çubuğun arası (`barGap`), son değerin işareti (`markerSize`) ve referans çizgisinin kalınlığı (`markLineWidth`).

### tagKey

> The sparkline's automation key: the sparkline is `Sparkline_<tagKey>`.
Sparkline'ın otomasyon anahtarı: sparkline `Sparkline_<tagKey>` olur.

### values

> The values, in the order they are read.
Değerler, okundukları sırayla.

## PantrixSparklineKind

> How a sparkline draws its values.
Bir sparkline'ın değerlerini nasıl çizdiği.

### line

> A line through the values.
Değerlerden geçen bir çizgi.

### area

> A line through the values, with what is under it filled in a faint share of its colour.
Değerlerden geçen bir çizgi; altı, renginin soluk bir payıyla doludur.

### bar

> A bar for each value, up from nought or down from it.
Her değer için bir çubuk: sıfırdan yukarı ya da sıfırdan aşağı.
