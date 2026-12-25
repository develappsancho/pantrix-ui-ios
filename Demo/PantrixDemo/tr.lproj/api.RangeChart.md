## PantrixRangeChart

> What lies between two values at each place: the least and the most of a day, the bounds a forecast is trusted within, the hours a shift starts and ends at.
Her yerde iki değerin arasında kalan: bir günün en azı ve en çoğu, bir tahminin güvenilen sınırları, bir vardiyanın başladığı ve bittiği saatler.

> It is a `PantrixChart` of one `PantrixRangeSeries`, which says how a range is drawn. A line over a band, a forecast within its bounds, is a `PantrixChart`'s.
Tek bir `PantrixRangeSeries` taşıyan bir `PantrixChart`'tır; aralığın nasıl çizildiğini o seri söyler. Bandın üstünde bir çizgi, yani sınırlarının içinde bir tahmin, bir `PantrixChart`'ın işidir.

### color

> The colour the range is drawn in, or nil for the theme's.
Aralığın çizildiği renk; temanınki için nil.

### curve

> How the two lines of a band go from a point to the next.
Bandın iki çizgisinin bir noktadan ötekine nasıl gittiği.

### dash

> Whether the two lines are drawn whole, in dashes or in dots, or nil for the chart's way.
İki çizginin kesintisiz mi, kesik mi, noktalı mı çizildiği; grafiğe bırakmak için nil.

### fillOpacity

> How much of its colour the tint between the lines has, from nought to one.
Çizgilerin arasındaki tonun aralığın renginden ne kadar aldığı, sıfırdan bire.

### high

> A row's higher value, or nil where it has none.
Bir satırın üst değeri; yoksa nil.

### kind

> Whether the range is a band from place to place or a bar at each place.
Aralığın yerden yere giden bir bant mı, her yerde bir çubuk mu olduğu.

### lines

> Whether the two lines of a band are drawn, or the tint between them alone.
Bandın iki çizgisinin çizilip çizilmediği; çizilmezse yalnızca aralarındaki ton kalır.

### low

> A row's lower value, or nil where it has none.
Bir satırın alt değeri; yoksa nil.

### marker

> The mark drawn on each point of the two lines.
İki çizginin her noktasına konan işaret.

### name

> What the values are, for the tooltip and a screen reader.
Değerlerin ne olduğu, tooltip ve ekran okuyucu için.

### orientation

> Which way the places go: along the chart's foot, or down its side.
Yerlerin hangi yöne gittiği: grafiğin altı boyunca ya da yanından aşağı.

### pattern

> The texture the band or the bars are drawn with, or nil for the chart's way.
Bandın ya da çubukların çizildiği desen; grafiğe bırakmak için nil.

## PantrixRangeSeries

> A series of two values at each place, drawn as what lies between them: the least and the most of a day, the bounds a forecast is trusted within, the hours a shift starts and ends at.
Her yerde iki değeri olan ve aralarında kalanla çizilen bir seri: bir günün en azı ve en çoğu, bir tahminin güvenilen sınırları, bir vardiyanın başladığı ve bittiği saatler.

> As an `area` it is a band between two lines, tinted in the series' colour; as a `bar` a bar at each place that starts at the one value and ends at the other, round at both of its ends. A line over a band, a forecast within its bounds, is a `PantrixLineSeries` given after it in the same chart.
`area` olarak iki çizginin arasında, serinin renginin bir tonuyla boyanmış bir banttır; `bar` olarak her yerde bir değerde başlayıp ötekinde biten, iki ucu da yuvarlak bir çubuktur. Bandın üstünde bir çizgi, yani sınırlarının içinde bir tahmin, aynı grafikte ondan sonra verilen bir `PantrixLineSeries`'tir.

> Nothing of a range stands on nought, so its axis does not take nought in for it, and a range does not stack. A row that has no `low` or no `high` has neither: the band stops before it and starts again after it. Which of the two is the greater does not matter to what is drawn.
Bir aralığın hiçbir yeri sıfırın üstünde durmaz; bu yüzden ekseni onun için sıfırı içine almaz ve aralık yığılmaz. `low`'u ya da `high`'ı olmayan satırın ikisi de yoktur: bant ondan önce biter, ondan sonra yeniden başlar. İkisinden hangisinin büyük olduğu çizileni değiştirmez.

> The tooltip and a screen reader are given both values with a dash between them, and a press is handed the higher as the point's `value` and the lower as its `from`.
Tooltip'e ve ekran okuyucuya iki değer aralarında bir çizgiyle verilir; bir basış, noktanın `value`'sunda üst değeri, `from`'unda alt değeri alır.

### fillOpacity

> How much of the series' colour the tint between the lines has, from nought to one.
Çizgilerin arasındaki tonun serinin renginden ne kadar aldığı, sıfırdan bire.

### labels

> The two values written at the range's ends, or nil for none.
Aralığın uçlarına yazılan iki değer; yazılmamaları için nil.

### curve

> How the two lines of a band go from a point to the next. A bar has no line.
Bandın iki çizgisinin bir noktadan ötekine nasıl gittiği. Bir çubuğun çizgisi yoktur.

### marker

> The mark drawn on each point of the two lines, where they are drawn or not.
İki çizginin her noktasına konan işaret; çizgiler çizilse de çizilmese de.

### fillOpacity

> How much of the series' colour the tint between the lines has: from none, a band of its lines alone, to all of it.
Çizgilerin arasındaki tonun serinin renginden ne kadar aldığı: hiç almamaktan, yani yalnızca çizgilerinden oluşan bir banttan, rengin tamamına kadar.

### pattern

> The texture the band or the bars are drawn with besides their colour, or nil for the chart's way.
Bandın ya da çubukların, renklerinin yanı sıra çizildiği desen; grafiğe bırakmak için nil.

### stack

> A range stands on nothing, and nothing stands on it.
Bir aralık hiçbir şeyin üstünde durmaz, hiçbir şey de onun üstünde durmaz.

## PantrixRangeKind

> What a `PantrixRangeSeries` draws between the two values it has at a place.
Bir `PantrixRangeSeries`'in bir yerdeki iki değerinin arasına ne çizdiği.

### area

> A band from place to place, between the line through the lower values and the line through the higher.
Yerden yere giden bir bant: alt değerlerden geçen çizgiyle üst değerlerden geçen çizginin arasında.

### bar

> A bar at each place, from its lower value to its higher: a bar that stands on no axis.
Her yerde alt değerinden üst değerine giden bir çubuk: hiçbir eksenin üstünde durmayan bir çubuk.
