## PantrixCandlestickChart

> What something opened and closed at in each stretch of time, and the highest and the lowest it reached between the two, as a price does in a day of trading.
Bir şeyin her zaman diliminde neyle açıldığı ve neyle kapandığı, bir de ikisinin arasında vardığı en yüksek ve en düşük değer; bir fiyatın bir işlem gününde yaptığı gibi.

> It is a `PantrixChart` of one `PantrixCandlestickSeries`, which says how a candle is drawn. With a volume behind the candles, or an average over them, it is a `PantrixChart`'s.
Tek bir `PantrixCandlestickSeries` taşıyan bir `PantrixChart`'tır; bir mumun nasıl çizildiğini o seri söyler. Mumların arkasında bir hacim ya da üstünde bir ortalama varsa bir `PantrixChart`'ın işidir.

### close

> What it closed at.
Neyle kapandığı.

### color

> The colour of a candle that closes where it opened, or nil for the theme's.
Açıldığı yerde kapanan mumun rengi; temanınki için nil.

### colorOf

> The colour of a row's candle, or nil for the colour of the way it went.
Bir satırın mumunun rengi; gittiği yönün rengi için nil.

### high

> The highest it reached.
Vardığı en yüksek değer.

### hollow

> Whether the body of a candle that closes over its opening is its outline alone.
Açılışının üstünde kapanan mumun gövdesinin yalnızca çerçevesiyle çizilip çizilmediği.

### kind

> Whether a place is drawn as a candle or as an OHLC bar.
Bir yerin mum olarak mı, OHLC çubuğu olarak mı çizildiği.

### low

> The lowest it reached.
Vardığı en düşük değer.

### open

> What a row opened at.
Bir satırın neyle açıldığı.

## PantrixCandlestickSeries

> A series of four values at a place: what something opened at there and closed at, and the highest and the lowest it reached between the two, as a price does in a day of trading.
Bir yerde dört değeri olan bir seri: bir şeyin orada neyle açıldığı ve neyle kapandığı, bir de ikisinin arasında vardığı en yüksek ve en düşük değer; bir fiyatın bir işlem gününde yaptığı gibi.

> A candle that closes over its opening is drawn in the chart's `rising` colour and one that closes under it in its `falling` colour, which a chart's `colors` say; one that closes where it opened is a line across, in the series' own `color`. A `hollow` series draws the body of a candle that closes over its opening as its outline alone, which tells the two ways apart without their colours. `colorOf` gives a candle a colour of its own, a day of news in another.
Açılışının üstünde kapanan mum grafiğin `rising` renginde, altında kapanan `falling` renginde çizilir; bu renkleri grafiğin `colors`'ı söyler. Açıldığı yerde kapanan mum yatay bir çizgidir, serinin kendi `color`'ındadır. `hollow` bir seri, açılışının üstünde kapanan mumun gövdesini yalnızca çerçevesiyle çizer; böylece iki yön renkleri olmadan da ayrılır. `colorOf` bir muma kendi rengini verir: bir haber günü başka bir renkte durur.

> A row has all four values or none: where one is missing, or is no number, the place has no candle. The wick reaches at least as far as the body does.
Bir satırın dört değeri de vardır ya da hiçbiri yoktur: biri eksikse ya da sayı değilse o yerin mumu olmaz. Fitil en az gövde kadar uzanır.

> In the tooltip a candle has a row for each of its four values, called by what it is in the theme's language, and a screen reader is told the same. A press is handed the close as the point's `value`, the opening as its `from`, and the two ends of the wick as its `high` and its `low`.
Tooltip'te bir mumun dört değerinin her biri için, temanın dilindeki adıyla bir satır vardır; ekran okuyucuya da aynısı söylenir. Bir basış, noktanın `value`'sunda kapanışı, `from`'unda açılışı, `high`'ında ve `low`'unda fitilin iki ucunu alır.

> A chart that has candles gives each place a band of its width, as a chart with bars does. Its axis of values does not take nought in by itself: what is read is how the values move, not how large they are. The series is of no stack, and writes no values at its marks.
Mumları olan bir grafik, çubukları olan bir grafik gibi, her yere genişliğinden bir bant verir. Değer ekseni sıfırı kendiliğinden içine almaz: okunan, değerlerin ne kadar büyük olduğu değil, nasıl oynadığıdır. Seri hiçbir yığında yer almaz ve işaretlerinin yanına değer yazmaz.

### open

> What the row opened at.
Satırın neyle açıldığı.

### x

> Where a row stands along the chart: a moment, a day's name, anything that is equal to itself.
Bir satırın grafik boyunca nerede durduğu: bir an, bir günün adı, kendisine eşit olan herhangi bir şey.

### hollow

> Whether the body of a candle that closes over its opening is its outline alone. An OHLC bar has no body, and is drawn the same either way.
Açılışının üstünde kapanan mumun gövdesinin yalnızca çerçevesiyle çizilip çizilmediği. Bir OHLC çubuğunun gövdesi yoktur, iki durumda da aynı çizilir.

### stack

> A candle stands where its own opening is: it is of no stack.
Bir mum kendi açılışının olduğu yerde durur: hiçbir yığında yer almaz.

### labels

> A candle has four values and no one place for a label: none is written.
Bir mumun dört değeri vardır, bir etiket için tek bir yeri yoktur: hiçbiri yazılmaz.

## PantrixCandleKind

> How a `PantrixCandlestickSeries` draws the four values of a place.
Bir `PantrixCandlestickSeries`'in bir yerin dört değerini nasıl çizdiği.

### candle

> A body from the opening to the close, with a wick through its middle from the lowest to the highest.
Açılıştan kapanışa bir gövde, ortasında en düşükten en yükseğe giden bir fitille.

### ohlc

> A line from the lowest to the highest, with a tick before it at the opening and one after it at the close: an OHLC bar, which stays apart from its neighbours where candles would crowd.
En düşükten en yükseğe bir çizgi, önünde açılışta, ardında kapanışta birer çentikle: mumların sıkışacağı yerde komşularından ayrı duran bir OHLC çubuğu.
